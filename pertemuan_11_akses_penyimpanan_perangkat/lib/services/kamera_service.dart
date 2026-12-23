import 'package:image_picker/image_picker.dart';

/// Service akses kamera dan galeri perangkat dengan kompresi ukuran.
class KameraService {
  final ImagePicker _picker = ImagePicker();

  static const double lebarMaksimumDefault = 1280;
  static const int kualitasGambarDefault = 75;

  /// Mengambil foto baru dari kamera perangkat.
  Future<String?> ambilDariKamera({
    double? maxWidth = lebarMaksimumDefault,
    int? imageQuality = kualitasGambarDefault,
  }) async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: maxWidth,
      imageQuality: imageQuality,
    );
    return hasil?.path;
  }

  /// Memilih foto yang sudah ada dari galeri perangkat.
  Future<String?> pilihDariGaleri({
    double? maxWidth = lebarMaksimumDefault,
    int? imageQuality = kualitasGambarDefault,
  }) async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxWidth,
      imageQuality: imageQuality,
    );
    return hasil?.path;
  }
}
