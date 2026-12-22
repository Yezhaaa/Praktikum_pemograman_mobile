import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Latihan 4: Refactoring UserProvider menjadi ChangeNotifier (Provider package)
/// sekaligus mengelola Dark Mode (Latihan 1), Visit Counter (Latihan 2),
/// Daftar Favorit (Latihan 3), dan Validasi Keamanan (Latihan 5).
class UserProvider extends ChangeNotifier {
  User _user = const User(name: '', email: '');
  bool _isLoading = true;
  bool _isDarkMode = false;
  int _visitCount = 0;
  List<String> _favorites = [];

  User get user => _user;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  int get visitCount => _visitCount;
  List<String> get favorites => List.unmodifiable(_favorites);

  UserProvider() {
    _initializeAppState();
  }

  Future<void> _initializeAppState() async {
    final prefs = await SharedPreferences.getInstance();

    final name = prefs.getString('user_name') ?? '';
    final email = prefs.getString('user_email') ?? '';
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final dark = prefs.getBool('is_dark_mode') ?? false;
    final favs = prefs.getStringList('favorites') ?? ['Pemrograman Mobile', 'Flutter UI'];

    // Latihan 2: Increment counter setiap aplikasi dibuka
    final currentVisits = (prefs.getInt('visit_count') ?? 0) + 1;
    await prefs.setInt('visit_count', currentVisits);

    _user = User(name: name, email: email, isLoggedIn: isLoggedIn);
    _isDarkMode = dark;
    _visitCount = currentVisits;
    _favorites = favs;
    _isLoading = false;
    notifyListeners();
  }

  // Latihan 1: Toggle Dark Mode
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', _isDarkMode);
  }

  // Latihan 5: Validasi keamanan & simpan profil (tanpa password plaintext!)
  Future<String?> updateUserSecurely(User newUser) async {
    // Cek karakter berbahaya / XSS seperti <script>
    final dangerousPattern = RegExp(r'(<script|</script|<|>|javascript:)', caseSensitive: false);
    if (dangerousPattern.hasMatch(newUser.name) || dangerousPattern.hasMatch(newUser.email)) {
      return 'Input ditolak: terdeteksi karakter atau tag berbahaya!';
    }

    final prefs = await SharedPreferences.getInstance();
    final registeredEmails = prefs.getStringList('registered_emails') ?? [];
    final previousEmail = _user.email.toLowerCase();
    final candidateEmail = newUser.email.toLowerCase();

    if (candidateEmail != previousEmail && registeredEmails.contains(candidateEmail)) {
      return 'Email sudah digunakan pada sesi sebelumnya!';
    }

    _isLoading = true;
    notifyListeners();

    await prefs.setString('user_name', newUser.name);
    await prefs.setString('user_email', newUser.email);
    await prefs.setBool('is_logged_in', newUser.isLoggedIn);

    if (!registeredEmails.contains(candidateEmail)) {
      registeredEmails.add(candidateEmail);
      await prefs.setStringList('registered_emails', registeredEmails);
    }

    _user = newUser;
    _isLoading = false;
    notifyListeners();
    return null;
  }

  // Latihan 3: Tambah & hapus daftar favorit
  Future<void> addFavorite(String item) async {
    final trimmed = item.trim();
    if (trimmed.isEmpty || _favorites.contains(trimmed)) return;
    _favorites = [..._favorites, trimmed];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites);
  }

  Future<void> removeFavorite(String item) async {
    _favorites = _favorites.where((e) => e != item).toList();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.setBool('is_logged_in', false);

    _user = _user.copyWith(name: '', isLoggedIn: false);
    notifyListeners();
  }
}
