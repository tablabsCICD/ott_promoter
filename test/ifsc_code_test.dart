import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/core/utils/ifsc_code.dart';

void main() {
  test('normalizes and validates IFSC codes', () {
    expect(normalizeIfscCode('  sbin0001234  '), 'SBIN0001234');
    expect(validateRequiredIfscCode('   '), 'IFSC code is required');
    expect(validateRequiredIfscCode('SBIN1001234'),
        'Enter a valid 11-character IFSC code');
    expect(validateRequiredIfscCode('SBIN0001234'), isNull);
    expect(validateRequiredIfscCode('HDFC0A12B34'), isNull);
  });

  test('uppercase formatter preserves selection and composing range', () {
    const formatter = UpperCaseTextInputFormatter();
    const edited = TextEditingValue(
      text: 'sbiN0001234',
      selection: TextSelection(baseOffset: 2, extentOffset: 4),
      composing: TextRange(start: 1, end: 4),
    );

    final result = formatter.formatEditUpdate(TextEditingValue.empty, edited);

    expect(result.text, 'SBIN0001234');
    expect(result.selection, edited.selection);
    expect(result.composing, edited.composing);
  });

  test('IFSC formatter pipeline uppercases paste and filters punctuation', () {
    var value = TextEditingValue.empty;
    const pasted = TextEditingValue(
      text: 'hdfc-000 4567',
      selection: TextSelection.collapsed(offset: 13),
    );

    for (final formatter in ifscInputFormatters) {
      value = formatter.formatEditUpdate(TextEditingValue.empty, value ==
              TextEditingValue.empty
          ? pasted
          : value);
    }

    expect(value.text, 'HDFC0004567');
    expect(value.selection.extentOffset, value.text.length);
  });
}
