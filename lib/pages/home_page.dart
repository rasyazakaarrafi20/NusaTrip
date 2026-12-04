import 'dart:async';

import 'package:flutter/material.dart';

import '../fungsi/favorite_data.dart';
import '../fungsi/auth_guard.dart';
import '../fungsi/wisata_data.dart' as data_lokal;
import '../models/kategori.dart';
import '../models/wisata.dart';
import '../services/wisata_service.dart';
import '../widgets/category_section.dart';
import '../widgets/destination_card.dart';
import '../widgets/explore_banner.dart';
import 'search_page.dart';
import 'detail_wisata.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String search = '';
  String kategoriDipilih = 'Semua';

  List<Wisata> _daftarWisata = [];
  List<Kategori> _daftarKategori = [];

  bool _sedangMemuat = true;
  bool _menggunakanFallback = false;

  late final PageController _bannerController;
  Timer? _bannerTimer;
  int _bannerIndex = 0;

  List<Wisata> _destinasiTerbaik = [];

  @override
  void initState() {
    super.initState();

    _bannerController = PageController();
    AuthGuard.session.addListener(_onAuthChanged);

    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted ||
          !_bannerController.hasClients ||
          _destinasiTerbaik.length <= 1) {
        return;
      }

      final nextIndex = (_bannerIndex + 1) % _destinasiTerbaik.length;

      _bannerController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });

    _muatData();
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    AuthGuard.session.removeListener(_onAuthChanged);
    _bannerController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    setState(() {});

    if (!AuthGuard.isLoggedIn) {
      FavoriteData.favorit.clear();
      return;
    }

    if (_daftarWisata.isNotEmpty) {
      FavoriteData.muatFavorit(_daftarWisata).then((_) {
        if (mounted) setState(() {});
      }).catchError((Object error) {
        debugPrint('Gagal sinkronisasi favorit Home: $error');
      });
    }
  }

  void _bukaDetail(Wisata tempat) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailWisata(wisata: tempat)),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _bukaProfil() async {
    final lanjut = await AuthGuard.checkAuthAndProceed(
      context,
      feature: 'melihat profil dan akunmu',
    );
    if (!lanjut || !mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfilePage()),
    );
  }

  Future<void> _ubahFavorit(Wisata tempat) async {
    if (!await AuthGuard.checkAuthAndProceed(context)) return;
    if (FavoriteData.cekFavorit(tempat)) {
      await FavoriteData.hapus(tempat);
    } else {
      await FavoriteData.tambah(tempat);
    }
    if (mounted) setState(() {});
  }

  Future<void> _muatData() async {
    if (mounted) {
      setState(() {
        _sedangMemuat = true;
      });
    }

    bool fallback = false;

    try {
      final hasilWisata = await WisataService().ambilDestinasi();

      debugPrint('========== DAFTAR DESTINASI API ==========');

      for (final item in hasilWisata) {
        debugPrint(
          'ID: ${item.id} | '
          'SLUG: ${item.slug} | '
          'NAMA: ${item.nama}',
        );
      }

      debugPrint('========== SELESAI ==========');

      if (hasilWisata.isNotEmpty) {
        _daftarWisata = hasilWisata;
      } else {
        _daftarWisata = data_lokal.wisata;
        fallback = true;
      }
    } catch (e) {
      debugPrint('Gagal mengambil destinasi API: $e');
      _daftarWisata = data_lokal.wisata;
      fallback = true;
    }

    _daftarKategori = _kategoriFallback();

    try {
      await FavoriteData.muatFavorit(_daftarWisata);
    } catch (e) {
      debugPrint('Gagal sinkronisasi favorit Home: $e');
    }

    if (!mounted) return;

    _ambilDestinasiTerbaik();

    setState(() {
      _menggunakanFallback = fallback;
      _sedangMemuat = false;
      _bannerIndex = 0;
    });

    debugPrint('Jumlah destinasi Home: ${_daftarWisata.length}');
    debugPrint('Jumlah kategori Home: ${_daftarKategori.length}');
  }

  void _ambilDestinasiTerbaik() {
    final salinan = List<Wisata>.from(_daftarWisata);

    salinan.sort((a, b) {
      final ratingA = double.tryParse(a.rating) ?? 0.0;
      final ratingB = double.tryParse(b.rating) ?? 0.0;
      return ratingB.compareTo(ratingA);
    });

    _destinasiTerbaik = salinan.take(5).toList();
  }

  List<Kategori> _kategoriFallback() {
    return [
      Kategori(id: 0, nama: 'Semua', icon: Icons.grid_view, slug: 'semua'),
      Kategori(id: 1, nama: 'Arsitektur', icon: Icons.account_balance, slug: 'architecture'),
      Kategori(id: 2, nama: 'Pantai', icon: Icons.beach_access, slug: 'beach'),
      Kategori(id: 3, nama: 'Danau', icon: Icons.water, slug: 'lake'),
      Kategori(id: 4, nama: 'Gunung', icon: Icons.terrain, slug: 'mountain'),
    ];
  }

  List<Wisata> get _hasilPencarian {
    return _daftarWisata.where((tempat) {
      final kataKunci = search.toLowerCase().trim();

      final cocokSearch =
          tempat.nama.toLowerCase().contains(kataKunci) ||
          tempat.lokasi.toLowerCase().contains(kataKunci) ||
          tempat.provinsi.toLowerCase().contains(kataKunci) ||
          tempat.pulau.toLowerCase().contains(kataKunci);

      bool cocokKategori = kategoriDipilih == 'Semua';

      if (!cocokKategori) {
        final kategoriDipilihData = _daftarKategori.firstWhere(
          (item) => item.nama == kategoriDipilih,
          orElse: () => _daftarKategori.first,
        );
        final slug = kategoriDipilihData.slug;
        final aliases = switch (slug) {
          'architecture' => {'architecture', 'culture', 'arsitektur', 'budaya'},
          'beach' => {'beach', 'pantai'},
          'lake' => {'lake', 'danau'},
          'mountain' => {'mountain', 'gunung'},
          _ => {slug},
        };
        cocokKategori = tempat.daftarKategori.any((kategori) =>
            aliases.contains(kategori.nama.toLowerCase()) ||
            aliases.contains(kategori.slug.toLowerCase()));

        if (tempat.daftarKategori.isEmpty) {
          cocokKategori = aliases.contains(tempat.kategori.toLowerCase());
        }
      }

      return cocokSearch && cocokKategori;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasilPencarian = _hasilPencarian;
    final lebarLayar = MediaQuery.of(context).size.width;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? colors.primary;

    final appBarForeground =
        theme.appBarTheme.foregroundColor ?? colors.onPrimary;
    final user = AuthGuard.currentUser;
    final metadata = user?.userMetadata ?? const <String, dynamic>{};
    final identityData = <String, dynamic>{};
    for (final identity in user?.identities ?? const []) {
      if (identity.provider == 'google' && identity.identityData != null) {
        identityData.addAll(identity.identityData!);
        break;
      }
    }
    final namaUser = (metadata['full_name'] ?? metadata['name'] ??
            identityData['full_name'] ?? identityData['name'] ??
            user?.email?.split('@').first ?? 'Pengguna')
        .toString();
    final fotoUser = (metadata['avatar_url'] ??
            metadata['picture'] ??
            identityData['avatar_url'] ??
            identityData['picture'])
        ?.toString();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: 0,
        title: Text(
          'NusaTrip',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: appBarForeground,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _bukaProfil,
            style: TextButton.styleFrom(foregroundColor: appBarForeground),
            icon: Icon(Icons.person_outline, color: appBarForeground),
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
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _muatData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user == null
                              ? 'Jelajahi Indonesia 🇮🇩'
                              : 'Halo, $namaUser! 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          user == null
                              ? 'Temukan destinasi wisata terbaik di seluruh nusantara.'
                              : 'Mau liburan ke mana hari ini?',
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (user == null)
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      child: const Text('Masuk'),
                    )
                  else
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: colors.primaryContainer,
                      backgroundImage: fotoUser != null && fotoUser.isNotEmpty
                          ? NetworkImage(fotoUser)
                          : null,
                      child: fotoUser == null || fotoUser.isEmpty
                          ? Text(namaUser.isEmpty ? 'U' : namaUser[0].toUpperCase())
                          : null,
                    ),
                ],
              ),

              const SizedBox(height: 18),

              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SearchPage()),
                  );
                },
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: colors.onSurfaceVariant),
                      const SizedBox(width: 10),
                      Text(
                        'Cari destinasi...',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Text(
                'Destinasi Pilihan',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (_destinasiTerbaik.isNotEmpty)
                SizedBox(
                  height: 210,
                  child: PageView.builder(
                    controller: _bannerController,
                    itemCount: _destinasiTerbaik.length,
                    onPageChanged: (index) {
                      setState(() {
                        _bannerIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final tempat = _destinasiTerbaik[index];

                      return ExploreBanner(
                        wisata: tempat,
                        isFavorite: FavoriteData.cekFavorit(tempat),
                        onTap: () => _bukaDetail(tempat),
                        onFavorite: () => _ubahFavorit(tempat),
                      );
                    },
                  ),
                )
              else
                Container(
                  height: 210,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Belum ada destinasi untuk ditampilkan.',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),

              const SizedBox(height: 12),

              if (_destinasiTerbaik.length > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_destinasiTerbaik.length, (index) {
                    final aktif = _bannerIndex == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: aktif ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: aktif ? colors.primary : colors.outlineVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),

              const SizedBox(height: 22),

              if (_daftarKategori.isNotEmpty)
                CategorySection(
                  kategoriDipilih: kategoriDipilih,
                  daftarKategori: _daftarKategori,
                  onKategoriChanged: (kategori) {
                    setState(() {
                      kategoriDipilih = kategori;
                    });
                  },
                ),

              const SizedBox(height: 15),

              Text(
                'Destinasi Populer',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (_sedangMemuat)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (hasilPencarian.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(
                      'Destinasi tidak ditemukan',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: hasilPencarian.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: lebarLayar > 900
                        ? 4
                        : (lebarLayar > 600 ? 3 : 2),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: lebarLayar > 900
                        ? 1.0
                        : (lebarLayar > 600 ? 0.7 : 0.65),
                  ),
                  itemBuilder: (context, index) {
                    final tempat = hasilPencarian[index];

                    return DestinationCard(
                      key: ValueKey(tempat.id),
                      wisata: tempat,
                      isFavorite: FavoriteData.cekFavorit(tempat),
                      onTap: () => _bukaDetail(tempat),
                      onFavorite: () => _ubahFavorit(tempat),
                    );
                  },
                ),

              if (_menggunakanFallback && !_sedangMemuat)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Sebagian data API gagal dimuat. Data lokal digunakan sebagai cadangan.',
                    style: TextStyle(color: Colors.orange, fontSize: 11),
                  ),
                ),

              const SizedBox(height: 25),

              Center(
                child: Text(
                  '© 2026 NusaTrip',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
