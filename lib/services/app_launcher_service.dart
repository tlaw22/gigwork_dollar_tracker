import 'package:url_launcher/url_launcher.dart';

class AppLauncherService {
  /// Launch or switch to the DoorDash / Dasher Driver App
  static Future<void> launchDoorDash() async {
    final List<String> doorDashSchemes = [
      'dasher://',
      'doordash://',
      'https://www.doordash.com/',
    ];

    for (final scheme in doorDashSchemes) {
      final Uri uri = Uri.parse(scheme);
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (_) {}
    }

    // Fallback to Play Store / App Store
    final Uri storeUri = Uri.parse(
        'https://play.google.com/store/apps/details?id=com.dd.dashdash');
    try {
      await launchUrl(storeUri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  /// Launch or switch to the Uber Driver App
  static Future<void> launchUberDriver() async {
    final List<String> uberSchemes = [
      'uberdriver://',
      'uber://',
      'https://m.uber.com/',
    ];

    for (final scheme in uberSchemes) {
      final Uri uri = Uri.parse(scheme);
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (_) {}
    }

    // Fallback to Play Store / App Store
    final Uri storeUri = Uri.parse(
        'https://play.google.com/store/apps/details?id=com.ubercab.driver');
    try {
      await launchUrl(storeUri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
