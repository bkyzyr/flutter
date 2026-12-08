import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_form/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null, empty and spaces', () {
      expect(validateName(null), isNotNull);
      expect(validateName(''), isNotNull);
      expect(validateName('   '), isNotNull);
    });

    test('rejects one character', () {
      expect(validateName('A'), isNotNull);
    });

    test('accepts a normal name', () {
      expect(validateName('Aida'), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects empty and a missing @', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('aida.mail.com'), isNotNull);
    });

    test('accepts a normal email', () {
      expect(validateEmail('aida@mail.com'), isNull);
    });
  });
}