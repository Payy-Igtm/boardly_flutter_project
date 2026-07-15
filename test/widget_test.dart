// widget_test.dart yang sudah disesuaikan secara mandiri tanpa error 'MyApp'

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boardly_app/main.dart';

void main() {
  testWidgets('Boardly App basic login render test', (WidgetTester tester) async {
    // Build BoardlyApp di dalam ProviderScope karena menggunakan Riverpod
    await tester.pumpWidget(
      const ProviderScope(
        child: BoardlyApp(),
      ),
    );

    // Memverifikasi bahwa antarmuka Login Boardly berhasil dirender dengan aman
    expect(find.text('Boardly'), findsWidgets);
    expect(find.text('Sign In'), findsWidgets);
  });
}
