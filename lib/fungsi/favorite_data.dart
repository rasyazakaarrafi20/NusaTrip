import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/wisata.dart';

class FavoriteData {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Cache lokal untuk menjaga pemanggilan lama di Home, Explore, dan Search
  // tetap sinkron. Sumber penyimpanan permanen tetap tabel Supabase.
  static final List<Wisata> favorit = [];

  static bool cekFavorit(Wisata wisata) {
    if (wisata.id == null) return false;
    return favorit.any((item) => item.id?.toString() == wisata.id.toString());
  }

  // Panggil setelah daftar destinasi dari API berhasil dimuat.
  // Supabase hanya menyimpan ID; detail destinasi tetap berasal dari API.
  static Future<void> muatFavorit(List<Wisata> semuaWisata) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      favorit.clear();
      return;
    }

    try {
      final response = await _supabase
          .from('favorites')
          .select('wisata_id')
          .eq('user_id', user.id);

      final Set<String> idFavorit = response
          .map((row) => row['wisata_id'].toString())
          .toSet();

      favorit
        ..clear()
        ..addAll(
          semuaWisata.where(
            (tempat) =>
                tempat.id != null &&
                idFavorit.contains(tempat.id.toString()),
          ),
        );
    } catch (e) {
      debugPrint('Gagal memuat favorit dari Supabase: $e');
      rethrow;
    }
  }

  static Future<void> tambah(Wisata wisata) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      debugPrint('Favorit tidak dapat disimpan: pengguna belum login.');
      return;
    }
    if (wisata.id == null) {
      debugPrint('Favorit tidak dapat disimpan: ID destinasi kosong.');
      return;
    }
    if (cekFavorit(wisata)) return;

    // Update cache agar ikon langsung berubah.
    favorit.add(wisata);

    try {
      await _supabase.from('favorites').insert({
        'user_id': user.id,
        'wisata_id': wisata.id.toString(),
      });
    } catch (e) {
      // Abaikan duplikasi, tetapi kembalikan cache jika insert gagal.
      favorit.removeWhere(
        (item) => item.id?.toString() == wisata.id.toString(),
      );
      debugPrint('Gagal menambahkan favorit: $e');
    }
  }

  static Future<void> hapus(Wisata wisata) async {
    final user = _supabase.auth.currentUser;

    if (user == null || wisata.id == null) return;

    final index = favorit.indexWhere(
      (item) => item.id?.toString() == wisata.id.toString(),
    );
    final Wisata? itemDihapus = index >= 0 ? favorit[index] : null;

    favorit.removeWhere(
      (item) => item.id?.toString() == wisata.id.toString(),
    );

    try {
      await _supabase
          .from('favorites')
          .delete()
          .eq('user_id', user.id)
          .eq('wisata_id', wisata.id.toString());
    } catch (e) {
      if (itemDihapus != null && !cekFavorit(itemDihapus)) {
        favorit.insert(
          index < 0 || index > favorit.length ? favorit.length : index,
          itemDihapus,
        );
      }
      debugPrint('Gagal menghapus favorit: $e');
    }
  }
}
