import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiksayuq_yanapay/consultation_screen.dart';
import 'package:wiksayuq_yanapay/whatsapp_message_dialog.dart';

void main() {
  test('Mensaje conserva caracteres y número de destino', () {
    final uri = consultationWhatsAppUri(' Hola, ¿cómo estás? & ayuda ', phone: '987654321');
    expect(uri.path, '/51987654321');
    expect(uri.queryParameters['text'], 'Hola, ¿cómo estás? & ayuda');
  });
  testWidgets('Solo muestra paso activo y reinicia desde selección', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ConsultationScreen(onContact: () {}))));
    expect(find.text('SELECCIONA TIPO DE PRUEBA'), findsOneWidget);
    expect(find.text('INGRESA LOS DATOS'), findsNothing);
    await tester.tap(find.text('Escríbenos por WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.text('ESCRIBE TU MENSAJE'), findsOneWidget);
    await tester.tap(find.text('Abrir WhatsApp'));
    await tester.pump();
    expect(find.text('Escribe un mensaje'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('test-fever')));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('SELECCIONA TIPO DE PRUEBA'), findsNothing);
    expect(find.text('INGRESA LOS DATOS'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '38.5');
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('INGRESA LOS DATOS'), findsNothing);
    expect(find.text('RESULTADOS'), findsOneWidget);
    await tester.ensureVisible(find.text('Iniciar otra prueba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iniciar otra prueba'));
    await tester.pumpAndSettle();
    expect(find.text('SELECCIONA TIPO DE PRUEBA'), findsOneWidget);
    expect(find.text('RESULTADOS'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });
}
