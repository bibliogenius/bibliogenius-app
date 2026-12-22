"""Tests for weblate_sync.py: python3 -m unittest tools/weblate_sync_test.py"""
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import weblate_sync  # noqa: E402
from weblate_sync import clear_fuzzy, entries, fuzzy_keys, is_spurious  # noqa: E402

PO = '''msgid ""
msgstr "Language: fr\\n"
"Plural-Forms: nplurals=2;\\n"

#. Return this book
#, fuzzy
msgid "return_book_btn"
msgstr "Récupérer"

#. Kept as is
#, fuzzy, python-format
msgid "count_books"
msgstr "%d livres"

#. Not flagged
msgid "open_book_page"
msgstr "Voir la fiche"
'''


class WeblateSyncTest(unittest.TestCase):
    def test_entries_join_continuation_lines(self):
        found = entries(PO)
        self.assertEqual(found['return_book_btn'], 'Récupérer')
        self.assertEqual(found[''], 'Language: fr\\nPlural-Forms: nplurals=2;\\n')

    def test_fuzzy_keys_are_the_flagged_entries_only(self):
        self.assertEqual(fuzzy_keys(PO), ['return_book_btn', 'count_books'])

    def test_a_flag_does_not_leak_past_a_blank_line(self):
        text = '#, fuzzy\n\nmsgid "next"\nmsgstr "x"\n'
        self.assertEqual(fuzzy_keys(text), [])

    def test_clearing_drops_a_fuzzy_only_line(self):
        cleared = clear_fuzzy(PO, {'return_book_btn'})
        self.assertIn('#. Return this book\nmsgid "return_book_btn"', cleared)
        self.assertEqual(fuzzy_keys(cleared), ['count_books'])

    def test_clearing_keeps_the_other_flags(self):
        cleared = clear_fuzzy(PO, {'count_books'})
        self.assertIn('#, python-format\nmsgid "count_books"', cleared)
        self.assertEqual(fuzzy_keys(cleared), ['return_book_btn'])

    def test_clearing_nothing_changes_nothing(self):
        self.assertEqual(clear_fuzzy(PO, set()), PO)


def _po(**keys):
    return ''.join(f'msgid "{k}"\nmsgstr "{v}"\n\n' for k, v in keys.items())


class HistoryTest(unittest.TestCase):
    """is_spurious reads the git history of the catalogues, from the cwd."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.addCleanup(os.chdir, os.getcwd())
        os.chdir(tmp.name)
        # The repo config overrides the machine's: no signing, no global hooks.
        for args in (['init', '-q'], ['config', 'user.email', 't@example.org'],
                     ['config', 'user.name', 'Test'],
                     ['config', 'commit.gpgsign', 'false'],
                     ['config', 'core.hooksPath', '/dev/null']):
            subprocess.run(['git', *args], check=True)
        Path('assets/i18n').mkdir(parents=True)
        for cache in (weblate_sync._entries_at, weblate_sync._source_history,
                      weblate_sync.source_change):
            cache.cache_clear()

    def _commit(self, en, de):
        Path('assets/i18n/en.po').write_text(_po(**en), encoding='utf-8')
        Path('assets/i18n/de.po').write_text(_po(**de), encoding='utf-8')
        subprocess.run(['git', 'add', '-A'], check=True)
        subprocess.run(['git', 'commit', '-q', '-m', 'step'], check=True)

    def test_a_translation_rewritten_with_its_source_is_proven_up_to_date(self):
        self._commit({'title': 'Return book'}, {'title': 'Buch'})
        self._commit({'title': 'Give back the book'}, {'title': 'Buch zurückgeben'})

        self.assertTrue(is_spurious('assets/i18n/de.po', 'title'))

    def test_a_translation_left_as_is_when_its_source_changed_is_not(self):
        self._commit({'title': 'Return book'}, {'title': 'Buch zurückgeben'})
        self._commit({'title': 'Give back the book'}, {'title': 'Buch zurückgeben'})

        self.assertFalse(is_spurious('assets/i18n/de.po', 'title'))

    def test_only_the_latest_change_of_the_source_counts(self):
        self._commit({'title': 'Return'}, {'title': 'Zurück'})
        self._commit({'title': 'Return book'}, {'title': 'Buch zurückgeben'})
        self._commit({'title': 'Give back the book'}, {'title': 'Buch zurückgeben'})

        self.assertFalse(is_spurious('assets/i18n/de.po', 'title'))


if __name__ == '__main__':
    unittest.main()
