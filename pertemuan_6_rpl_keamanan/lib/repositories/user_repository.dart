import '../models/user.dart';

/// Abstraksi repository untuk mengelola data pengguna (DIP & SRP).
abstract class UserRepository {
  /// Mengambil seluruh daftar pengguna.
  Future<List<User>> getUsers();

  /// Mengambil detail pengguna berdasarkan [id].
  Future<User> getUserById(int id);
}
