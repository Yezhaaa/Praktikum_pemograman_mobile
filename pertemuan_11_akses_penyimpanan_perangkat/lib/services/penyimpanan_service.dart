import 'dart:convert';
import 'dart:io';

import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

import '../models/foto_dokumentasi.dart';

class PenyimpananService {
  static const String namaFolder = 'dokumentasi_lapangan';
  static const List<String> ekstensiFoto = ['.jpg', '.jpeg', '.png'];

  /// Direktori permanen khusus aplikasi untuk foto dokumentasi.
  Future<Directory> direktoriPermanen() async {
    final dokumen = await getApplicationDocumentsDirectory();
    final dir = Directory('${dokumen.path}/$namaFolder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Direktori cache/sementara (foto image_picker umumnya di sini).
  Future<Directory> direktoriSementara() => getTemporaryDirectory();

  /// Direktori eksternal khusus aplikasi (Android saja, bisa null).
  Future<String?> pathEksternal() async {
    final dir = await getExternalStorageDirectory();
    return dir?.path;
  }

  String _ekstensi(String path) {
    final titik = path.lastIndexOf('.');
    if (titik < 0) return '';
    return path.substring(titik).toLowerCase();
  }

  /// Menyalin foto dari cache ke penyimpanan permanen.
  /// Mengembalikan path permanen berkas hasil salinan.
  Future<String> salinKePermanen(String pathSumber, String id) async {
    final ekstensi = _ekstensi(pathSumber);
    if (!ekstensiFoto.contains(ekstensi)) {
      throw FormatException('Ekstensi berkas tidak didukung: $ekstensi');
    }
    final sumber = File(pathSumber);
    if (!await sumber.exists()) {
      throw FileSystemException('Berkas sumber tidak ditemukan', pathSumber);
    }
    final dir = await direktoriPermanen();
    if (pathSumber.startsWith('${dir.path}/')) return pathSumber;
    final tujuan = File('${dir.path}/foto_$id$ekstensi');
    final hasil = await sumber.copy(tujuan.path);
    return hasil.path;
  }

  /// Mendaftar berkas di direktori permanen, terbaru lebih dulu.
  Future<List<File>> daftarBerkas() async {
    final dir = await direktoriPermanen();
    final berkas = <File>[];
    await for (final entitas in dir.list()) {
      if (entitas is File) berkas.add(entitas);
    }
    final stat = <File, DateTime>{};
    for (final b in berkas) {
      stat[b] = (await b.stat()).modified;
    }
    berkas.sort((a, b) => stat[b]!.compareTo(stat[a]!));
    return berkas;
  }

  /// Menghapus berkas, hanya bila berada di direktori aplikasi.
  Future<void> hapusBerkas(String path) async {
    final dir = await direktoriPermanen();
    if (!path.startsWith('${dir.path}/')) {
      throw ArgumentError('Berkas di luar direktori aplikasi tidak boleh dihapus.');
    }
    final berkas = File(path);
    if (await berkas.exists()) await berkas.delete();
  }

  static const String namaCatatan = 'catatan_dokumentasi.json';

  Future<File> _berkasCatatan() async {
    final dir = await direktoriPermanen();
    return File('${dir.path}/$namaCatatan');
  }

  /// Menulis metadata seluruh foto ke catatan JSON pendamping.
  Future<void> simpanCatatanJson(List<FotoDokumentasi> daftar) async {
    final berkas = await _berkasCatatan();
    final isi = jsonEncode(daftar.map((f) => f.toJson()).toList());
    await berkas.writeAsString(isi, flush: true);
  }

  /// Membaca metadata foto dari catatan JSON.
  /// Mengembalikan daftar kosong bila catatan belum ada atau rusak.
  Future<List<FotoDokumentasi>> bacaCatatanJson() async {
    final berkas = await _berkasCatatan();
    if (!await berkas.exists()) return [];
    try {
      final isi = await berkas.readAsString();
      if (isi.trim().isEmpty) return [];
      final data = jsonDecode(isi) as List<dynamic>;
      return data
          .map((e) => FotoDokumentasi.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return [];
    }
  }

  /// Latihan 1: Mengekspor foto dari direktori permanen ke galeri publik.
  Future<void> eksporKeGaleriPublik(String pathPermanen) async {
    final dir = await direktoriPermanen();
    if (!pathPermanen.startsWith('${dir.path}/')) {
      throw ArgumentError(
        'Hanya berkas dari direktori permanen aplikasi yang dapat diekspor.',
      );
    }
    final berkas = File(pathPermanen);
    if (!await berkas.exists()) {
      throw FileSystemException(
        'Berkas foto tidak ditemukan di penyimpanan permanen.',
        pathPermanen,
      );
    }
    final punyaIzin = await Gal.hasPermission();
    if (!punyaIzin) {
      final diberikan = await Gal.requestPermission();
      if (!diberikan) {
        throw const FileSystemException(
          'Izin menyimpan ke galeri publik ditolak.',
        );
      }
    }
    try {
      await Gal.putImage(pathPermanen);
    } on GalException catch (e) {
      throw Exception('Ekspor galeri gagal (${e.type.name}).');
    }
  }

  static const String awalanBackup = 'catatan_backup_';

  /// Latihan 5: Menyalin catatan_dokumentasi.json ke berkas backup bertanggal.
  Future<File> backupCatatanJson() async {
    final sumber = await _berkasCatatan();
    if (!await sumber.exists()) {
      throw const FileSystemException(
        'Catatan JSON belum tersedia untuk di-backup.',
      );
    }
    final dir = await direktoriPermanen();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final tujuan = File('${dir.path}/$awalanBackup$timestamp.json');
    return sumber.copy(tujuan.path);
  }

  /// Latihan 5: Mendaftar seluruh berkas backup catatan JSON, terbaru lebih dulu.
  Future<List<File>> daftarBackupJson() async {
    final dir = await direktoriPermanen();
    final hasil = <File>[];
    await for (final entitas in dir.list()) {
      if (entitas is File) {
        final nama = entitas.path.split('/').last;
        if (nama.startsWith(awalanBackup) && nama.endsWith('.json')) {
          hasil.add(entitas);
        }
      }
    }
    final stat = <File, DateTime>{};
    for (final b in hasil) {
      stat[b] = (await b.stat()).modified;
    }
    hasil.sort((a, b) => stat[b]!.compareTo(stat[a]!));
    return hasil;
  }

  /// Latihan 5: Memulihkan catatan_dokumentasi.json dari berkas backup terpilih.
  Future<void> pulihkanCatatanJson(String pathBackup) async {
    final dir = await direktoriPermanen();
    if (!pathBackup.startsWith('${dir.path}/')) {
      throw ArgumentError(
        'Berkas backup di luar direktori aplikasi tidak diizinkan.',
      );
    }
    final sumber = File(pathBackup);
    if (!await sumber.exists()) {
      throw FileSystemException('Berkas backup tidak ditemukan.', pathBackup);
    }
    final tujuan = await _berkasCatatan();
    await sumber.copy(tujuan.path);
  }
}
