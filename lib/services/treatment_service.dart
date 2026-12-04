import 'package:supabase_flutter/supabase_flutter.dart';

typedef TreatmentMap = Map<String, dynamic>;

class TreatmentService {
  final _supabase = Supabase.instance.client;

  // Menarik semua data treatment
  Future<List<TreatmentMap>> getTreatments() async {
    try {
      final response = await _supabase
          .from('treatments')
          .select()
          .order('id', ascending: true);
      return List<TreatmentMap>.from(response);
    } catch (e) {
      throw Exception('Gagal menarik data layanan: $e');
    }
  }

  // Menambah treatment baru
  Future<void> addTreatment(
    String nama,
    int waktu,
    int harga,
    int komisi,
    bool isHeadcount,
  ) async {
    try {
      await _supabase.from('treatments').insert({
        'treatment': nama,
        'waktu_menit': waktu,
        'harga': harga,
        'komisi': komisi,
        'is_headcount': isHeadcount,
      });
    } catch (e) {
      throw Exception('Gagal menambah layanan: $e');
    }
  }

  // Mengubah data treatment
  Future<void> updateTreatment(
    int id,
    String nama,
    int waktu,
    int harga,
    int komisi,
    bool isActive,
    bool isHeadcount,
  ) async {
    try {
      await _supabase.from('treatments').update({
        'treatment': nama,
        'waktu_menit': waktu,
        'harga': harga,
        'komisi': komisi,
        'is_active': isActive,
        'is_headcount': isHeadcount,
      }).eq('id', id);
    } catch (e) {
      throw Exception('Gagal memperbarui layanan: $e');
    }
  }
}