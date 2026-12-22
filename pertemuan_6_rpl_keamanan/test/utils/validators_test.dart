import 'package:flutter_test/flutter_test.dart';
import 'package:rpl_keamanan/utils/validators.dart';

void main() {
  group('Validators.isValidEmail', () {
    test('mengembalikan true untuk format email valid', () {
      expect(Validators.isValidEmail('rifkyzafian@students.amikom.ac.id'), isTrue);
    });

    test('mengembalikan false untuk email tanpa domain atau tanpa @', () {
      expect(Validators.isValidEmail('yezhastudents.amikom.ac.id'), isFalse);
      expect(Validators.isValidEmail('yezha@'), isFalse);
    });
  });

  group('Validators.sanitize', () {
    test('mengubah karakter HTML berbahaya menjadi HTML entities', () {
      const payload = '<script>alert("xss")</script>';
      expect(
        Validators.sanitize(payload),
        equals('&lt;script&gt;alert(&quot;xss&quot;)&lt;/script&gt;'),
      );
    });
  });

  group('Validators.validateText, validatePhone, validateUrl, validatePassword', () {
    test('memvalidasi panjang teks dengan benar', () {
      expect(Validators.validateText('', fieldName: 'Nama'), isNotNull);
      expect(Validators.validateText('AB', fieldName: 'Nama', minLength: 3), isNotNull);
      expect(Validators.validateText('Yezha Amanando', fieldName: 'Nama', minLength: 3), isNull);
    });

    test('memvalidasi nomor telepon 10-13 digit angka', () {
      expect(Validators.validatePhone('081234567890'), isNull);
      expect(Validators.validatePhone('08123abc'), isNotNull);
      expect(Validators.validatePhone('08123'), isNotNull);
    });

    test('memvalidasi URL http/https', () {
      expect(Validators.validateUrl('https://amikom.ac.id'), isNull);
      expect(Validators.validateUrl('ftp://amikom.ac.id'), isNotNull);
    });

    test('memvalidasi password kuat', () {
      expect(Validators.validatePassword('Amikom#2026'), isNull);
      expect(Validators.validatePassword('amikom2026'), isNotNull);
    });
  });
}
