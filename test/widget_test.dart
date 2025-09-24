import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:naverglasses_mobile/main.dart';

void main() {
  testWidgets('App boots and shows Dashboard', (WidgetTester tester) async {
    // Build app
    await tester.pumpWidget(const NaverglassesApp());
    await tester.pumpAndSettle();

    // AppBar title di Dashboard
    expect(find.text('Naverglasses'), findsOneWidget);

    // Ada tombol ke Settings di AppBar (ikon gear)
    expect(find.byIcon(Icons.settings), findsOneWidget);

    // Ada tombol Trigger OCR
    expect(find.text('Trigger OCR'), findsOneWidget);
  });
}
