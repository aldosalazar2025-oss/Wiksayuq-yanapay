import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/main.dart';

void main() {
  testWidgets('Tarjeta de sangrado abre alerta numerada con subtítulo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const YanapayApp(initialPage: 'signs'));
    await tester.pumpAndSettle();
    expect(find.text('SIGNOS DE ALARMA'), findsOneWidget);
    expect(find.byWidgetPredicate((widget) => widget is Image && widget.image is AssetImage && (widget.image as AssetImage).assetName == 'assets/images/alerta_sangrado.png'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('alarm-option-0')));
    await tester.pumpAndSettle();
    expect(find.text('ALERTA 1'), findsOneWidget);
    expect(find.text('Sangrado vaginal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
