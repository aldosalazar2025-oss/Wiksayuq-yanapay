import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/registration_screen.dart';

void main() {
  testWidgets('Registro muestra campos y exige datos antes de continuar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var completed = false;
    await tester.pumpWidget(MaterialApp(home: RegistrationScreen(onCompleted: () => completed = true)));
    expect(find.text('Nombres completos'), findsOneWidget);
    expect(find.text('Ya tengo cuenta'), findsNothing);
    await tester.tap(find.text('Siguiente'));
    await tester.pump();
    expect(find.text('Completa este dato'), findsNWidgets(4));
    expect(completed, isFalse);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Registro funciona en pantalla pequeña con texto ampliado', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: MediaQuery(data: const MediaQueryData(textScaler: TextScaler.linear(1.5)), child: RegistrationScreen(onCompleted: () {}))));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Siguiente'));
    expect(tester.takeException(), isNull);
  });
}
