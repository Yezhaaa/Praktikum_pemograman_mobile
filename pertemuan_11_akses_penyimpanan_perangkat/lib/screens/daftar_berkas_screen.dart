import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dokumentasi_provider.dart';
import '../utils/format_ukuran.dart';
import 'detail_foto_screen.dart';

enum UrutanBerkas {
  tanggalTerbaru,
  tanggalTerlama,
  ukuranTerbesar,
  ukuranTerkecil,
}

class DaftarBerkasScreen extends StatefulWidget {
  const DaftarBerkasScreen({super.key});

  @override
  State<DaftarBerkasScreen> createState() => _DaftarBerkasScreenState();
}

class _DaftarBerkasScreenState extends State<DaftarBerkasScreen> {
  final TextEditingController _pencarianController = TextEditingController();
  late Future<List<(File, int, DateTime)>> _berkasFuture;
  String _kataKunci = '';
  UrutanBerkas _urutan = UrutanBerkas.tanggalTerbaru;

  @override
  void initState() {
    super.initState();
    _berkasFuture = _muatBerkas();
  }

  @override
  void dispose() {
    _pencarianController.dispose();
    super.dispose();
  }

  Future<List<(File, int, DateTime)>> _muatBerkas() async {
    final provider = context.read<DokumentasiProvider>();
    final berkas = await provider.daftarBerkas();
    final hasil = <(File, int, DateTime)>[];
    for (final b in berkas) {
      final stat = await b.stat();
      hasil.add((b, stat.size, stat.modified));
    }
    return hasil;
  }

  void _segarkan() {
    setState(() {
      _berkasFuture = _muatBerkas();
    });
  }

  bool _berkasGambar(String path) {
    final p = path.toLowerCase();
    return p.endsWith('.jpg') || p.endsWith('.jpeg') || p.endsWith('.png');
  }

  List<(File, int, DateTime)> _saringBerkas(
    List<(File, int, DateTime)> sumber,
  ) {
    final kata = _kataKunci.trim().toLowerCase();
    final hasil = kata.isEmpty
        ? List.of(sumber)
        : sumber
            .where(
              (item) => namaBerkas(item.$1.path).toLowerCase().contains(kata),
            )
            .toList();

    switch (_urutan) {
      case UrutanBerkas.tanggalTerbaru:
        hasil.sort((a, b) => b.$3.compareTo(a.$3));
      case UrutanBerkas.tanggalTerlama:
        hasil.sort((a, b) => a.$3.compareTo(b.$3));
      case UrutanBerkas.ukuranTerbesar:
        hasil.sort((a, b) => b.$2.compareTo(a.$2));
      case UrutanBerkas.ukuranTerkecil:
        hasil.sort((a, b) => a.$2.compareTo(b.$2));
    }
    return hasil;
  }

  Future<void> _konfirmasiHapus(File berkas) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Berkas'),
        content: Text('Hapus ${namaBerkas(berkas.path)} dari penyimpanan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true || !mounted) return;
    await context.read<DokumentasiProvider>().hapusBerkasDariPath(berkas.path);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berkas dihapus dari penyimpanan.')),
    );
    _segarkan();
  }

  Future<void> _backupCatatan() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final hasil = await context.read<DokumentasiProvider>().backupCatatanJson();
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Backup tersimpan: ${namaBerkas(hasil.path)}'),
        ),
      );
      _segarkan();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal membuat backup: $e')),
      );
    }
  }

  Future<void> _dialogRestoreCatatan() async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<DokumentasiProvider>();
    final daftarBackup = await provider.daftarBackupJson();
    if (!mounted) return;
    if (daftarBackup.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Belum ada berkas backup catatan JSON.')),
      );
      return;
    }

    final terpilih = await showDialog<File>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pilih Backup JSON'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: daftarBackup.length,
            itemBuilder: (_, idx) {
              final b = daftarBackup[idx];
              return ListTile(
                leading: const Icon(Icons.restore),
                title: Text(namaBerkas(b.path)),
                onTap: () => Navigator.pop(dialogContext, b),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
    if (terpilih == null || !mounted) return;

    try {
      await provider.pulihkanCatatanJson(terpilih.path);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Catatan dipulihkan dari ${namaBerkas(terpilih.path)}.',
          ),
        ),
      );
      _segarkan();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal memulihkan catatan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Berkas'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.backup),
            tooltip: 'Backup & Restore JSON',
            onSelected: (aksi) {
              if (aksi == 'backup') {
                _backupCatatan();
              } else if (aksi == 'restore') {
                _dialogRestoreCatatan();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'backup',
                child: Text('Backup Catatan JSON'),
              ),
              PopupMenuItem(
                value: 'restore',
                child: Text('Restore dari Backup'),
              ),
            ],
          ),
          PopupMenuButton<UrutanBerkas>(
            icon: const Icon(Icons.sort),
            tooltip: 'Urutkan Berkas',
            initialValue: _urutan,
            onSelected: (pilihan) => setState(() => _urutan = pilihan),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: UrutanBerkas.tanggalTerbaru,
                child: Text('Tanggal: Terbaru'),
              ),
              PopupMenuItem(
                value: UrutanBerkas.tanggalTerlama,
                child: Text('Tanggal: Terlama'),
              ),
              PopupMenuItem(
                value: UrutanBerkas.ukuranTerbesar,
                child: Text('Ukuran: Terbesar'),
              ),
              PopupMenuItem(
                value: UrutanBerkas.ukuranTerkecil,
                child: Text('Ukuran: Terkecil'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan',
            onPressed: _segarkan,
          ),
        ],
      ),
      body: FutureBuilder<List<(File, int, DateTime)>>(
        future: _berkasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal membaca berkas: ${snapshot.error}'));
          }
          final semuaBerkas = snapshot.data ?? [];
          if (semuaBerkas.isEmpty) {
            return const Center(
              child: Text('Belum ada berkas di penyimpanan permanen.'),
            );
          }

          final daftar = _saringBerkas(semuaBerkas);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  controller: _pencarianController,
                  decoration: InputDecoration(
                    hintText: 'Cari nama berkas...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _kataKunci.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              _pencarianController.clear();
                              setState(() => _kataKunci = '');
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (nilai) => setState(() => _kataKunci = nilai),
                ),
              ),
              Expanded(
                child: daftar.isEmpty
                    ? Center(
                        child: Text(
                          'Tidak ada berkas yang cocok dengan "$_kataKunci".',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        itemCount: daftar.length,
                        itemBuilder: (context, indeks) {
                          final (berkas, ukuran, diubah) = daftar[indeks];
                          final gambar = _berkasGambar(berkas.path);
                          final provider = context.read<DokumentasiProvider>();
                          final fotoMeta = gambar
                              ? provider.daftarFoto
                                  .where((item) => item.pathTampil == berkas.path)
                                  .firstOrNull
                              : null;
                          final infoKompresi = fotoMeta?.kualitasKompresi != null
                              ? (fotoMeta!.kualitasKompresi! >= 100
                                  ? ' • Asli'
                                  : ' • Q${fotoMeta.kualitasKompresi}%')
                              : '';
                          return ListTile(
                            leading: gambar
                                ? Image.file(
                                    berkas,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.description, size: 40),
                            title: Text(namaBerkas(berkas.path)),
                            subtitle: Text(
                              '${formatUkuran(ukuran)}$infoKompresi • ${formatTanggal(diubah)}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              tooltip: 'Hapus berkas',
                              onPressed: () => _konfirmasiHapus(berkas),
                            ),
                            onTap: gambar
                                ? () {
                                    final provider =
                                        context.read<DokumentasiProvider>();
                                    final cocok = provider.daftarFoto.where(
                                      (item) => item.pathTampil == berkas.path,
                                    );
                                    if (cocok.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Metadata foto tidak ditemukan.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    final foto = cocok.first;
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailFotoScreen(
                                          foto: foto,
                                          pathFoto: foto.pathTampil,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
