import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../utils/validators.dart';
import 'post_list_screen.dart';
import 'user_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _inputController = TextEditingController();
  String _sanitizedResult = '';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RPL & Keamanan Kode'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: Icon(
                  AppConfig.isConfigured() ? Icons.verified_user : Icons.warning,
                  color: AppConfig.isConfigured() ? Colors.green : Colors.orange,
                ),
                title: const Text('Status Konfigurasi .env'),
                subtitle: Text(
                  AppConfig.isConfigured()
                      ? 'BASE_URL: ${AppConfig.baseUrl}\nAPI_KEY: [TERKONFIGURASI - DISEMBUNYIKAN]'
                      : 'Konfigurasi .env belum lengkap',
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserListScreen()),
              ),
              icon: const Icon(Icons.people),
              label: const Text('Buka UserListScreen (UserRepository)'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PostListScreen()),
              ),
              icon: const Icon(Icons.article),
              label: const Text('Buka PostListScreen (PostRepository)'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Uji Sanitasi Input Anti-XSS',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _inputController,
              decoration: const InputDecoration(
                labelText: 'Masukkan teks / payload uji',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _sanitizedResult = Validators.sanitize(v)),
            ),
            if (_sanitizedResult.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Hasil Sanitasi: $_sanitizedResult'),
            ],
          ],
        ),
      ),
    );
  }
}
