class FotoDokumentasi {
  final String id;
  final String pathFoto;
  final String? pathPermanen;
  final String judul;
  final String keterangan;
  final DateTime waktuAmbil;
  final int? ukuranSebelumKompres;
  final int? ukuranSetelahKompres;
  final int? kualitasKompresi;

  const FotoDokumentasi({
    required this.id,
    required this.pathFoto,
    this.pathPermanen,
    required this.judul,
    this.keterangan = '',
    required this.waktuAmbil,
    this.ukuranSebelumKompres,
    this.ukuranSetelahKompres,
    this.kualitasKompresi,
  });

  /// Path yang ditampilkan UI: utamakan berkas permanen.
  String get pathTampil => pathPermanen ?? pathFoto;

  FotoDokumentasi copyWith({
    String? pathPermanen,
    String? judul,
    String? keterangan,
    int? ukuranSebelumKompres,
    int? ukuranSetelahKompres,
    int? kualitasKompresi,
  }) {
    return FotoDokumentasi(
      id: id,
      pathFoto: pathFoto,
      pathPermanen: pathPermanen ?? this.pathPermanen,
      judul: judul ?? this.judul,
      keterangan: keterangan ?? this.keterangan,
      waktuAmbil: waktuAmbil,
      ukuranSebelumKompres: ukuranSebelumKompres ?? this.ukuranSebelumKompres,
      ukuranSetelahKompres: ukuranSetelahKompres ?? this.ukuranSetelahKompres,
      kualitasKompresi: kualitasKompresi ?? this.kualitasKompresi,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pathFoto': pathFoto,
        'pathPermanen': pathPermanen,
        'judul': judul,
        'keterangan': keterangan,
        'waktuAmbil': waktuAmbil.toIso8601String(),
        if (ukuranSebelumKompres != null)
          'ukuranSebelumKompres': ukuranSebelumKompres,
        if (ukuranSetelahKompres != null)
          'ukuranSetelahKompres': ukuranSetelahKompres,
        if (kualitasKompresi != null) 'kualitasKompresi': kualitasKompresi,
      };

  factory FotoDokumentasi.fromJson(Map<String, dynamic> json) {
    return FotoDokumentasi(
      id: json['id'] as String,
      pathFoto: json['pathFoto'] as String,
      pathPermanen: json['pathPermanen'] as String?,
      judul: json['judul'] as String,
      keterangan: (json['keterangan'] as String?) ?? '',
      waktuAmbil: DateTime.parse(json['waktuAmbil'] as String),
      ukuranSebelumKompres: json['ukuranSebelumKompres'] as int?,
      ukuranSetelahKompres: json['ukuranSetelahKompres'] as int?,
      kualitasKompresi: json['kualitasKompresi'] as int?,
    );
  }
}
