import '../models/post.dart';

/// Abstraksi repository untuk operasi data [Post].
abstract class PostRepository {
  /// Mengambil daftar semua artikel dari sumber data.
  Future<List<Post>> getPosts();
}
