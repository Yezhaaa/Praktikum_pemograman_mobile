import 'package:permission_handler/permission_handler.dart';

/// Hasil pemeriksaan izin akses perangkat.
enum StatusIzin { diizinkan, ditolak, ditolakPermanen }

/// Meminta izin kamera sesuai prinsip least privilege.
Future<StatusIzin> mintaIzinKamera() async {
  final status = await Permission.camera.request();
  return _petakanStatus(status);
}

/// Meminta izin galeri/foto sesuai prinsip least privilege.
Future<StatusIzin> mintaIzinGaleri() async {
  final status = await Permission.photos.request();
  return _petakanStatus(status);
}

StatusIzin _petakanStatus(PermissionStatus status) {
  if (status.isGranted || status.isLimited) {
    return StatusIzin.diizinkan;
  }
  if (status.isPermanentlyDenied || status.isRestricted) {
    return StatusIzin.ditolakPermanen;
  }
  return StatusIzin.ditolak;
}

/// Membuka halaman Pengaturan aplikasi saat izin ditolak permanen.
Future<void> bukaPengaturanAplikasi() async {
  await openAppSettings();
}
