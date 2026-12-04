import 'package:flutter/material.dart';

import '../fungsi/favorite_data.dart';
import '../fungsi/auth_guard.dart';
import '../models/wisata.dart';
import '../services/wisata_service.dart';
import '../widgets/wisata_image.dart';
import 'detail_wisata.dart';
import 'profile_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({
    super.key,
    this.dariNavbar = false,
  });

  final bool dariNavbar;

  @override
  State<FavoritePage> createState() => FavoritePageState();
}

class FavoritePageState extends State<FavoritePage> {
  List<Wisata> _daftarFavorit = [];
  bool _sedangMemuat = true;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    AuthGuard.session.addListener(_onAuthChanged);
    _muatFavorit();
  }

  void _onAuthChanged() {
    if (!mounted) return;

    if (!AuthGuard.isLoggedIn) {
      FavoriteData.favorit.clear();
      setState(() {
        _daftarFavorit = [];
        _sedangMemuat = false;
        _pesanError = null;
      });
      return;
    }

    _muatFavorit();
  }

  @override
  void dispose() {
    AuthGuard.session.removeListener(_onAuthChanged);
    super.dispose();
  }

  Future<void> _muatFavorit() async {
    if (!AuthGuard.isLoggedIn) {
      if (mounted) setState(() => _sedangMemuat = false);
      return;
    }
    if (mounted) {
      setState(() {
        _sedangMemuat = true;
        _pesanError = null;
      });
    }

    try {
      // Detail destinasi diambil dari API, bukan dibuat ulang di Supabase.
      final semuaWisata = await WisataService().ambilDestinasi();
      await FavoriteData.muatFavorit(semuaWisata);

      if (!mounted) return;
      setState(() {
        _daftarFavorit = List<Wisata>.from(FavoriteData.favorit);
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Favorit gagal dimuat. Periksa koneksi lalu coba lagi.';
        _sedangMemuat = false;
      });
      debugPrint('Gagal memuat halaman favorit: $e');
    }
  }

  Future<void> _masukDanMuatFavorit() async {
    final lanjut = await AuthGuard.checkAuthAndProceed(
      context,
      feature: 'melihat dan menyimpan destinasi favorit',
    );
    if (!mounted || !lanjut) return;
    await _muatFavorit();
  }

  Future<void> hapusFavorit(Wisata tempat) async {
    await FavoriteData.hapus(tempat);
    if (!mounted) return;

    setState(() {
      _daftarFavorit.removeWhere(
        (item) => item.id?.toString() == tempat.id?.toString(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? colors.primary;
    final appBarForeground =
        theme.appBarTheme.foregroundColor ?? colors.onPrimary;

    Widget isiKosong(String pesan, {bool error = false}) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              error ? Icons.cloud_off : Icons.favorite_border,
              size: 70,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 15),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (error) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _muatFavorit,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ] else ...[
              const SizedBox(height: 5),
              Text(
                'Tambahkan destinasi dengan menekan ❤️',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: 0,
        automaticallyImplyLeading: !widget.dariNavbar,
        title: Text(
          'Favorit Saya',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: appBarForeground,
          ),
        ),
        actions: widget.dariNavbar
            ? [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: appBarForeground,
                  ),
                  icon: Icon(
                    Icons.person_outline,
                    color: appBarForeground,
                  ),
                  label: Text(
                    'Profil',
                    style: TextStyle(
                      color: appBarForeground,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ]
            : null,
      ),
      body: !AuthGuard.isLoggedIn
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 64, color: colors.primary),
                    const SizedBox(height: 16),
                    Text('Masuk untuk melihat favorit',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _masukDanMuatFavorit,
                      child: const Text('Login Sekarang'),
                    ),
                  ],
                ),
              ),
            )
          : _sedangMemuat
          ? const Center(child: CircularProgressIndicator())
          : _pesanError != null
              ? isiKosong(_pesanError!, error: true)
              : _daftarFavorit.isEmpty
                  ? isiKosong('Belum ada destinasi favorit')
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = 1;
                        if (constraints.maxWidth > 900) {
                          crossAxisCount = 4;
                        } else if (constraints.maxWidth > 600) {
                          crossAxisCount = 3;
                        } else if (constraints.maxWidth > 400) {
                          crossAxisCount = 2;
                        }

                        return GridView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: _daftarFavorit.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 230,
                          ),
                          itemBuilder: (context, index) {
                            final tempat = _daftarFavorit[index];

                            return Card(
                              color: colors.surface,
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DetailWisata(wisata: tempat),
                                    ),
                                  ).then((_) {
                                    if (mounted) _muatFavorit();
                                  });
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 140,
                                      width: double.infinity,
                                      child: WisataImage(
                                        sumber: tempat.gambar,
                                        namaWisata: tempat.nama,
                                        fallbackAsset:
                                            tempat.gambarFallbackLokal,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    tempat.nama,
                                                    style: theme
                                                        .textTheme.titleSmall
                                                        ?.copyWith(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.location_on,
                                                        size: 14,
                                                        color: colors
                                                            .onSurfaceVariant,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          tempat.lokasi,
                                                          style: TextStyle(
                                                            color: colors
                                                                .onSurfaceVariant,
                                                            fontSize: 12,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () =>
                                                  hapusFavorit(tempat),
                                              icon: const Icon(
                                                Icons.favorite,
                                                color: Colors.red,
                                              ),
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
    );
  }
}
