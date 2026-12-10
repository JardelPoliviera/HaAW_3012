import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/pages/auth_gate.dart';
import 'package:haaw_3012/pages/login_page.dart';
import 'package:haaw_3012/services/auth_service.dart';

/// AuthService palsu: authStateChanges mengirim "belum login" (null)
/// tanpa menghubungi Firebase.
class FakeAuthServiceBelumLogin extends AuthService {
  @override
  Stream<User?> authStateChanges() => Stream.value(null);
}

void main() {
  testWidgets('AuthGate menampilkan login jika belum ada user', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AuthGate(authService: FakeAuthServiceBelumLogin())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke HaAW'), findsOneWidget);
    expect(find.bySemanticsLabel('Logo HaAW'), findsOneWidget);
  });

  testWidgets('Login menolak form kosong dan menampilkan pesan error', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });
}
