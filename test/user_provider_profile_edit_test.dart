import 'package:flutter_test/flutter_test.dart';
import 'package:promoter_ott/app/provider/user_provider.dart';
import 'package:promoter_ott/data/models/entity/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('profile payload trims and normalizes only suitable fields', () {
    final provider = UserProvider();
    provider.firstNameController.text = '  swati kishor  ';
    provider.lastNameController.text = ' navale ';
    provider.emailController.text = ' User.Name@example.com ';
    provider.mobileController.text = ' 9876543210 ';
    provider.profileController.text = ' https://cdn.test/aBc.jpg ';

    final payload = provider.buildProfileUpdatePayload(42);

    expect(payload['firstName'], 'Swati Kishor');
    expect(payload['lastName'], 'Navale');
    expect(payload['emailId'], 'User.Name@example.com');
    expect(payload['mobileNumber'], '9876543210');
    expect(payload['profilePhoto'], 'https://cdn.test/aBc.jpg');
    expect(payload['id'], 42);
  });

  test('profile validation rejects whitespace and accepts optional photo', () {
    final provider = UserProvider();
    provider.firstNameController.text = '   ';
    provider.lastNameController.text = 'Navale';
    provider.emailController.text = 'swati@example.com';
    provider.mobileController.text = '9876543210';

    expect(provider.validateProfileUpdate(), contains('firstName'));

    provider.firstNameController.text = 'Swati';
    expect(provider.validateProfileUpdate(), isEmpty);
  });

  test('invalid profile is rejected before update processing starts',
      () async {
    final provider = UserProvider();
    provider.firstNameController.text = '   ';

    final result = await provider.updateUser();

    expect(result['success'], isFalse);
    expect(provider.isUpdatingProfile, isFalse);
  });

  test('API-loaded null values do not clear existing controller values', () {
    final provider = UserProvider();
    provider.firstNameController.text = 'Existing';
    provider.emailController.text = 'existing@example.com';

    provider.loadProfileControllersFromUser(User(lastName: 'Navale'));

    expect(provider.firstNameController.text, 'Existing');
    expect(provider.emailController.text, 'existing@example.com');
    expect(provider.lastNameController.text, 'Navale');
  });

  test('a second profile update cannot start while one is in progress',
      () async {
    SharedPreferences.setMockInitialValues({});
    final provider = UserProvider();
    provider.firstNameController.text = 'Swati';
    provider.lastNameController.text = 'Navale';
    provider.emailController.text = 'swati@example.com';
    provider.mobileController.text = '9876543210';

    final firstAttempt = provider.updateUser();
    final secondResult = await provider.updateUser();
    await firstAttempt;

    expect(secondResult['success'], isFalse);
    expect(secondResult['message'], 'Profile update is already in progress.');
  });

}
