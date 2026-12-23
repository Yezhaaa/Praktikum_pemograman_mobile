import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/format_ukuran.dart';
import '../utils/izin_perangkat.dart';

class DetailFotoScreen extends StatelessWidget {
  final FotoDokumentasi foto;
  final String pathFoto;

  const DetailFotoScreen({
    super.key,
    required this.foto,
    required this.pathFoto,
  });

  Future<void> _eksporKeGaleri(BuildContext context) async {
    final pathPermanen = foto.pathPermanen;
    if (pathPermanen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berkas permanen belum tersedia untuk diekspor.'),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<DokumentasiProvider>();
    final izin = await mintaIzinGaleri();
    if (!context.mounted) return;

    if (izin == StatusIzin.ditolak) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Izin galeri ditolak. Foto tidak dapat diekspor ke galeri publik.',
          ),
        ),
      );
      return;
    }

    if (izin == StatusIzin.ditolakPermanen) {
      final buka = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Izin Galeri Diperlukan'),
          content: const Text(
            'Izin akses foto/galeri ditolak permanen. '
            'Buka Pengaturan aplikasi untuk mengaktifkannya.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Buka Pengaturan'),
            ),
          ],
        ),
      );
      if (buka ?? false) await bukaPengaturanAplikasi();
      return;
    }

    try {
      await provider.eksporFotoKeGaleri(pathPermanen);
      if (!context.mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Foto berhasil diekspor ke galeri publik.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengekspor foto: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final berkas = File(pathFoto);
    return Scaffold(
      appBar: AppBar(
        title: Text(foto.judul),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_alt),
            tooltip: 'Ekspor ke Galeri',
            onPressed: () => _eksporKeGaleri(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InteractiveViewer(
              child: Image.file(
                berkas,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Text('Berkas foto tidak ditemukan di penyimpanan.'),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (foto.keterangan.isNotEmpty) Text(foto.keterangan),
                Text('Diambil: ${formatTanggal(foto.waktuAmbil)}'),
                if (foto.ukuranSetelahKompres != null)
                  Text(
                    foto.ukuranSebelumKompres != null
                        ? 'Ukuran: ${formatUkuran(foto.ukuranSebelumKompres!)} → '
                            '${formatUkuran(foto.ukuranSetelahKompres!)}'
                        : 'Ukuran tersimpan: ${formatUkuran(foto.ukuranSetelahKompres!)}',
                  ),
                if (foto.kualitasKompresi != null)
                  Text(
                    foto.kualitasKompresi! >= 100
                        ? 'Kualitas: Asli (100%)'
                        : 'Kualitas kompresi: ${foto.kualitasKompresi}%',
                  ),
                const SizedBox(height: 8),
                Text(
                  'Path: $pathFoto',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
