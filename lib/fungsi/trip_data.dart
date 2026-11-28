
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/trip_plan.dart';

class TripData {
  static final SupabaseClient _supabase = Supabase.instance.client;

  static final List<TripPlan> rencana = [];

  static Future<void> muatRencana() async {
    final user = _supabase.auth.currentUser;

    rencana.clear();

    if (user == null) return;

    try {
      final response = await _supabase
          .from('trip_plans')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      rencana.addAll(
        response.map((data) => TripPlan.fromMap(data)),
      );
    } catch (e) {
      debugPrint('Gagal memuat rencana perjalanan: $e');
      rethrow;
    }
  }

  static Future<void> tambah(TripPlan trip) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    try {
      final response = await _supabase
          .from('trip_plans')
          .insert({
            'user_id': user.id,
            'wisata_id': trip.wisataId,
            'nama_wisata': trip.namaWisata,
            'tanggal_mulai':
                trip.tanggalMulai.toIso8601String().split('T').first,
            'tanggal_selesai':
                trip.tanggalSelesai.toIso8601String().split('T').first,
            'catatan': trip.catatan,
          })
          .select()
          .single();

      rencana.insert(0, TripPlan.fromMap(response));
      debugPrint('TRIP INSERT BERHASIL: $response');
    } catch (e) {
      debugPrint('Gagal menyimpan rencana perjalanan: $e');
      rethrow;
    }
  }

  // UPDATE RENCANA PERJALANAN
  static Future<void> update(TripPlan trip) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    try {
      final response = await _supabase
          .from('trip_plans')
          .update({
            'tanggal_mulai':
                trip.tanggalMulai.toIso8601String().split('T').first,
            'tanggal_selesai':
                trip.tanggalSelesai.toIso8601String().split('T').first,
            'catatan': trip.catatan,
          })
          .eq('id', trip.id)
          .eq('user_id', user.id)
          .select()
          .single();

      final tripTerbaru = TripPlan.fromMap(response);

      final index = rencana.indexWhere(
        (item) => item.id == trip.id,
      );

      if (index != -1) {
        rencana[index] = tripTerbaru;
      }

      debugPrint('TRIP UPDATE BERHASIL: $response');
    } catch (e) {
      debugPrint('Gagal memperbarui rencana perjalanan: $e');
      rethrow;
    }
  }

  static Future<void> hapus(TripPlan trip) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    try {
      await _supabase
          .from('trip_plans')
          .delete()
          .eq('id', trip.id)
          .eq('user_id', user.id);

      rencana.removeWhere((item) => item.id == trip.id);
    } catch (e) {
      debugPrint('Gagal menghapus rencana perjalanan: $e');
      rethrow;
    }
  }
}
