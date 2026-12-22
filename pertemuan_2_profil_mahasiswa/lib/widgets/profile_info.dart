import 'package:flutter/material.dart';
import 'info_row.dart';

class ProfileInfo extends StatelessWidget {
  final String programStudi;
  final String email;
  final String lokasi;

  const ProfileInfo({
    super.key,
    required this.programStudi,
    required this.email,
    required this.lokasi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          InfoRow(icon: Icons.school, label: programStudi),
          const Divider(),
          InfoRow(icon: Icons.email, label: email),
          const Divider(),
          InfoRow(icon: Icons.location_on, label: lokasi),
        ],
      ),
    );
  }
}
