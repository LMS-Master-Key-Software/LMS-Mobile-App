import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  test('email validation rejects blank and malformed addresses', () {
    expect(AuthValidators.email(''), isNotNull);
    expect(AuthValidators.email('not-an-email'), isNotNull);
    expect(AuthValidators.email(' candidate@example.com '), isNull);
  });

  test('password policy requires length, a letter and a number', () {
    expect(AuthValidators.newPassword(''), isNotNull);
    expect(AuthValidators.newPassword('short1'), isNotNull);
    expect(AuthValidators.newPassword('password'), isNotNull);
    expect(AuthValidators.newPassword('12345678'), isNotNull);
    expect(AuthValidators.newPassword('Password1'), isNull);
  });

  test('confirmation and OTP validation are strict', () {
    expect(AuthValidators.confirmPassword('Password2', 'Password1'), isNotNull);
    expect(AuthValidators.confirmPassword('Password1', 'Password1'), isNull);
    expect(AuthValidators.verificationCode('123'), isNotNull);
    expect(AuthValidators.verificationCode('12345a'), isNotNull);
    expect(AuthValidators.verificationCode('123456'), isNull);
  });
}
