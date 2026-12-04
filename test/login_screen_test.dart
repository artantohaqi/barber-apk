import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:barber_apk/screens/login_screen.dart'; 

void main() {
  testWidgets('Layar Login harus menampilkan input Username, Password, dan Tombol MASUK', (WidgetTester tester) async {
    
    // 1. Bangun (Pump) widget ke dalam *environment* pengujian
    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
    ));

    // 2. Cari elemen berdasarkan kata-kata atau ikon
    final usernameField = find.byIcon(Icons.person);
    final passwordField = find.byIcon(Icons.lock);
    final loginButton = find.text('MASUK');

    // 3. Verifikasi (Ekspektasi) bahwa elemen tersebut benar-benar ada di layar (FindsOneWidget)
    expect(usernameField, findsOneWidget);
    expect(passwordField, findsOneWidget);
    expect(loginButton, findsOneWidget);
  });
}