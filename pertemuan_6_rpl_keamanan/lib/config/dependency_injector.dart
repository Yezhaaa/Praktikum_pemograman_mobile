import 'package:flutter/material.dart';
import '../repositories/post_repository.dart';
import '../repositories/post_repository_impl.dart';
import '../repositories/user_repository.dart';
import '../repositories/user_repository_impl.dart';
import '../services/api_service.dart';

/// Container Dependency Injection sederhana dengan singleton [ApiService].
class DependencyInjector {
  DependencyInjector._internal() {
    apiService = ApiService();
    userRepository = UserRepositoryImpl(apiService: apiService);
    postRepository = PostRepositoryImpl(apiService: apiService);
  }

  static final DependencyInjector instance = DependencyInjector._internal();

  late final ApiService apiService;
  late final UserRepository userRepository;
  late final PostRepository postRepository;
}

/// InheritedWidget untuk menyuplai dependency ke seluruh widget tree.
class DependencyScope extends InheritedWidget {
  final DependencyInjector injector;

  const DependencyScope({
    super.key,
    required this.injector,
    required super.child,
  });

  static DependencyInjector of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DependencyScope>();
    return scope?.injector ?? DependencyInjector.instance;
  }

  @override
  bool updateShouldNotify(DependencyScope oldWidget) =>
      oldWidget.injector != injector;
}
