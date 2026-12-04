import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../fungsi/theme_controller.dart';
import '../fungsi/auth_guard.dart';
import '../fungsi/favorite_data.dart';
import '../fungsi/user_data.dart';

import 'about_me.dart';
import 'account_page.dart';
import 'favorite_page.dart';
import 'trip_page.dart';

import '../widgets/profile_header.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/profile_logout_button.dart';
import '../widgets/profile_stats.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int jumlahReview = 0;
  bool memuatReview = true;

  @override
  void initState() {
    super.initState();
    AuthGuard.session.addListener(_onAuthChanged);

    if (AuthGuard.isLoggedIn) {
      _muatJumlahReview();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final lanjut = await AuthGuard.checkAuthAndProceed(
          context,
          feature: 'melihat profil dan akunmu',
        );
        if (!mounted) return;
        if (!lanjut) Navigator.maybePop(context);
      });
    }
  }

  void _onAuthChanged() {
    if (!mounted) return;

    final user = AuthGuard.currentUser;
    setState(() {
      if (user == null) {
        jumlahReview = 0;
        memuatReview = false;
      } else {
        memuatReview = true;
      }
    });

    if (user != null) _muatJumlahReview();
  }

  Future<void> _muatJumlahReview() async {
    final supabase = Supabase.instance.client;
    final user = AuthGuard.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        jumlahReview = 0;
        memuatReview = false;
      });
      return;
    }

    try {
      final response = await supabase
          .from('reviews')
          .select('id')
          .eq('user_id', user.id);

      if (!mounted) return;
      if (AuthGuard.currentUser?.id != user.id) return;

      setState(() {
        jumlahReview = response.length;
        memuatReview = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat jumlah review: $e');

      if (!mounted) return;

      setState(() {
        memuatReview = false;
      });
    }
  }

  Future<void> _bukaAkun() async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AccountPage(),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      setState(() {});
      _muatJumlahReview();
    }
  }

  @override
  void dispose() {
    AuthGuard.session.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const biru = Color(0xFF2563EB);

    final user = AuthGuard.currentUser;
    final metadata = user?.userMetadata ?? const <String, dynamic>{};
    final identityData = <String, dynamic>{};
    for (final identity in user?.identities ?? const []) {
      if (identity.provider == 'google' && identity.identityData != null) {
        identityData.addAll(identity.identityData!);
        break;
      }
    }
    final namaUser = metadata['full_name'] ??
        metadata['name'] ??
        identityData['full_name'] ??
        identityData['name'] ??
        user?.email?.split('@').first ??
        'Pengguna NusaTrip';

    final emailUser = user?.email ?? '-';
    final fotoUser = metadata['avatar_url'] ??
        metadata['picture'] ??
        identityData['avatar_url'] ??
        identityData['picture'];

    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, child) {
        final isDark = ThemeController.instance.isDarkMode;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            backgroundColor:
                theme.appBarTheme.backgroundColor ?? colors.primary,
            foregroundColor:
                theme.appBarTheme.foregroundColor ?? colors.onPrimary,
            title: const Text(
              'Profil',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                onPressed: _muatJumlahReview,
                tooltip: 'Refresh statistik',
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          body: RefreshIndicator(
            onRefresh: _muatJumlahReview,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // HEADER PROFIL
                  ProfileHeader(
                    nama: namaUser.toString(),
                    email: emailUser,
                    fotoProfilUrl: fotoUser?.toString(),
                    fotoProfil: userAktif?.fotoProfil,
                    gunakanFluttermoji:
                        user?.userMetadata?['avatar_mode'] == 'fluttermoji',
                  ),

                  const SizedBox(height: 25),

                  // STATISTIK PROFIL
                  ProfileStats(
                    jumlahFavorit: FavoriteData.favorit.length,
                    jumlahReview: memuatReview ? 0 : jumlahReview,
                  ),

                  if (memuatReview)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                    ),

                  const SizedBox(height: 25),

                  // MENU FAVORIT
                  ProfileMenuItem(
                    icon: Icons.favorite,
                    iconColor: Colors.red,
                    title: 'Favorit',
                    subtitle: 'Destinasi tersimpan',
                    onTap: () async {
                      if (!await AuthGuard.checkAuthAndProceed(context)) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FavoritePage(),
                        ),
                      );
                    },
                  ),

                  // MENU RENCANA PERJALANAN
                  ProfileMenuItem(
                    icon: Icons.calendar_month,
                    iconColor: biru,
                    title: 'Rencana Perjalanan',
                    subtitle: 'Lihat dan kelola perjalanan',
                    onTap: () async {
                      if (!await AuthGuard.checkAuthAndProceed(
                        context,
                        feature: 'melihat dan mengelola rencana perjalananmu',
                      )) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TripPage(),
                        ),
                      );
                    },
                  ),

                  // MENU AKUN
                  ProfileMenuItem(
                    icon: Icons.person,
                    iconColor: biru,
                    title: 'Akun',
                    subtitle: 'Ubah nama, email, dan foto profil',
                    onTap: _bukaAkun,
                  ),

                  // MENU ABOUT
                  ProfileMenuItem(
                    icon: Icons.info,
                    iconColor: Colors.green,
                    title: 'About NusaTrip',
                    subtitle: 'Tentang aplikasi',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AboutMe(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // DARK MODE
                  Card(
                    child: SwitchListTile(
                      secondary: Icon(
                        isDark
                            ? Icons.dark_mode
                            : Icons.light_mode,
                        color: colors.primary,
                      ),
                      title: const Text(
                        'Dark Mode',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        isDark
                            ? 'Tampilan gelap aktif'
                            : 'Tampilan terang aktif',
                      ),
                      value: isDark,
                      activeThumbColor: colors.primary,
                      onChanged: (value) {
                        ThemeController.instance.setDarkMode(value);
                      },
                    ),
                  ),

                  const SizedBox(height: 15),

                  // LOGOUT
                  ProfileLogoutButton(
                    onTap: () async {
                      await Supabase.instance.client.auth.signOut();

                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/home',
                          (route) => false,
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
