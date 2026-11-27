import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/prenatal_store.dart';
import 'package:wiksayuq_yanapay/control_screens.dart';
import 'package:wiksayuq_yanapay/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Persistencia, fecha local, centro por defecto y control cumplido',
      () async {
    final store = PrenatalStore();
    final today = DateTime.now();
    await store.add(today, '', name: 'Control mensual');
    await store.add(today.add(const Duration(days: 1)), 'Otro centro');
    expect(store.due(today).length, 1);
    expect(store.due(today).single.facility, 'CS Chilca');
    final restored = PrenatalStore();
    await restored.load();
    expect(restored.controls.length, 2);
    expect(restored.due(today).single.name, 'Control mensual');
    await restored.complete(restored.due(today).single.id);
    expect(restored.due(today), isEmpty);
    final reopened = PrenatalStore();
    await reopened.load();
    expect(reopened.controls.where((item) => item.completed).length, 1);
    expect(reopened.due(today), isEmpty);
    expect(reopened.controls.first.name, 'Control mensual');
  });
  testWidgets('Alerta abre detalles y desaparece al cumplir el control',
      (tester) async {
    final store = PrenatalStore();
    await store.add(DateTime.now(), 'CS Chilca');
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: AlertsScreen(store: store))));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('No olvides acudir'));
    await tester.pumpAndSettle();
    expect(find.text('Centro de salud: CS Chilca'), findsOneWidget);
    await tester.tap(find.text('CONTROL CUMPLIDO'));
    await tester.pumpAndSettle();
    expect(
        find.text('No tienes controles pendientes para hoy.'), findsOneWidget);
    expect(store.controls.single.completed, isTrue);
  });
  testWidgets('Añadir control exige fecha y propone CS Chilca', (tester) async {
    final store = PrenatalStore();
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: AddControlDialog(store: store))));
    expect(tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        'CS Chilca');
    await tester.enterText(find.byType(TextField).first, 'Control mensual');
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(find.text('Selecciona la fecha del control'), findsOneWidget);
    expect(store.controls, isEmpty);
  });
  testWidgets('Contador se quita y perfil muestra check después de cumplir',
      (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'prenatal_controls': [
        jsonEncode(PrenatalControl(id: 'test', date: now, facility: 'CS Chilca')
            .toJson())
      ]
    });
    await tester.pumpWidget(const YanapayApp(initialPage: 'alerts'));
    await tester.pumpAndSettle();
    expect(find.byType(Badge), findsWidgets);
    expect(
        tester
            .widgetList<Badge>(find.byType(Badge))
            .any((badge) => badge.isLabelVisible),
        isTrue);
    await tester.tap(find.textContaining('No olvides acudir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONTROL CUMPLIDO'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widgetList<Badge>(find.byType(Badge))
            .every((badge) => !badge.isLabelVisible),
        isTrue);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cambiar foto de perfil'), findsOneWidget);
    expect(find.text('Control cumplido'), findsNothing);
    await tester.tap(find.text('Añadir control'));
    await tester.pumpAndSettle();
    expect(find.text('MIS CONTROLES'), findsOneWidget);
    expect(find.text('Control cumplido'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

  });
}
