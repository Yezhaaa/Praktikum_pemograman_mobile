import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/foto_dokumentasi.dart';
import '../services/kamera_service.dart';
import '../services/penyimpanan_service.dart';

class DokumentasiProvider extends ChangeNotifier {
  DokumentasiProvider({
    KameraService? kameraService,
    PenyimpananService? penyimpananService,
  })  : _kameraService = kameraService ?? KameraService(),
        _penyimpananService = penyimpananService ?? PenyimpananService();

  final KameraService _kameraService;
  final PenyimpananService _penyimpananService;

  final List<FotoDokumentasi> _daftarFoto = [];
  bool _isLoading = false;
  String? _pesanError;
  int _kualitasKompresi = KameraService.kualitasGambarDefault;

  List<FotoDokumentasi> get daftarFoto => List.unmodifiable(_daftarFoto);
  bool get isLoading => _isLoading;
  String? get pesanError => _pesanError;
  int get kualitasKompresi => _kualitasKompresi;

  void bersihkanError() {
    _pesanError = null;
    notifyListeners();
  }

  /// Mengatur kualitas kompresi (50, 75, 85, atau 100 untuk asli).
  void aturKualitasKompresi(int kualitas) {
    _kualitasKompresi = kualitas.clamp(10, 100);
    notifyListeners();
  }

  double? _lebarMaksimumUntukKualitas(int kualitas) {
    if (kualitas >= 100) return null;
    if (kualitas >= 85) return 1600;
    if (kualitas >= 70) return 1280;
    return 1024;
  }

  /// Mengambil foto (kamera/galeri) lalu menyimpannya permanen.
  Future<bool> ambilDanSimpanFoto({
    required bool dariKamera,
    String judul = '',
    String keterangan = '',
    int? kualitasKompresi,
  }) async {
    final kualitas = (kualitasKompresi ?? _kualitasKompresi).clamp(10, 100);
    final maxWidth = _lebarMaksimumUntukKualitas(kualitas);
    final imageQuality = kualitas >= 100 ? null : kualitas;

    final pathCache = dariKamera
        ? await _kameraService.ambilDariKamera(
            maxWidth: maxWidth,
            imageQuality: imageQuality,
          )
        : await _kameraService.pilihDariGaleri(
            maxWidth: maxWidth,
            imageQuality: imageQuality,
          );
    if (pathCache == null) return false; // pengguna membatalkan
    return tambahFotoDariCache(
      pathCache,
      judul: judul,
      keterangan: keterangan,
      kualitasKompresi: kualitas,
    );
  }

  /// Menyalin foto dari cache ke permanen dan mencatat metadata.
  Future<bool> tambahFotoDariCache(
    String pathCache, {
    String judul = '',
    String keterangan = '',
    int? ukuranSebelumKompres,
    int? kualitasKompresi,
  }) async {
    _isLoading = true;
    _pesanError = null;
    notifyListeners();
    try {
      final sekarang = DateTime.now();
      final id = sekarang.millisecondsSinceEpoch.toString();
      final pathPermanen =
          await _penyimpananService.salinKePermanen(pathCache, id);
      final ukuranSetelah = await File(pathPermanen).length();
      final foto = FotoDokumentasi(
        id: id,
        pathFoto: pathCache,
        pathPermanen: pathPermanen,
        judul: judul.isEmpty ? 'Dokumentasi $id' : judul,
        keterangan: keterangan,
        waktuAmbil: sekarang,
        ukuranSebelumKompres: ukuranSebelumKompres,
        ukuranSetelahKompres: ukuranSetelah,
        kualitasKompresi: kualitasKompresi ?? _kualitasKompresi,
      );
      _daftarFoto.insert(0, foto);
      await _penyimpananService.simpanCatatanJson(_daftarFoto);
      return true;
    } catch (e) {
      _pesanError = 'Gagal menyimpan foto: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat ulang daftar foto dari catatan JSON penyimpanan.
  Future<void> muatDariPenyimpanan() async {
    _isLoading = true;
    notifyListeners();
    try {
      final tersimpan = await _penyimpananService.bacaCatatanJson();
      _daftarFoto.clear();
      for (final foto in tersimpan) {
        final path = foto.pathPermanen;
        if (path != null && await File(path).exists()) {
          _daftarFoto.add(foto);
        }
      }
      _daftarFoto.sort((a, b) => b.waktuAmbil.compareTo(a.waktuAmbil));
    } catch (e) {
      _pesanError = 'Gagal memuat data tersimpan: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<File>> daftarBerkas() => _penyimpananService.daftarBerkas();

  /// Menghapus foto beserta berkas permanen dan catatan JSON-nya.
  Future<void> hapusFoto(String id) async {
    final indeks = _daftarFoto.indexWhere((f) => f.id == id);
    if (indeks < 0) return;
    final foto = _daftarFoto[indeks];
    try {
      if (foto.pathPermanen != null) {
        await _penyimpananService.hapusBerkas(foto.pathPermanen!);
      }
      _daftarFoto.removeAt(indeks);
      await _penyimpananService.simpanCatatanJson(_daftarFoto);
    } catch (e) {
      _pesanError = 'Gagal menghapus foto: $e';
    }
    notifyListeners();
  }

  /// Menghapus berkas dari DaftarBerkasScreen berdasarkan path.
  Future<void> hapusBerkasDariPath(String path) async {
    final cocok = _daftarFoto.where((f) => f.pathPermanen == path);
    if (cocok.isNotEmpty) {
      await hapusFoto(cocok.first.id);
      return;
    }
    await _penyimpananService.hapusBerkas(path);
    notifyListeners();
  }

  Future<void> perbaruiKeterangan(String id, String keterangan) async {
    final indeks = _daftarFoto.indexWhere((f) => f.id == id);
    if (indeks < 0) return;
    _daftarFoto[indeks] =
        _daftarFoto[indeks].copyWith(keterangan: keterangan);
    await _penyimpananService.simpanCatatanJson(_daftarFoto);
    notifyListeners();
  }

  /// Latihan 1: Mengekspor satu foto permanen ke galeri publik.
  Future<void> eksporFotoKeGaleri(String pathPermanen) async {
    await _penyimpananService.eksporKeGaleriPublik(pathPermanen);
  }

  /// Latihan 5: Membuat salinan backup catatan_dokumentasi.json.
  Future<File> backupCatatanJson() => _penyimpananService.backupCatatanJson();

  /// Latihan 5: Mendaftar seluruh berkas backup catatan JSON yang tersedia.
  Future<List<File>> daftarBackupJson() =>
      _penyimpananService.daftarBackupJson();

  /// Latihan 5: Memulihkan catatan dari backup lalu memuat ulang daftar foto.
  Future<void> pulihkanCatatanJson(String pathBackup) async {
    await _penyimpananService.pulihkanCatatanJson(pathBackup);
    await muatDariPenyimpanan();
  }
}
