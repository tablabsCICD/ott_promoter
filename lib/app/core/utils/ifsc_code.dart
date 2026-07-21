import 'package:flutter/services.dart';

const String ifscPattern = r'^[A-Z]{4}0[A-Z0-9]{6}$';

String normalizeIfscCode(String value) => value.trim().toUpperCase();

String? validateRequiredIfscCode(String? value) {
  final normalized = normalizeIfscCode(value ?? '');
  if (normalized.isEmpty) return 'IFSC code is required';
  if (!RegExp(ifscPattern).hasMatch(normalized)) {
    return 'Enter a valid 11-character IFSC code';
  }
  return null;
}

/// Uppercases text without replacing its selection or composing range.
class UpperCaseTextInputFormatter extends TextInputFormatter {
  const UpperCaseTextInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

final List<TextInputFormatter> ifscInputFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
  const UpperCaseTextInputFormatter(),
  LengthLimitingTextInputFormatter(11),
];
