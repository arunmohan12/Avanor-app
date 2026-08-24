import 'package:url_launcher/url_launcher.dart';

final class ExternalLauncher {
  Future<bool> call(String phone) {
    final normalizedPhone = phone.trim();

    if (normalizedPhone.isEmpty) {
      return Future.value(false);
    }

    return launchUrl(
      Uri(scheme: 'tel', path: normalizedPhone),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<bool> whatsapp(String phone) {
    final normalizedPhone = _normalizePhoneForWhatsApp(phone);

    if (normalizedPhone.isEmpty) {
      return Future.value(false);
    }

    return launchUrl(
      Uri.parse('https://wa.me/$normalizedPhone'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<bool> email(String email) {
    final normalizedEmail = email.trim();

    if (normalizedEmail.isEmpty) {
      return Future.value(false);
    }

    return launchUrl(
      Uri(scheme: 'mailto', path: normalizedEmail),
      mode: LaunchMode.externalApplication,
    );
  }

  String _normalizePhoneForWhatsApp(String phone) {
    return phone.replaceAll(RegExp(r'[^0-9]'), '');
  }
}
