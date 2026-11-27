import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/doctor_contact.dart';

void main() {
  test('Valida celular peruano y usa el número del perfil', () async {
    expect(validDoctorPhone('987654321'), isTrue);
    for (final phone in ['123456789', '98765432', '51987654321', '9876543210']) {
      expect(validDoctorPhone(phone), isFalse);
    }
    SharedPreferences.setMockInitialValues({'gestante_profile': jsonEncode({'doctorPhone':'987654321'})});
    expect(await savedDoctorPhone(), '987654321');
    expect(doctorWhatsAppUri((await savedDoctorPhone())!, message: 'Hola doctor').path, '/51987654321');
  });
  testWidgets('Edita doctor y conserva los demás datos', (tester) async {
    SharedPreferences.setMockInitialValues({'gestante_profile': jsonEncode({'name':'Ana', 'doctorPhone':'987654321'})});
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (context) => TextButton(onPressed: () => editDoctorPhone(context), child: const Text('Editar'))))));
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '912345678');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(await savedDoctorPhone(), '912345678');
    final data = jsonDecode((await SharedPreferences.getInstance()).getString('gestante_profile')!);
    expect(data['name'], 'Ana');
  });
}
