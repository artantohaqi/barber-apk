import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef StockMap = Map<String, dynamic>;

class StockService {
  final _supabase = Supabase.instance.client;

  // READ: Ambil semua data stok
  Future<List<StockMap>> getStocks() async {
    try {
      final response = await _supabase
          .from('stocks')
          .select()
          .order('stok', ascending: true);
      return List<StockMap>.from(response);
    } catch (e) {
      throw Exception('Gagal menarik data stok: $e');
    }
  }

  // CREATE: Tambah stok baru
  Future<void> addStock({
    required String stok,
    required int jumlah,
    required String satuan,
    required int hpp,
    String? keterangan,
  }) async {
    try {
      await _supabase.from('stocks').insert({
        'stok': stok,
        'jumlah': jumlah,
        'satuan': satuan,
        'hpp': hpp,
        'keterangan': (keterangan == null || keterangan.trim().isEmpty)
            ? null
            : keterangan.trim(),
        'is_active': true,
      });
    } catch (e) {
      throw Exception('Gagal menambah stok: $e');
    }
  }

  // UPDATE: Edit data stok
  Future<void> updateStock({
    required int id,
    required String stok,
    required int jumlah,
    required String satuan,
    required int hpp,
    String? keterangan,
    required bool isActive,
  }) async {
    try {
      await _supabase.from('stocks').update({
        'stok': stok,
        'jumlah': jumlah,
        'satuan': satuan,
        'hpp': hpp,
        'keterangan': (keterangan == null || keterangan.trim().isEmpty)
            ? null
            : keterangan.trim(),
        'is_active': isActive,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', id);
    } catch (e) {
      throw Exception('Gagal mengedit stok: $e');
    }
  }

  // DELETE: Hapus data stok
  Future<void> deleteStock(int id) async {
    try {
      await _supabase.from('stocks').delete().eq('id', id);
    } catch (e) {
      throw Exception('Gagal menghapus stok: $e');
    }
  }
}