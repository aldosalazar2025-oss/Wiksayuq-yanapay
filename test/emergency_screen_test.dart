import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/emergency_screen.dart';
import 'package:wiksayuq_yanapay/consultation_rules.dart';

void main() {
  testWidgets('Preselecciona signo, carga contactos y exige elegir antes de llamar', (tester) async {
    SharedPreferences.setMockInitialValues({'health_contacts': [jsonEncode({'name':'Obstetra','phone':'900000001'})]});
    await tester.pumpWidget(const MaterialApp(home: EmergencyScreen(test: ConsultationTest.fever, reason: 'Temperatura elevada')));
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Fiebre')).selected, isTrue);
    expect(find.textContaining('Temperatura elevada'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'CONFIRMAR Y LLAMAR')).onPressed, isNull);
    await tester.ensureVisible(find.text('Obstetra'));
    await tester.tap(find.text('Obstetra'));
    await tester.pump();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'CONFIRMAR Y LLAMAR')).onPressed, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
