/// Model data untuk satu foto dokumentasi lapangan.
///
/// [pathFoto] adalah path berkas foto hasil tangkapan kamera atau
/// pilihan dari galeri. Pada pertemuan ini foto dikelola di dalam state.
class FotoDokumentasi {
  final String id;
  final String pathFoto;
  final String judul;
  final DateTime waktuAmbil;

  const FotoDokumentasi({
    required this.id,
    required this.pathFoto,
    required this.judul,
    required this.waktuAmbil,
  });

  /// Membuat [FotoDokumentasi] baru dari path hasil tangkapan.
  factory FotoDokumentasi.dariPath(String pathFoto) {
    final sekarang = DateTime.now();
    return FotoDokumentasi(
      id: sekarang.millisecondsSinceEpoch.toString(),
      pathFoto: pathFoto,
      judul: 'Foto ${_formatTanggal(sekarang)}',
      waktuAmbil: sekarang,
    );
  }

  static String _formatTanggal(DateTime waktu) {
    String dua(int nilai) => nilai.toString().padLeft(2, '0');
    return '${dua(waktu.day)}-${dua(waktu.month)}-${waktu.year} '
        '${dua(waktu.hour)}:${dua(waktu.minute)}';
  }

  /// Copy with untuk update sebagian, misalnya mengganti judul.
  FotoDokumentasi copyWith({
    String? id,
    String? pathFoto,
    String? judul,
    DateTime? waktuAmbil,
  }) {
    return FotoDokumentasi(
      id: id ?? this.id,
      pathFoto: pathFoto ?? this.pathFoto,
      judul: judul ?? this.judul,
      waktuAmbil: waktuAmbil ?? this.waktuAmbil,
    );
  }
}
