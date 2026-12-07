import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:haaw_3012/main.dart';

void main() {
  testWidgets('Aplikasi dibuka di halaman login dengan logo', (tester) async {
    await tester.pumpWidget(const HaAWApp());

    expect(find.text('Masuk ke HaAW'), findsOneWidget);
    expect(find.bySemanticsLabel('Logo HaAW'), findsOneWidget);
  });

  testWidgets('Login menolak form kosong dan menampilkan pesan error',
      (tester) async {
    await tester.pumpWidget(const HaAWApp());

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });
}
