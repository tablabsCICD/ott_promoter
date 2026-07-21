abstract final class PersistenceSanitizer {
  static const _forbiddenKeys = {
    'password',
    'confirmPassword',
    'newPassword',
    'otp',
    'cardNumber',
    'cvv',
  };

  static Map<String, dynamic> userRecord(Map<String, dynamic> source) {
    final sanitized = <String, dynamic>{};
    for (final entry in source.entries) {
      if (_forbiddenKeys.contains(entry.key)) continue;
      sanitized[entry.key] = entry.value;
    }
    return sanitized;
  }
}
