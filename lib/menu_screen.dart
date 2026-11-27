import 'app_colors.dart';
import 'dart:ui';
import 'package:flutter/material.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, this.initialArticle});
  final int? initialArticle;
  static const labels = [
    'Sobre la aplicación',
    'Creditos/respaldo institucional',
    'Descargo de responsabilidades'
  ];
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const purple = AppColors.primary;
  static const doctor = 'Dr. Lorem Ipsum is simply dummy';
  @override
  void initState() {
    super.initState();
    if (widget.initialArticle != null)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) openArticle(widget.initialArticle!);
      });
  }

  @override
  Widget build(BuildContext context) => ListView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(28, 28, 24, 24),
        children: [
          for (var index = 0; index < MenuScreen.labels.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    Container(
                        width: 12,
                        decoration: BoxDecoration(
                            color: purple,
                            borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 7),
                    Expanded(
                        child: FilledButton(
                      key: ValueKey('menu-option-$index'),
                      onPressed: () => openArticle(index),
                      style: FilledButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          backgroundColor: purple,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3))),
                      child: Text(MenuScreen.labels[index],
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                    )),
                  ])),
            ),
          const SizedBox(height: 20),
          const Center(
              child: Text('Versión 1.2.1',
                  key: Key('app-version'),
                  style: TextStyle(color: Colors.grey, fontSize: 12))),
        ],
      );
  void openArticle(int index) => showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Cerrar ventana',
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 200),
        transitionBuilder: (context, animation, secondary, child) =>
            FadeTransition(opacity: animation, child: child),
        pageBuilder: (context, animation, secondary) => BackdropFilter(
          key: const Key('menu-background-blur'),
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: ColoredBox(
              color: const Color(0x55F1E8E8),
              child: Center(
                  child: Dialog(
                key: const Key('menu-information-dialog'),
                backgroundColor: const Color(0xFFFBFBFB),
                surfaceTintColor: Colors.transparent,
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                elevation: 4,
                shadowColor: Colors.black38,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28)),
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: 400,
                        maxHeight: MediaQuery.sizeOf(context).height * .80),
                    child: Stack(children: [
                      SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(32, 36, 32, 40),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14),
                                    child: Center(
                                        child: Text(
                                            switch (index) {
                                              0 => 'Sobre la aplicación',
                                              1 =>
                                                'Credito/ respaldo\nInstitucional',
                                              _ => 'TÉRMINOS Y\nCONDICIONES'
                                            },
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                color: purple,
                                                fontSize: 21,
                                                fontWeight: FontWeight.w600,
                                                height: 1.15)))),
                                const SizedBox(height: 36),
                                ...article(index),
                              ])),
                      Positioned(
                          top: 6,
                          right: 6,
                          child: IconButton(
                              tooltip: 'Cerrar ventana',
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close,
                                  color: purple, size: 26))),
                    ])),
              ))),
        ),
      );
  Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(text,
          style: const TextStyle(
              color: purple, fontSize: 15, fontWeight: FontWeight.w500)));
  Widget paragraph(String text, {double bottom = 16}) => Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Text(text,
          style:
              const TextStyle(color: Colors.black, fontSize: 12, height: 1.4)));
  List<Widget> article(int index) => switch (index) {
        0 => [
            heading('Objetivo:'),
            paragraph(
                'Ayuda a reconocer signos de alarma durante el embarazo y actuar oportunamente.',
                bottom: 24),
            heading('Público:'),
            paragraph('Mujeres gestantes.', bottom: 24),
            heading('Recomendaciones generales:'),
            paragraph('Asistir a controles prenatales.', bottom: 8),
            paragraph('No automedicarse.', bottom: 8),
            paragraph('Alimentación saludable.', bottom: 0),
          ],
        1 => [
            heading('Aplicación desarrollado por:'),
            paragraph('GRUPO SLZ', bottom: 12),
            paragraph(doctor, bottom: 24),
            heading('Agradecimiento:'),
            paragraph(doctor, bottom: 12),
            paragraph(doctor, bottom: 0),
          ],
        _ => [
            heading('1. Finalidad y alcance'),
            paragraph(
                'Wiksayuq Yanapay, desarrollada por GRUPO SLZ, ofrece información sobre signos de alarma durante el embarazo y herramientas para organizar controles y contactos. Lee estos términos antes de utilizarla.'),
            heading('2. Orientación de salud'),
            paragraph(
                'La información y los resultados de Consulta son orientativos: no constituyen un diagnóstico ni sustituyen la evaluación de un profesional. La ausencia de una alerta no garantiza que no exista un problema. Ante síntomas de alarma, busca atención médica sin esperar una respuesta por la app o por WhatsApp.'),
            heading('3. Datos que ingresas'),
            paragraph(
                'Comprueba que el nombre, DNI, fecha de última regla, celular del doctor, contactos, controles y coordenadas sean correctos y estén actualizados. La semana de gestación es una estimación basada en la fecha registrada; confirma su interpretación con tu profesional de salud.'),
            heading('4. Almacenamiento y privacidad'),
            paragraph(
                'Los datos del perfil, la foto elegida, los controles y los contactos se guardan localmente en el dispositivo. Esta versión no dispone de una cuenta ni de un servidor propio para sincronizarlos. Protege el acceso a tu teléfono. Las copias de seguridad del sistema pueden conservar datos según su configuración; borrar los datos de la app puede eliminar los registros locales.'),
            heading('5. Servicios externos'),
            paragraph(
                'Los mapas usan OpenStreetMap y requieren conexión. Al abrir Google Maps se comparte el destino elegido con ese servicio; la ubicación de origen depende de los permisos que le concedas. Al abrir WhatsApp se proporciona el número del doctor y, cuando lo escribes, el mensaje preparado. Tú decides si lo envías. Las llamadas se abren en el marcador para que las confirmes. Estos servicios aplican sus propias condiciones y políticas de privacidad.'),
            heading('6. Controles y recordatorios'),
            paragraph(
                'Los controles registrados no reservan citas en un establecimiento. Las alertas se muestran dentro de la app para los controles del día pendientes y no garantizan avisos con la aplicación cerrada. Confirma tus citas con el centro de salud y marca CONTROL CUMPLIDO únicamente después de asistir.'),
            heading('7. Uso responsable y disponibilidad'),
            paragraph(
                'Usa la aplicación para su finalidad informativa y registra únicamente datos propios o que tengas autorización para utilizar. Los enlaces, mapas y comunicaciones dependen de la conexión y de las aplicaciones instaladas. No se garantiza la disponibilidad o respuesta de los contactos registrados.'),
            heading('8. Actualizaciones'),
            paragraph(
                'Las funciones y estos términos pueden actualizarse en versiones posteriores. Revisa esta sección al actualizar la aplicación. Este texto describe el uso de la versión 1.2.1 y no limita los derechos que te correspondan conforme a la normativa aplicable.'),
          ],
      };
}
