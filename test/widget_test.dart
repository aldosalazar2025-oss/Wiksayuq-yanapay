import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiksayuq_yanapay/alarm_catalog.dart';
import 'package:wiksayuq_yanapay/main.dart';
import 'package:wiksayuq_yanapay/section_media_carousel.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
      'Primera apertura pide registro; perfil completo omite bienvenida',
      (tester) async {
    await tester.pumpWidget(const YanapayApp());
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pumpAndSettle();
    expect(find.text('REGISTRO DE\nGESTANTE'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    SharedPreferences.setMockInitialValues({
      'completed_welcome': true,
      'gestante_profile': jsonEncode({
        'name': 'Ana',
        'lastPeriod': '2026-07-01',
        'doctorPhone': '900000001'
      })
    });
    await tester.pumpWidget(YanapayApp(key: UniqueKey()));
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pumpAndSettle();
    expect(find.text('MI EMBARAZO'), findsOneWidget);
  });
  testWidgets('Bienvenida conserva tres pasos con las nuevas imágenes',
      (tester) async {
    await tester.pumpWidget(const YanapayApp(initialPage: 'onboarding'));
    await tester.pumpAndSettle();
    expect(find.text('Reconoce a tiempo'), findsOneWidget);
    await tester.tap(find.text('SIGUIENTE'));
    await tester.pumpAndSettle();
    expect(find.text('Decide con seguridad'), findsOneWidget);
    await tester.tap(find.text('SIGUIENTE'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Conéctate al instante'), findsOneWidget);
    await tester.tap(find.text('COMENZAR'));
    await tester.pumpAndSettle();
    expect(find.text('MI EMBARAZO'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getBool('completed_welcome'),
        isTrue);
  });
  for (var i = 0; i < AlarmCatalog.routes.length; i++) {
    testWidgets(
        'Alerta ${i + 1} conserva subtítulo, imágenes y pie desplazable',
        (tester) async {
      await tester.pumpWidget(YanapayApp(initialPage: AlarmCatalog.routes[i]));
      await tester.pumpAndSettle();
      expect(find.text('ALERTA ${i + 1}'), findsOneWidget);
      expect(find.text(AlarmCatalog.titles[i]), findsOneWidget);
      for (final carousel in tester.widgetList<SectionMediaCarousel>(
          find.byType(SectionMediaCarousel))) {
        expect(carousel.videos, isEmpty);
        expect(carousel.photos, isNotEmpty);
      }
      await tester.scrollUntilVisible(find.text('Aprender más (Video)'), 180,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(find.text('¡LLAMAR A ESTABLECIMIENTO!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Menú conserva textos y presenta términos y versión actual',
      (tester) async {
    await tester.pumpWidget(const YanapayApp(initialPage: 'menu'));
    await tester.pumpAndSettle();
    expect(find.text('Versión 1.2.1'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(ValueKey('menu-option-$i')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu-background-blur')), findsOneWidget);
      if (i == 1) {
        expect(find.text('GRUPO SLZ'), findsOneWidget);
        expect(find.text('Dr. Lorem Ipsum is simply dummy'), findsNWidgets(3));
      }
      if (i == 2) expect(find.text('1. Finalidad y alcance'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar ventana'));
      await tester.pumpAndSettle();
    }
  });
  testWidgets('Buscar atención conserva documentos informativos',
      (tester) async {
    await tester.pumpWidget(const YanapayApp(initialPage: 'search'));
    await tester.pumpAndSettle();
    for (final text in [
      '¿Qué hacer?',
      'Antes de salir',
      'Llevar DNI',
      'Carnet prenatal',
      'Resultados médicos (opcional)'
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.byType(Checkbox), findsNothing);
  });
}
