import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/pregnancy_home_screen.dart';
import 'package:wiksayuq_yanapay/registration_screen.dart';

void main() {
  test('Semanas completas con cambios de mes y año y fechas futuras', () {
    expect(gestationWeeks(DateTime(2025, 12, 31), DateTime(2026, 1, 7)), 1);
    expect(gestationWeeks(DateTime(2026, 1, 1), DateTime(2026, 1, 7)), 0);
    expect(gestationWeeks(DateTime(2026, 1, 1), DateTime(2026, 1, 8)), 1);
    expect(gestationWeeks(DateTime(2026, 1, 8), DateTime(2026, 1, 1)), isNull);
  });
  testWidgets('Lee FUR guardada y conecta las tres opciones activas',
      (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      RegistrationScreen.storageKey: jsonEncode({
        'lastPeriod':
            DateTime(now.year, now.month, now.day - 154).toIso8601String(),
      })
    });
    var signs = 0, advice = 0, contact = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: PregnancyHomeScreen(
                onSigns: () => signs++,
                onAdvice: () => advice++,
                onContact: () => contact++))));
    await tester.pumpAndSettle();
    expect(find.text('Semana de gestación: 22'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-signs')));
    await tester.tap(find.byKey(const Key('home-controls')));
    await tester.ensureVisible(find.byKey(const Key('home-attention')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-attention')));
    await tester.tap(find.byKey(const Key('home-contact')));
    expect([signs, advice, contact], [1, 1, 1]);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Sin FUR no inventa semanas y permite texto grande',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: Scaffold(
                body: PregnancyHomeScreen(
                    onSigns: () {}, onAdvice: () {}, onContact: () {})))));
    await tester.pumpAndSettle();
    expect(find.text('Registra tu fecha de última regla'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('home-contact')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
