import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The Activity segment of the library top slot is off by default on a new
// install, while an install that predates the setting keeps the Activity
// strip it already had (ADR-062 section 2, amended 2026-12-01).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a new install hides Activity and remembers it', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ThemeProvider();

    await provider.loadSettings();

    expect(provider.booksSlotActivityHidden, isTrue);
    // Persisted at first load, so completing setup later does not turn the
    // install into an "existing" one and bring Activity back.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('books_slot_activity_hidden'), isTrue);
  });

  test('an existing install keeps Activity visible', () async {
    SharedPreferences.setMockInitialValues({'isSetupComplete': true});
    final provider = ThemeProvider();

    await provider.loadSettings();

    expect(provider.booksSlotActivityHidden, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('books_slot_activity_hidden'), isFalse);
  });

  test('a stored choice wins over the install age', () async {
    SharedPreferences.setMockInitialValues({
      'isSetupComplete': true,
      'books_slot_activity_hidden': true,
    });
    final provider = ThemeProvider();

    await provider.loadSettings();

    expect(provider.booksSlotActivityHidden, isTrue);
  });

  test('the setter persists the choice', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ThemeProvider();
    await provider.loadSettings();

    await provider.setBooksSlotActivityHidden(false);

    expect(provider.booksSlotActivityHidden, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('books_slot_activity_hidden'), isFalse);
  });
}
