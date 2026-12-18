import 'package:url_launcher/url_launcher.dart';

/// Official Instagram profile URL for @by4k.app.
final Uri by4kInstagramUri = Uri.parse('https://www.instagram.com/by4k.app/');

/// Opens the @by4k.app Instagram profile in an external browser or app.
Future<void> openBy4kInstagram() async {
  if (!await launchUrl(
    by4kInstagramUri,
    mode: LaunchMode.externalApplication,
  )) {
    await launchUrl(by4kInstagramUri, mode: LaunchMode.platformDefault);
  }
}
