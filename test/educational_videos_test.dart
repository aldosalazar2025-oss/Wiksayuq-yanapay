import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/main.dart';
import 'package:wiksayuq_yanapay/educational_videos_screen.dart';

void main() {
  testWidgets('Pie al final del contenido abre biblioteca y filtra por nombre sin tildes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const YanapayApp(initialPage: 'bleeding'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Aprender más (Video)'), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.ancestor(of: find.byType(AlarmFooter), matching: find.byType(ListView)), findsOneWidget);
    await tester.ensureVisible(find.text('Aprender más (Video)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aprender más (Video)'));
    await tester.pumpAndSettle();
    expect(find.text('VIDEOS EDUCATIVOS'), findsOneWidget);
    expect(find.text('Sangrado vaginal'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nauseas');
    await tester.pumpAndSettle();
    expect(find.text('Náuseas y vómitos'), findsOneWidget);
    expect(find.text('Sangrado vaginal'), findsNothing);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('ALERTA 1'), findsOneWidget);
    await tester.ensureVisible(find.text('¡LLAMAR A ESTABLECIMIENTO!'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('¡LLAMAR A ESTABLECIMIENTO!'));
    await tester.pumpAndSettle();
    expect(find.text('CONTACTAR AL C.S.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
