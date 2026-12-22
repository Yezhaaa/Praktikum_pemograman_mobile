import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';
import '../widgets/empty_state.dart';
import '../widgets/foto_card.dart';
import 'detail_foto_screen.dart';
import 'kamera_preview_screen.dart';

enum UrutanGaleri { terbaru, terlama, judulAZ, judulZA }

/// Layar utama galeri foto dokumentasi lapangan (mendukung Latihan 1-4).
class GaleriScreen extends StatefulWidget {
  const GaleriScreen({super.key});

  @override
  State<GaleriScreen> createState() => _GaleriScreenState();
}

class _GaleriScreenState extends State<GaleriScreen> {
  final TextEditingController _pencarianController = TextEditingController();
  final Set<String> _idTerpilih = {};
  String _kataKunci = '';
  UrutanGaleri _urutan = UrutanGaleri.terbaru;

  bool get _modeSeleksi => _idTerpilih.isNotEmpty;

  @override
  void dispose() {
    _pencarianController.dispose();
    super.dispose();
  }

  List<FotoDokumentasi> _filterDanUrutkan(List<FotoDokumentasi> sumber) {
    final salinan = sumber.where((f) {
      if (_kataKunci.isEmpty) return true;
      return f.judul.toLowerCase().contains(_kataKunci.toLowerCase());
    }).toList();

    switch (_urutan) {
      case UrutanGaleri.terbaru:
        salinan.sort((a, b) => b.waktuAmbil.compareTo(a.waktuAmbil));
      case UrutanGaleri.terlama:
        salinan.sort((a, b) => a.waktuAmbil.compareTo(b.waktuAmbil));
      case UrutanGaleri.judulAZ:
        salinan.sort((a, b) => a.judul.toLowerCase().compareTo(b.judul.toLowerCase()));
      case UrutanGaleri.judulZA:
        salinan.sort((a, b) => b.judul.toLowerCase().compareTo(a.judul.toLowerCase()));
    }
    return salinan;
  }

  void _toggleSeleksi(String id) {
    setState(() {
      if (_idTerpilih.contains(id)) {
        _idTerpilih.remove(id);
      } else {
        _idTerpilih.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DokumentasiProvider>();
    final sedangMemuat = provider.sedangMemuat;
    final daftarTampil = _filterDanUrutkan(provider.daftarFoto);

    return Scaffold(
      appBar: _modeSeleksi
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(_idTerpilih.clear),
              ),
              title: Text('${_idTerpilih.length} foto dipilih'),
              backgroundColor: Colors.deepPurple[800],
              foregroundColor: Colors.white,
              actions: [
                if (_idTerpilih.length == 1)
                  IconButton(
                    tooltip: 'Ubah Judul',
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      final id = _idTerpilih.first;
                      final foto = provider.daftarFoto.firstWhere((f) => f.id == id);
                      setState(_idTerpilih.clear);
                      _tampilkanDialogUbahJudul(context, foto);
                    },
                  ),
                IconButton(
                  tooltip: 'Hapus Terpilih',
                  icon: const Icon(Icons.delete),
                  onPressed: () => _hapusTerpilih(context, provider),
                ),
              ],
            )
          : AppBar(
              title: const Text('Dokumentasi Lapangan'),
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              actions: [
                // Latihan 3c: PopupMenuButton pengurutan
                PopupMenuButton<UrutanGaleri>(
                  tooltip: 'Urutkan Galeri',
                  icon: const Icon(Icons.sort),
                  onSelected: (u) => setState(() => _urutan = u),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: UrutanGaleri.terbaru,
                      child: Text('Waktu: Terbaru'),
                    ),
                    PopupMenuItem(
                      value: UrutanGaleri.terlama,
                      child: Text('Waktu: Terlama'),
                    ),
                    PopupMenuItem(
                      value: UrutanGaleri.judulAZ,
                      child: Text('Judul: A - Z'),
                    ),
                    PopupMenuItem(
                      value: UrutanGaleri.judulZA,
                      child: Text('Judul: Z - A'),
                    ),
                  ],
                ),
              ],
            ),
      body: provider.kosong
          ? const EmptyState()
          : Column(
              children: [
                // Latihan 3a: Pencarian foto berdasarkan judul secara real-time
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    controller: _pencarianController,
                    decoration: InputDecoration(
                      hintText: 'Cari judul foto dokumentasi...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _kataKunci.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _pencarianController.clear();
                                setState(() => _kataKunci = '');
                              },
                            )
                          : null,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _kataKunci = v.trim()),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: daftarTampil.length,
                    itemBuilder: (context, indeks) {
                      final foto = daftarTampil[indeks];
                      return _itemGaleri(context, provider, foto);
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: sedangMemuat ? null : () => _tampilkanPilihanSumber(context),
        tooltip: 'Tambah foto',
        child: sedangMemuat
            ? const CircularProgressIndicator()
            : const Icon(Icons.add_a_photo),
      ),
    );
  }

  Widget _itemGaleri(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) {
    final dipilih = _idTerpilih.contains(foto.id);
    return Dismissible(
      key: ValueKey(foto.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _konfirmasiHapus(context, foto),
      onDismissed: (_) {
        provider.hapusFoto(foto.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foto "${foto.judul}" dihapus')),
        );
      },
      child: FotoCard(
        foto: foto,
        terpilih: dipilih,
        onTap: () {
          if (_modeSeleksi) {
            _toggleSeleksi(foto.id);
          } else {
            _bukaDetail(context, foto);
          }
        },
        onLongPress: () {
          if (_modeSeleksi) {
            _toggleSeleksi(foto.id);
          } else {
            _tampilkanOpsi(context, provider, foto);
          }
        },
      ),
    );
  }

  void _bukaDetail(BuildContext context, FotoDokumentasi foto) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailFotoScreen(foto: foto, pathFoto: foto.pathFoto),
      ),
    );
  }

  // Latihan 1: Dialog ubah judul foto dengan validasi tidak kosong
  Future<void> _tampilkanDialogUbahJudul(
    BuildContext context,
    FotoDokumentasi foto,
  ) async {
    final ctrl = TextEditingController(text: foto.judul);
    String? pesanError;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Ubah Judul Foto'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Judul Foto',
              errorText: pesanError,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final judulBaru = ctrl.text.trim();
                if (judulBaru.isEmpty) {
                  setDialogState(() => pesanError = 'Judul tidak boleh kosong');
                  return;
                }
                context.read<DokumentasiProvider>().ubahJudul(foto.id, judulBaru);
                Navigator.pop(dialogCtx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  Future<void> _hapusTerpilih(
    BuildContext context,
    DokumentasiProvider provider,
  ) async {
    final jumlah = _idTerpilih.length;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus Foto Terpilih'),
        content: Text('Hapus $jumlah foto yang dipilih dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (yakin == true) {
      provider.hapusBanyak(Set<String>.from(_idTerpilih));
      setState(_idTerpilih.clear);
    }
  }

  Future<bool> _konfirmasiHapus(
    BuildContext context,
    FotoDokumentasi foto,
  ) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto'),
        content: Text('Hapus foto "${foto.judul}" dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return hasil ?? false;
  }

  void _tampilkanOpsi(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility),
              title: const Text('Lihat Detail'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _bukaDetail(context, foto);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Ubah Judul'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _tampilkanDialogUbahJudul(context, foto);
              },
            ),
            ListTile(
              leading: const Icon(Icons.checklist),
              title: const Text('Pilih Banyak Foto'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _toggleSeleksi(foto.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Hapus Foto'),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final yakin = await _konfirmasiHapus(context, foto);
                if (yakin) provider.hapusFoto(foto.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _tampilkanPilihanSumber(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari Kamera (image_picker)'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _tambahFoto(context, dariKamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_enhance_outlined),
              title: const Text('Pratinjau Kamera Langsung (package camera)'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const KameraPreviewScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _tambahFoto(context, dariKamera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _tambahFoto(
    BuildContext context, {
    required bool dariKamera,
  }) async {
    final status = dariKamera
        ? await mintaIzinKamera()
        : await mintaIzinGaleri();
    if (!context.mounted) return;

    if (status == StatusIzin.ditolak) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin ditolak. Aktifkan izin untuk melanjutkan.'),
        ),
      );
      return;
    }
    if (status == StatusIzin.ditolakPermanen) {
      await _tampilkanDialogPengaturan(context);
      return;
    }

    final provider = context.read<DokumentasiProvider>();
    if (dariKamera) {
      await provider.tambahDariKamera();
    } else {
      await provider.tambahDariGaleri();
    }
  }

  Future<void> _tampilkanDialogPengaturan(BuildContext context) async {
    final buka = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin Diperlukan'),
        content: const Text(
          'Izin kamera/galeri ditolak permanen. '
          'Aktifkan izin melalui Pengaturan aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Nanti'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
    if (buka ?? false) await bukaPengaturanAplikasi();
  }
}
