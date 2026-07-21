import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/provider/register_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('final validation locates whitespace, selections, and documents', () {
    final provider = RegisterProvider();

    expect(provider.firstInvalidRequiredStep, 0);
    provider.firstNameController.text = '   ';
    expect(provider.firstInvalidRequiredStep, 0);

    provider.firstNameController.text = 'Swati';
    provider.lastNameController.text = 'Navale';
    provider.mobileNumberController.text = '9876543210';
    provider.emailController.text = 'swati@example.com';
    provider.dobController.text = '1995-01-01';
    expect(provider.firstInvalidRequiredStep, 1);

    provider.enableManualState();
    provider.manualStateController.text = 'Maharashtra';
    provider.manualDistrictController.text = 'Pune';
    provider.talukaController.text = 'Haveli';
    provider.cityController.text = 'Pune';
    provider.pincodeController.text = '411001';
    provider.educationController.text = 'Graduate';
    provider.workExperienceController.text = '2';
    expect(provider.firstInvalidRequiredStep, 2);

    provider.livePhoto = File('live.jpg');
    provider.aadharCard = File('aadhar.pdf');
    provider.panCard = File('pan.pdf');
    provider.bankProof = File('bank.pdf');
    expect(provider.firstInvalidRequiredStep, 3);

    provider.bankHolderController.text = 'Swati Navale';
    provider.bankNameController.text = 'Example Bank';
    provider.bankAccountController.text = '123456789';
    provider.bankIfscController.text = 'EXAM0001234';
    expect(provider.firstInvalidRequiredStep, isNull);
  });

  test('final validation rejects malformed required values', () {
    final provider = RegisterProvider();

    provider.firstNameController.text = 'Swati';
    provider.lastNameController.text = 'Navale';
    provider.mobileNumberController.text = '123';
    provider.emailController.text = 'not-an-email';
    provider.dobController.text = '1995-01-01';

    expect(provider.firstInvalidRequiredStep, 0);
  });

  test('reports all invalid fields and keeps optional fields optional', () {
    final provider = RegisterProvider();

    final emptyResult = provider.validateCompleteRegistration();
    expect(emptyResult.firstInvalidStep, 0);
    expect(emptyResult.errors, containsPair('firstName', 'First name is required'));
    expect(emptyResult.errors, contains('state'));
    expect(emptyResult.errors, contains('livePhoto'));
    expect(emptyResult.errors, contains('bankHolder'));
    expect(emptyResult.errors, isNot(contains('mobileNumber2')));
  });

  test('rejects invalid DOB and identical primary and alternate mobiles', () {
    final provider = RegisterProvider();
    provider.firstNameController.text = 'Swati';
    provider.lastNameController.text = 'Navale';
    provider.mobileNumberController.text = '9876543210';
    provider.mobileNumber2Controller.text = '9876543210';
    provider.emailController.text = 'swati@example.com';
    provider.dobController.text = 'not-a-date';

    final result = provider.validateCompleteRegistration();
    expect(result.errors['mobileNumber2'],
        'Alternate mobile number must be different');
    expect(result.errors['dob'], 'Enter a valid date of birth');
  });

  test('duplicate submission attempt is rejected immediately', () async {
    final provider = RegisterProvider()..isSubmitting = true;

    final result = await provider.submitRegistration();

    expect(result['success'], isFalse);
    expect(result['message'], 'Registration is already in progress.');
  });

  test('invalid registration is rejected before submission starts', () async {
    final provider = RegisterProvider();

    final result = await provider.submitRegistration();

    expect(result['success'], isFalse);
    expect(provider.isSubmitting, isFalse);
    expect(
      result['message'],
      'First name is required',
    );
  });

  test('IFSC validation rejects whitespace and malformed values', () {
    final provider = RegisterProvider();

    provider.bankIfscController.text = '   ';
    expect(provider.validateCompleteRegistration().errors['bankIfsc'],
        'IFSC code is required');

    provider.bankIfscController.text = 'SBIN1234';
    expect(provider.validateCompleteRegistration().errors['bankIfsc'],
        'Enter a valid 11-character IFSC code');

    provider.bankIfscController.text = 'sbin0001234';
    expect(provider.validateCompleteRegistration().errors['bankIfsc'], isNull);
  });
}
