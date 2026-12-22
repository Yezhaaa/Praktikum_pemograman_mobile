import '../models/user.dart';
import '../services/api_service.dart';
import 'user_repository.dart';

/// Implementasi konkret [UserRepository] yang memanfaatkan [ApiService].
class UserRepositoryImpl implements UserRepository {
  final ApiService _apiService;

  UserRepositoryImpl({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  @override
  Future<List<User>> getUsers() => _apiService.getUsers();

  @override
  Future<User> getUserById(int id) => _apiService.getUserById(id);
}
