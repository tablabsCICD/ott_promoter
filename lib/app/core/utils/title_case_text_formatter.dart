import 'package:flutter/services.dart';

String titleCaseText(String value) => value.replaceAllMapped(
      RegExp(r"(^|[\s\-/'])([a-z])"),
      (match) => '${match.group(1)}${match.group(2)!.toUpperCase()}',
    );

/// Capitalizes word initials without changing text length or cursor selection.
class TitleCaseTextFormatter extends TextInputFormatter {
  const TitleCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = titleCaseText(newValue.text);
    return newValue.copyWith(text: formatted);
  }
}
