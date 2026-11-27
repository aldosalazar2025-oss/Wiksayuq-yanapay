import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/contact_screen.dart';

void main() {
  testWidgets('Valida y guarda el contacto registrado', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ContactScreen())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Registrar contacto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa el nombre'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Obstetra');
    await tester.enterText(find.byType(TextField).last, '900000001');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Obstetra'), findsOneWidget);
    expect(find.byTooltip('Editar contacto Obstetra'), findsOneWidget);
    final saved = (await SharedPreferences.getInstance()).getStringList('health_contacts')!;
    expect(saved.single, contains('900000001'));
    await tester.tap(find.byTooltip('Editar contacto Obstetra'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Obstetra Chilca');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Obstetra Chilca'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getStringList('health_contacts')!.length, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
