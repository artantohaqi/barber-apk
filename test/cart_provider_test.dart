import 'package:flutter_test/flutter_test.dart';
import 'package:barber_apk/providers/cart_provider.dart'; 
// Catatan: Pastikan 'barber_apk' diganti sesuai nama project di pubspec.yaml Anda jika berbeda.

void main() {
  // Kelompokkan pengujian untuk CartProvider
  group('Pengujian CartProvider (Keranjang Kasir)', () {
    late CartProvider cart;

    // setUp akan selalu dijalankan SEBELUM setiap test dimulai (mereset data)
    setUp(() {
      cart = CartProvider();
    });

    test('Keranjang harus kosong saat pertama kali diinisialisasi', () {
      expect(cart.items.isEmpty, true);
      expect(cart.grandTotalHarga, 0);
    });

    test('Total harga harus sesuai saat layanan ditambahkan', () {
      // 1. Kasir menambahkan layanan Haircut
      cart.addItem(CartItem(
        barberId: 1,
        barberName: 'Budi',
        treatmentId: 1,
        treatmentName: 'Haircut',
        harga: 50000,
        komisi: 20000,
      ));

      // 2. Kasir menambahkan layanan Cuci Rambut
      cart.addItem(CartItem(
        barberId: 1,
        barberName: 'Budi',
        treatmentId: 2,
        treatmentName: 'Cuci Rambut',
        harga: 15000,
        komisi: 5000,
      ));

      // 3. Verifikasi apakah items bertambah jadi 2 dan totalnya 65.000
      expect(cart.items.length, 2);
      expect(cart.grandTotalHarga, 65000);
    });

    test('Total harga harus berkurang saat item dihapus', () {
      cart.addItem(CartItem(
        barberId: 1, barberName: 'Budi', treatmentId: 1, treatmentName: 'Haircut', harga: 50000, komisi: 20000,
      ));
      
      // Hapus item pada index 0
      cart.removeItem(0);

      // Verifikasi keranjang kembali kosong
      expect(cart.items.isEmpty, true);
      expect(cart.grandTotalHarga, 0);
    });
  });
}