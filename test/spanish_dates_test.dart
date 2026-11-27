import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/main.dart';

void main() {
  testWidgets('Calendario del registro usa español de Perú', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const YanapayApp(initialPage: 'registration'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fecha de última regla (FUR)'));
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(DatePickerDialog));
    expect(Localizations.localeOf(context), const Locale('es', 'PE'));
    expect(MaterialLocalizations.of(context).cancelButtonLabel.toLowerCase(), 'cancelar');
    expect(MaterialLocalizations.of(context).formatMonthYear(DateTime(2026, 11, 1)).toLowerCase(), contains('noviembre'));
    expect(find.text('Aceptar'), findsOneWidget);
  });
}
