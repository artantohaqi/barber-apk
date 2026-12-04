import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:barber_apk/main.dart' as app; // Mengimpor aplikasi utama Anda

void main() {
  // 1. Menyiapkan robot penguji
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Robot Uji Coba: Membuka App, Melewati Splash Screen, dan Login', (WidgetTester tester) async {
    
    // 2. Jalankan aplikasi secara nyata (ini akan memicu Supabase.initialize)
    app.main();
    
    // 3. Tunggu Splash Screen selesai (kita beri waktu maksimal 4 detik)
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // --- POSISI KITA SEKARANG ADA DI LAYAR LOGIN ---

    // 4. Cari elemen di layar Login (Kolom Username, Password, dan Tombol MASUK)
    final usernameField = find.byType(TextField).at(0); // TextField urutan pertama
    final passwordField = find.byType(TextField).at(1); // TextField urutan kedua
    final loginButton = find.text('MASUK');

    // Pastikan elemennya benar-benar ada di layar
    expect(usernameField, findsOneWidget);
    expect(passwordField, findsOneWidget);
    expect(loginButton, findsOneWidget);

    // 5. Robot mulai mengetik (GANTI DENGAN AKUN ASLI ANDA)
    await tester.enterText(usernameField, 'samuel'); 
    await tester.enterText(passwordField, 'samsam123'); 
    await tester.pumpAndSettle(); // Tunggu animasi ketik selesai

    // 6. Robot menekan tombol MASUK
    await tester.tap(loginButton);
    
    // Tunggu proses komunikasi dengan server Supabase selesai (beri waktu sekitar 3 detik)
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // --- POSISI KITA SEKARANG HARUSNYA ADA DI DASHBOARD ---

    // 7. Verifikasi apakah kita sukses masuk ke Dashboard (Cari teks 'Ringkasan Hari Ini')
    expect(find.text('Ringkasan Hari Ini'), findsOneWidget);
  });
}