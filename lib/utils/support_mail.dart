import 'package:url_launcher/url_launcher.dart';

import 'contact_links.dart';

/// The project's public contact address, used by "Contact us" and by the
/// problem report form.
const supportEmail = 'contact@bibliogenius.org';

/// Opens [uri] in another app and says whether one took it. Injected by tests
/// to play a device without a mail client.
typedef UriLauncher = Future<bool> Function(Uri uri);

/// Default [UriLauncher]. A missing handler either returns false or throws,
/// depending on the platform: both mean "nothing opened".
Future<bool> launchExternalUri(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// A prefilled email to [supportEmail]. Nothing is sent by the app: the user
/// reads the text, then sends it from their own mail client.
class SupportMail {
  final String subject;
  final String body;

  const SupportMail({required this.subject, this.body = ''});

  /// Percent-encoded `mailto:` (see [ContactLinks.mailto] for why not `+`).
  Uri get uri =>
      ContactLinks.mailto(email: supportEmail, subject: subject, body: body);

  /// What "Copy" puts on the clipboard when no mail app opens: the address
  /// first, so it can be pasted into a webmail's "To" field.
  String get clipboardText => [
    supportEmail,
    subject,
    body.trim(),
  ].where((s) => s.isNotEmpty).join('\n\n');
}
