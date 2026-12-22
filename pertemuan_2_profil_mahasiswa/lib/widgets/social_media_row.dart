import 'package:flutter/material.dart';

class SocialMediaRow extends StatelessWidget {
  const SocialMediaRow({super.key});

  void _showSocialSnackBar(BuildContext context, String platform) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka profil $platform Yezha...'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Instagram',
          icon: const Icon(Icons.camera_alt_outlined, color: Colors.pink),
          onPressed: () => _showSocialSnackBar(context, 'Instagram'),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'LinkedIn',
          icon: const Icon(Icons.work_outline, color: Colors.blueAccent),
          onPressed: () => _showSocialSnackBar(context, 'LinkedIn'),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'GitHub',
          icon: const Icon(Icons.code, color: Colors.black87),
          onPressed: () => _showSocialSnackBar(context, 'GitHub'),
        ),
      ],
    );
  }
}
