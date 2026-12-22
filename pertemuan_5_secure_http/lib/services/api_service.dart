import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/post.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration defaultTimeout = Duration(seconds: 10);

  // Latihan 5: Parameter timeout yang dapat dikonfigurasi (default 10 detik)
  Future<List<User>> getUsers({Duration timeout = defaultTimeout}) async {
    try {
      print('Request GET: $_baseUrl/users');
      final response = await http
          .get(Uri.parse('$_baseUrl/users'))
          .timeout(timeout);

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw ApiHttpException(
          'Gagal memuat data pengguna. Status: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw Exception(
        'Request timeout (>${timeout.inSeconds} detik). Periksa koneksi internet Anda.',
      );
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on FormatException {
      throw Exception('Format data JSON tidak valid.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<User> getUserById(int id, {Duration timeout = defaultTimeout}) async {
    try {
      print('Request GET: $_baseUrl/users/$id');
      final response = await http
          .get(Uri.parse('$_baseUrl/users/$id'))
          .timeout(timeout);

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        throw ApiHttpException(
          'Gagal memuat detail pengguna. Status: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw Exception('Request timeout. Periksa koneksi internet Anda.');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // Latihan 3: Mengambil daftar posts dari endpoint /posts
  Future<List<Post>> getPosts({Duration timeout = defaultTimeout}) async {
    try {
      print('Request GET: $_baseUrl/posts');
      final response = await http
          .get(Uri.parse('$_baseUrl/posts'))
          .timeout(timeout);

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Post.fromJson(json)).toList();
      } else {
        throw ApiHttpException(
          'Gagal memuat daftar post. Status: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw Exception('Request timeout saat memuat posts.');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on FormatException {
      throw Exception('Format data posts tidak valid.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // Latihan 1: Simulasi login dengan logging aman (tanpa mencetak token & PII)
  Future<String> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (email.trim().isNotEmpty && password.isNotEmpty) {
      final token = 'jwt_aes_${DateTime.now().millisecondsSinceEpoch}';
      // Logging aman: tidak mencetak token maupun alamat email utuh
      print('Autentikasi berhasil diproses');
      return token;
    } else {
      throw Exception('Email dan password tidak boleh kosong');
    }
  }
}

class ApiHttpException implements Exception {
  final String message;
  const ApiHttpException(this.message);

  @override
  String toString() => message;
}
