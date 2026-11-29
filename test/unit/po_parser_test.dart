import 'package:flutter_test/flutter_test.dart';
import 'package:bibliogenius/services/translation_service.dart';

/// The app bundles .po files edited through a translation platform, which
/// marks unreviewed translations with the gettext `fuzzy` flag. A fuzzy
/// entry must not be shown: the key falls back to English instead.
void main() {
  Map<String, String> parse(String content) =>
      TranslationService.parsePoForTest(content);

  test('reads plain and multi-line entries', () {
    final result = parse('''
msgid ""
msgstr ""
"Language: fr\\n"

#. Add a book
msgid "action_add_book"
msgstr "Ajouter un livre"

msgid "long_text"
msgstr ""
"First line "
"second line"
''');

    expect(result, {
      'action_add_book': 'Ajouter un livre',
      'long_text': 'First line second line',
    });
  });

  test('skips an entry flagged fuzzy', () {
    final result = parse('''
#. Add a book
#, fuzzy
msgid "action_add_book"
msgstr "Ajouter un livre"

msgid "action_delete"
msgstr "Supprimer"
''');

    expect(result, {'action_delete': 'Supprimer'});
  });

  test('skips fuzzy when combined with other flags', () {
    final result = parse('''
#, c-format, fuzzy
msgid "greeting"
msgstr "Bonjour {name}"
''');

    expect(result, isEmpty);
  });

  test('fuzzy flag does not leak to the next entry', () {
    final result = parse('''
#, fuzzy
msgid "first"
msgstr "Premier"
#. no blank line between entries
msgid "second"
msgstr "Second"
''');

    expect(result, {'second': 'Second'});
  });

  test('other flags keep the entry', () {
    final result = parse('''
#, c-format
msgid "greeting"
msgstr "Bonjour {name}"
''');

    expect(result, {'greeting': 'Bonjour {name}'});
  });

  test('ignores previous-msgid and obsolete comments', () {
    final result = parse('''
#| msgid "old_key"
msgid "new_key"
msgstr "Nouveau"

#~ msgid "removed"
#~ msgstr "Retire"
''');

    expect(result, {'new_key': 'Nouveau'});
  });
}
