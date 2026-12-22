import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Konfigurasi aplikasi yang dimuat dari file `.env`.
///
/// Menyediakan akses terpusat ke `BASE_URL` dan `API_KEY`
/// sehingga tidak ada hardcoded credential di dalam kode sumber.
class AppConfig {
  /// Base URL untuk komunikasi REST API.
  static String get baseUrl => dotenv.env['BASE_URL'] ?? '';

  /// API key autentikasi layanan eksternal.
  static String get apiKey => dotenv.env['API_KEY'] ?? '';

  /// Batas waktu tunggu request HTTP dalam satuan detik.
  static const int timeoutSeconds = 10;

  /// Memeriksa apakah seluruh variabel lingkungan wajib sudah terisi.
  static bool isConfigured() {
    return baseUrl.isNotEmpty && apiKey.isNotEmpty;
  }
}
