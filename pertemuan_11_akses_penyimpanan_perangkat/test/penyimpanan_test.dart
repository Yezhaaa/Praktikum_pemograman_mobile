import 'dart:io';

import 'package:dokumentasi_lapangan/models/foto_dokumentasi.dart';
import 'package:dokumentasi_lapangan/providers/dokumentasi_provider.dart';
import 'package:dokumentasi_lapangan/services/penyimpanan_service.dart';
import 'package:dokumentasi_lapangan/utils/format_ukuran.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.rootPath);
  final String rootPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => rootPath;

  @override
  Future<String?> getTemporaryPath() async => '$rootPath/tmp';

  @override
  Future<String?> getExternalStoragePath() async => '$rootPath/ext';
}

void main() {
  late Directory tempRoot;
  late PenyimpananService service;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('pm11_test_');
    PathProviderPlatform.instance = _FakePathProvider(tempRoot.path);
    service = PenyimpananService();
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('format_ukuran utils', () {
    test('formatUkuran formats B, KB, and MB accurately', () {
      expect(formatUkuran(500), '500 B');
      expect(formatUkuran(2048), '2.0 KB');
      expect(formatUkuran(2 * 1024 * 1024), '2.00 MB');
    });

    test('formatTanggal pads single-digit components', () {
      final dt = DateTime(2026, 4, 5, 8, 9);
      expect(formatTanggal(dt), '05/04/2026 08:09');
    });

    test('namaBerkas extracts filename from full path', () {
      expect(namaBerkas('/a/b/foto_123.jpg'), 'foto_123.jpg');
    });
  });

  group('FotoDokumentasi model', () {
    test('pathTampil prefers pathPermanen over pathFoto', () {
      final f1 = FotoDokumentasi(
        id: '1',
        pathFoto: '/cache/a.jpg',
        judul: 'A',
        waktuAmbil: DateTime(2026, 1, 1),
      );
      expect(f1.pathTampil, '/cache/a.jpg');

      final f2 = f1.copyWith(pathPermanen: '/doc/foto_1.jpg');
      expect(f2.pathTampil, '/doc/foto_1.jpg');
    });

    test('JSON round-trip preserves optional compression metadata', () {
      final original = FotoDokumentasi(
        id: '42',
        pathFoto: '/cache/42.jpg',
        pathPermanen: '/doc/foto_42.jpg',
        judul: 'Uji JSON',
        keterangan: 'Catatan lapangan',
        waktuAmbil: DateTime(2026, 5, 10, 14, 30),
        ukuranSebelumKompres: 500000,
        ukuranSetelahKompres: 120000,
        kualitasKompresi: 75,
      );

      final parsed = FotoDokumentasi.fromJson(original.toJson());
      expect(parsed.id, '42');
      expect(parsed.keterangan, 'Catatan lapangan');
      expect(parsed.ukuranSebelumKompres, 500000);
      expect(parsed.ukuranSetelahKompres, 120000);
      expect(parsed.kualitasKompresi, 75);
    });
  });

  group('PenyimpananService', () {
    test('salinKePermanen validates extension and copies valid image', () async {
      final cacheFile = File('${tempRoot.path}/sample.jpg');
      await cacheFile.writeAsBytes([1, 2, 3, 4]);

      final hasil = await service.salinKePermanen(cacheFile.path, '100');
      expect(hasil.endsWith('dokumentasi_lapangan/foto_100.jpg'), isTrue);
      expect(await File(hasil).exists(), isTrue);

      final badFile = File('${tempRoot.path}/doc.pdf');
      await badFile.writeAsString('not an image');
      expect(
        () => service.salinKePermanen(badFile.path, '101'),
        throwsFormatException,
      );
    });

    test('hapusBerkas rejects path outside app directory', () async {
      final outside = File('${tempRoot.path}/outside.jpg');
      await outside.writeAsBytes([1, 2, 3]);

      await expectLater(
        () => service.hapusBerkas(outside.path),
        throwsArgumentError,
      );
      expect(await outside.exists(), isTrue);
    });

    test('bacaCatatanJson returns empty list on corrupt JSON', () async {
      final dir = await service.direktoriPermanen();
      final catatan = File('${dir.path}/${PenyimpananService.namaCatatan}');
      await catatan.writeAsString('{rusak json');

      final daftar = await service.bacaCatatanJson();
      expect(daftar, isEmpty);
    });

    test('backup and restore JSON preserve saved metadata', () async {
      final foto = FotoDokumentasi(
        id: '7',
        pathFoto: '/cache/7.jpg',
        pathPermanen: '${(await service.direktoriPermanen()).path}/foto_7.jpg',
        judul: 'Backup Uji',
        waktuAmbil: DateTime(2026, 6, 1),
      );
      await service.simpanCatatanJson([foto]);

      final backup = await service.backupCatatanJson();
      expect(await backup.exists(), isTrue);
      expect(namaBerkas(backup.path), startsWith('catatan_backup_'));

      // Kosongkan catatan utama lalu pulihkan dari backup
      await service.simpanCatatanJson([]);
      expect(await service.bacaCatatanJson(), isEmpty);

      await service.pulihkanCatatanJson(backup.path);
      final restored = await service.bacaCatatanJson();
      expect(restored.length, 1);
      expect(restored.first.judul, 'Backup Uji');
    });
  });

  group('DokumentasiProvider', () {
    test('persists added photo, filters deleted file, and deletes cleanly',
        () async {
      final cacheFile = File('${tempRoot.path}/uji.png');
      await cacheFile.writeAsBytes([10, 20, 30, 40, 50]);

      final provider = DokumentasiProvider(penyimpananService: service);
      final ok = await provider.tambahFotoDariCache(
        cacheFile.path,
        judul: 'Lokasi A',
        keterangan: 'Kondisi cerah',
      );
      expect(ok, isTrue);
      expect(provider.daftarFoto.length, 1);
      final id = provider.daftarFoto.first.id;
      final permanentPath = provider.daftarFoto.first.pathPermanen!;

      // Simulasikan restart aplikasi dengan instance baru
      final providerBaru = DokumentasiProvider(penyimpananService: service);
      await providerBaru.muatDariPenyimpanan();
      expect(providerBaru.daftarFoto.length, 1);
      expect(providerBaru.daftarFoto.first.judul, 'Lokasi A');

      // Hapus berkas & pastikan hilang dari penyimpanan dan JSON
      await providerBaru.hapusFoto(id);
      expect(providerBaru.daftarFoto, isEmpty);
      expect(await File(permanentPath).exists(), isFalse);
    });
  });
}
