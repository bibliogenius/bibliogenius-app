import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that a restore signed this device out of its account, so the next
/// launch can say so and offer the way back.
///
/// A restore ends with the app closing: without this, the user reopens it on
/// a device that silently stopped syncing.
class RestoreSignOutNotice {
  RestoreSignOutNotice._();

  /// Key of the banner that carries the notice.
  static const flashKey = 'flash_restore_signed_out';

  static const _pendingKey = 'restore_signed_out_pending';

  static bool _pending = false;

  /// Whether the notice is still owed to the user. Read from memory: call
  /// [load] once at startup.
  static bool get pending => _pending;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _pending = prefs.getBool(_pendingKey) ?? false;
  }

  /// Called once the device is signed out, before the restore itself: a
  /// restore that fails afterwards still leaves the device signed out.
  static Future<void> raise() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pendingKey, true);
    // A notice closed after an earlier restore must show again for this one.
    await prefs.remove('${flashKey}_dismissed');
    _pending = true;
  }

  /// The device joined an account again, or the user closed the notice.
  static Future<void> clear() async {
    if (!_pending) return;
    _pending = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingKey);
  }
}
