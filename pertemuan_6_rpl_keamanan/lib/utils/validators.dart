/// Kumpulan fungsi validasi sisi klien dan sanitasi input pengguna.
class Validators {
  /// Memeriksa apakah [email] memiliki format alamat surel yang sah.
  static bool isValidEmail(String email) {
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(email.trim());
  }

  /// Memeriksa apakah [value] tidak null dan tidak kosong setelah di-trim.
  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  /// Memeriksa panjang karakter [value] berada pada rentang [min] hingga [max].
  static bool hasValidLength(String value, {int min = 1, int max = 100}) {
    final length = value.trim().length;
    return length >= min && length <= max;
  }

  /// Membersihkan input dari karakter HTML berbahaya untuk mencegah XSS.
  static String sanitize(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;')
        .trim();
  }

  /// Memvalidasi teks umum berdasarkan batas panjang karakter.
  static String? validateText(
    String? value, {
    String fieldName = 'Field',
    int minLength = 1,
    int maxLength = 100,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    if (!hasValidLength(value, min: minLength, max: maxLength)) {
      return '$fieldName harus antara $minLength-$maxLength karakter';
    }
    return null;
  }

  /// Memvalidasi format email pengguna.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!isValidEmail(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Latihan 3a: Memvalidasi nomor telepon (hanya angka, 10-13 digit).
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor telepon tidak boleh kosong';
    }
    final cleaned = value.trim();
    if (!RegExp(r'^[0-9]{10,13}$').hasMatch(cleaned)) {
      return 'Nomor telepon harus berupa angka 10-13 digit';
    }
    return null;
  }

  /// Latihan 3b: Memvalidasi URL (wajib diawali http:// atau https://).
  static String? validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'URL tidak boleh kosong';
    }
    final regex = RegExp(r'^https?://[^\s/$.?#].[^\s]*$', caseSensitive: false);
    if (!regex.hasMatch(value.trim())) {
      return 'URL harus dimulai dengan http:// atau https://';
    }
    return null;
  }

  /// Latihan 3c: Memvalidasi password kuat (minimal 8 karakter, kapital, angka, simbol).
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password harus mengandung huruf kapital';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password harus mengandung angka';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\]').hasMatch(value)) {
      return 'Password harus mengandung simbol';
    }
    return null;
  }
}
