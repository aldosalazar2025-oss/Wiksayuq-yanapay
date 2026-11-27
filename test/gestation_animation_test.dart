import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/pregnancy_home_screen.dart';

void main() {
  testWidgets('La barra se llena progresivamente hasta 50 de 100 a las 20 semanas', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({'gestante_profile': jsonEncode({'lastPeriod': DateTime(now.year, now.month, now.day - 140).toIso8601String()})});
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: PregnancyHomeScreen(onSigns: () {}, onAdvice: () {}, onContact: () {}))));
    await tester.pump();
    await tester.pump();
    final progress = find.byKey(const Key('gestation-progress'));
    final start = tester.widget<LinearProgressIndicator>(progress).value!;
    await tester.pump(const Duration(milliseconds: 500));
    final middle = tester.widget<LinearProgressIndicator>(progress).value!;
    expect(middle, greaterThan(start));
    expect(middle, lessThan(.5));
    await tester.pumpAndSettle();
    expect(tester.widget<LinearProgressIndicator>(progress).value, .5);
  });
}
