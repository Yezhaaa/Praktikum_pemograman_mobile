import 'package:flutter/material.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_info.dart';
import '../widgets/social_media_row.dart';
import '../widgets/action_buttons.dart';
import 'about_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Profil Mahasiswa'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Tentang Aplikasi',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Latihan 3a: Bagian foto profil & informasi menggunakan Expanded
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      SizedBox(height: 12),
                      ProfileHeader(
                        name: 'Yezha Amanando Rifky Zafian',
                        nim: '23.11.5629',
                      ),
                      SizedBox(height: 12),
                      SocialMediaRow(),
                      SizedBox(height: 16),
                      ProfileInfo(
                        programStudi: 'S1 Informatika',
                        email: 'rifkyzafian@students.amikom.ac.id',
                        lokasi: 'Yogyakarta, Indonesia',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Latihan 3b & 4a: Tombol aksi menggunakan Flexible(flex: 1) & widget terpisah
              const Flexible(
                flex: 1,
                child: ActionButtons(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
