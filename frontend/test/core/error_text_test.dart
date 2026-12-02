import 'package:flutter_test/flutter_test.dart';
import 'package:sport_x_hub/core/errors/app_exception.dart';
import 'package:sport_x_hub/core/errors/error_text.dart';

void main() {
  tearDown(() => errorLanguageCode = 'en');

  test('English keeps the server text', () {
    const e = AppException('Club not found.', statusCode: 404);
    expect(e.message, 'Club not found.');
  });

  test('Arabic translates the coach-permission error', () {
    errorLanguageCode = 'ar';
    const e = AppException(
      'You do not have permission to do this for this club.',
      statusCode: 403,
    );
    expect(e.message, contains('معندكش صلاحية'));
  });

  test('Arabic fills in templated messages', () {
    errorLanguageCode = 'ar';
    expect(
      const AppException('Photo exceeds the 5MB limit.').message,
      contains('5 ميجا'),
    );
  });

  test('Arabic never shows an unknown English message', () {
    errorLanguageCode = 'ar';
    const e = AppException('email must be an email', statusCode: 400);
    expect(e.message, isNot(contains('email')));
  });
}
