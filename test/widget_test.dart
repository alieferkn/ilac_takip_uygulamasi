import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_takip_uygulamasi/main.dart';

void main() {
  testWidgets('IlacTakipApp widget test', (WidgetTester tester) async {
    await tester.pumpWidget(IlacTakipApp());
    expect(find.text('İlaç Takip Uygulaması'), findsOneWidget);
    expect(find.text('Henüz ilaç eklenmedi'), findsOneWidget);
  });
}