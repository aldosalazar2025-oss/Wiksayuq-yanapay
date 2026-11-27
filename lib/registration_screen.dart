import 'doctor_contact.dart';
import 'app_colors.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, required this.onCompleted});
  final VoidCallback onCompleted;
  static const storageKey = 'gestante_profile';
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  static const purple = AppColors.primary;
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final dni = TextEditingController();
  final date = TextEditingController();
  final facility = TextEditingController(text: 'CS Chilca');
  final doctor = TextEditingController();
  DateTime? lastPeriod;
  bool saving = false;

  @override
  void dispose() {
    for (final controller in [name, dni, date, facility, doctor]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> pickDate() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final value = await showDatePicker(
      context: context,
      initialDate: lastPeriod ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      helpText: 'Fecha de última regla',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
      builder: (context, child) => Theme(
        data: Theme.of(context)
            .copyWith(colorScheme: ColorScheme.fromSeed(seedColor: purple)),
        child: child!,
      ),
    );
    if (value == null || !mounted) return;
    setState(() {
      lastPeriod = value;
      date.text =
          '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
    });
  }

  Future<void> submit() async {
    if (!form.currentState!.validate() || saving) return;
    setState(() => saving = true);
    try {
      final storage = await SharedPreferences.getInstance();
      final saved = await storage.setString(
          RegistrationScreen.storageKey,
          jsonEncode({
            'name': name.text.trim(),
            'dni': dni.text.trim(),
            'lastPeriod': lastPeriod!.toIso8601String(),
            'facility': facility.text.trim(),
            'doctorPhone': doctor.text.trim(),
          }));
      if (!saved) throw StateError('No se pudo guardar');
      if (mounted) widget.onCompleted();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('No se pudieron guardar tus datos. Intenta nuevamente.')));
        setState(() => saving = false);
      }
    }
  }

  Widget field(String label, TextEditingController controller,
          {bool numeric = false,
          bool calendar = false,
          bool doctorPhone = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Color(0xFF292033))),
          const SizedBox(height: 7),
          TextFormField(
            controller: controller,
            readOnly: calendar,
            onTap: calendar ? pickDate : null,
            keyboardType: numeric || doctorPhone
                ? TextInputType.number
                : TextInputType.text,
            textCapitalization: numeric || calendar
                ? TextCapitalization.none
                : TextCapitalization.words,
            inputFormatters: numeric || doctorPhone
                ? [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(doctorPhone ? 9 : 8)
                  ]
                : null,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
              suffixIcon: calendar
                  ? const Icon(Icons.calendar_month_outlined,
                      size: 20, color: purple)
                  : null,
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: purple, width: 2)),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty)
                return 'Completa este dato';
              if (doctorPhone && !validDoctorPhone(value))
                return 'Ingresa 9 dígitos, empieza con 9';
              if (numeric && value.length != 8) return 'Ingresa 8 dígitos';
              return null;
            },
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: purple,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: LayoutBuilder(
                  builder: (context, constraints) => Row(
                        children: [
                          Expanded(
                              flex: 43,
                              child: SizedBox(
                                  height: constraints.maxHeight,
                                  child: Column(children: [
                                    const SizedBox(height: 32),
                                    Image.asset('assets/images/escudo_uncp.png',
                                        width: 86,
                                        height: 86,
                                        fit: BoxFit.contain),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 22),
                                      child: Text(
                                          'BIENVENIDA A\nWIKSAYUQ\nYANAPAY',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              height: 1.25,
                                              fontWeight: FontWeight.w800)),
                                    ),
                                    Expanded(
                                        child: Image.asset(
                                            'assets/images/gestante_coral.png',
                                            fit: BoxFit.contain,
                                            alignment: Alignment.bottomCenter)),
                                  ]))),
                          Expanded(
                              flex: 57,
                              child: Container(
                                height: constraints.maxHeight,
                                color: Colors.white,
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 17, vertical: 35),
                                  child: Form(
                                      key: form,
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            const Text('REGISTRO DE\nGESTANTE',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    fontSize: 20,
                                                    height: 1.2,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF292033))),
                                            const SizedBox(height: 28),
                                            field('Nombres completos', name),
                                            field('DNI', dni, numeric: true),
                                            field('Fecha de última regla (FUR)',
                                                date,
                                                calendar: true),
                                            field('Establecimiento de:',
                                                facility),
                                            field('Mi Dr. (celular)', doctor,
                                                doctorPhone: true),
                                            const SizedBox(height: 8),
                                            FilledButton(
                                                onPressed:
                                                    saving ? null : submit,
                                                style: FilledButton.styleFrom(
                                                    backgroundColor: purple,
                                                    shape:
                                                        const StadiumBorder()),
                                                child: Text(saving
                                                    ? 'Guardando…'
                                                    : 'Siguiente')),
                                            const SizedBox(height: 16),
                                            const Text(
                                                'Tus datos se guardan solo en este dispositivo.',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Color(0xFF716879))),
                                          ])),
                                ),
                              )),
                        ],
                      )),
            ),
          ),
        ),
      );
}
