import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/utils/title_case_text_formatter.dart';

void main() {
  const formatter = TitleCaseTextFormatter();

  test('capitalizes each word while preserving spaces and selection', () {
    const value = TextEditingValue(
      text: 'swati  kishor navale',
      selection: TextSelection.collapsed(offset: 20),
    );

    final result = formatter.formatEditUpdate(TextEditingValue.empty, value);

    expect(result.text, 'Swati  Kishor Navale');
    expect(result.selection, value.selection);
  });

  test('supports address separators without changing existing casing', () {
    const value = TextEditingValue(
      text: "office/building-a o'connor",
      selection: TextSelection.collapsed(offset: 26),
    );

    final result = formatter.formatEditUpdate(TextEditingValue.empty, value);

    expect(result.text, "Office/Building-A O'Connor");
    expect(result.selection, value.selection);
  });

  test('preserves a middle-edit selection and supports replacement', () {
    const oldValue = TextEditingValue(
      text: 'Shivaji nagar',
      selection: TextSelection(baseOffset: 8, extentOffset: 13),
    );
    const replacement = TextEditingValue(
      text: 'Shivaji road',
      selection: TextSelection.collapsed(offset: 12),
    );

    final result = formatter.formatEditUpdate(oldValue, replacement);

    expect(result.text, 'Shivaji Road');
    expect(result.selection, replacement.selection);
  });

  test('backspace does not add characters or move the cursor', () {
    const oldValue = TextEditingValue(
      text: 'Tab Media House',
      selection: TextSelection.collapsed(offset: 9),
    );
    const deletion = TextEditingValue(
      text: 'Tab Medi House',
      selection: TextSelection.collapsed(offset: 8),
    );

    final result = formatter.formatEditUpdate(oldValue, deletion);

    expect(result.text, deletion.text);
    expect(result.selection, deletion.selection);
  });
}
