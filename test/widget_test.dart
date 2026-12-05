import 'package:flutter_test/flutter_test.dart';

import 'package:haaw_3012/main.dart';

void main() {
  testWidgets('Halaman awal menampilkan sambutan HaAW', (tester) async {
    await tester.pumpWidget(const HaAWApp());

    expect(find.text('Selamat datang di HaAW'), findsOneWidget);
    expect(find.bySemanticsLabel('Logo HaAW'), findsOneWidget);
  });
}
