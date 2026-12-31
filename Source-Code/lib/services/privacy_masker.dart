/// Masks sensitive contact information for list views and reports.
abstract final class PrivacyMasker {
  static String maskEmail(String email) {
    final trimmed = email.trim();
    final at = trimmed.indexOf('@');
    if (at <= 1) return '***';
    final name = trimmed.substring(0, at);
    final domain = trimmed.substring(at);
    return '${name[0]}***${name[name.length - 1]}$domain';
  }

  static String maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return '****';
    return '***-***-${digits.substring(digits.length - 4)}';
  }
}
