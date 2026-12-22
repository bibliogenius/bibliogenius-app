#!/usr/bin/env python3
"""Clear the review marks Weblate puts on translations updated with their source.

When an English source text changes on main, Weblate flags the key `fuzzy` in
every language, including the ones whose translation was rewritten in the same
commit. The app skips fuzzy entries and shows English instead, so merging the
`weblate` branch as is would replace good translations with English.

Run from `bibliogenius-app/`, once `origin/weblate` is merged into main (see
RELEASING.md, section 0). For each fuzzy entry, the script finds the latest
commit that changed the English text of the key. If that commit also changed
the translation, the mark is spurious and is removed.

History cannot tell the other cases apart: a translation already right before
the English was reworded looks the same as one nobody updated. Those are listed
with the old and new English next to the translation, for a person to judge;
`--accept` clears the ones judged right. The exit code is 1 while an entry
stays fuzzy in a language the app offers.

    python3 tools/weblate_sync.py                       # clear what history proves
    python3 tools/weblate_sync.py --accept de it        # also clear these languages
    python3 tools/weblate_sync.py --accept bg:return_book_btn
    python3 tools/weblate_sync.py --dry-run             # report only, write nothing
"""
import argparse
import re
import subprocess
import sys
from functools import lru_cache
from pathlib import Path

I18N = 'assets/i18n'
SOURCE = f'{I18N}/en.po'
LOCALES_FILE = 'lib/services/translation_service.dart'
HISTORY_DEPTH = 400

_ENTRY = re.compile(r'^msgid "(.*)"\nmsgstr ((?:".*"\n?)+)', re.M)
_PIECE = re.compile(r'"(.*)"')


def entries(text):
    """Map each msgid of a .po text to its msgstr, continuation lines joined."""
    return {
        m.group(1): ''.join(_PIECE.findall(m.group(2)))
        for m in _ENTRY.finditer(text)
    }


def _flags(line):
    return [flag.strip() for flag in line[2:].split(',') if flag.strip()]


def fuzzy_keys(text):
    """The msgids flagged fuzzy in a .po text, in file order."""
    keys, pending = [], False
    for line in text.splitlines():
        if line.startswith('#,') and 'fuzzy' in _flags(line):
            pending = True
        elif line.startswith('msgid '):
            if pending:
                keys.append(line[len('msgid "'):-1])
            pending = False
        elif not line.strip():
            pending = False
    return keys


def clear_fuzzy(text, keys):
    """Remove the fuzzy flag of the given msgids, keeping any other flag."""
    lines = text.split('\n')
    flag_line = None
    for i, line in enumerate(lines):
        if line.startswith('#,') and 'fuzzy' in _flags(line):
            flag_line = i
        elif line.startswith('msgid '):
            if flag_line is not None and line[len('msgid "'):-1] in keys:
                rest = [f for f in _flags(lines[flag_line]) if f != 'fuzzy']
                lines[flag_line] = '#, ' + ', '.join(rest) if rest else None
            flag_line = None
        elif not line.strip():
            flag_line = None
    return '\n'.join(line for line in lines if line is not None)


def _git(*args):
    return subprocess.run(['git', *args], capture_output=True, text=True)


@lru_cache(maxsize=None)
def _entries_at(rev, path):
    shown = _git('show', f'{rev}:{path}')
    return entries(shown.stdout) if shown.returncode == 0 else {}


@lru_cache(maxsize=None)
def _source_history():
    out = _git('log', '--format=%H', f'-n{HISTORY_DEPTH}', 'HEAD', '--', SOURCE)
    return tuple(out.stdout.split())


@lru_cache(maxsize=None)
def source_change(key):
    """The latest commit that changed the English text of `key`, or None."""
    for commit in _source_history():
        if _entries_at(commit, SOURCE).get(key) != _entries_at(f'{commit}^', SOURCE).get(key):
            return commit
    return None


def is_spurious(path, key):
    """Whether the translation of `key` changed in the commit that changed its
    source: the translator of that commit already followed the new text."""
    commit = source_change(key)
    if commit is None:
        return False
    after = _entries_at(commit, path).get(key)
    return after is not None and after != _entries_at(f'{commit}^', path).get(key)


def offered_locales():
    """The locales the app offers, read from its own list."""
    text = Path(LOCALES_FILE).read_text(encoding='utf-8')
    block = re.search(r'supportedLocales = \[(.*?)\]', text, re.S)
    if not block:
        sys.exit(f'{LOCALES_FILE}: supportedLocales not found')
    return set(re.findall(r"'([^']+)'", block.group(1)))


def _accepted(accept, locale, key):
    return locale in accept or f'{locale}:{key}' in accept


def _change_of(key):
    """`"old" -> "new"` for the latest change of the English text of `key`."""
    commit = source_change(key)
    if commit is None:
        return '(no change of the English text found)'
    before = _entries_at(f'{commit}^', SOURCE).get(key, '')
    after = _entries_at(commit, SOURCE).get(key, '')
    return f'"{before}" -> "{after}"'


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--dry-run', action='store_true', help='write nothing')
    parser.add_argument('--accept', nargs='*', default=[], metavar='LOCALE[:KEY]',
                        help='clear the marks of a language, or of one key, judged right')
    args = parser.parse_args()
    accept = set(args.accept)

    offered = offered_locales()
    blocking = 0
    for path in sorted(Path(I18N).glob('*.po')):
        locale = path.stem
        text = path.read_text(encoding='utf-8')
        fuzzy = fuzzy_keys(text)
        if not fuzzy:
            continue
        rel = f'{I18N}/{path.name}'
        spurious = {key for key in fuzzy if is_spurious(rel, key)}
        accepted = {key for key in fuzzy if _accepted(accept, locale, key)} - spurious
        remaining = [key for key in fuzzy if key not in spurious | accepted]
        if (spurious or accepted) and not args.dry_run:
            path.write_text(clear_fuzzy(text, spurious | accepted), encoding='utf-8')
        status = 'offered' if locale in offered else 'not offered'
        print(f'{locale} ({status}): {len(spurious)} cleared by history, '
              f'{len(accepted)} accepted, {len(remaining)} to review')
        translations = entries(text)
        for key in remaining:
            print(f'    {key}')
            print(f'        en: {_change_of(key)}')
            print(f'        {locale}: "{translations.get(key, "")}"')
        if locale in offered and remaining:
            blocking += len(remaining)

    if blocking:
        print(f'\n{blocking} entries still fuzzy in offered languages: the app shows '
              'English for them. Fix the translation (Weblate, or here before '
              'pushing), or rerun with --accept for those judged right.')
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
