import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool validDoctorPhone(String value) =>
    RegExp(r'^9\d{8}$').hasMatch(value.trim());
Uri doctorWhatsAppUri(String phone, {String? message}) => Uri.https('wa.me',
    '/51${phone.trim()}', message == null ? null : {'text': message.trim()});
Future<String?> savedDoctorPhone() async {
  final prefs = await SharedPreferences.getInstance();
  try {
    final profile =
        jsonDecode(prefs.getString('gestante_profile') ?? '{}') as Map;
    final phone = profile['doctorPhone'] as String?;
    return phone != null && validDoctorPhone(phone) ? phone : null;
  } catch (_) {
    return null;
  }
}

Future<String?> editDoctorPhone(BuildContext context) async {
  final phone = await savedDoctorPhone();
  if (!context.mounted) return null;
  return showDialog<String>(
      context: context, builder: (_) => _DoctorDialog(initial: phone ?? ''));
}

class _DoctorDialog extends StatefulWidget {
  const _DoctorDialog({required this.initial});
  final String initial;
  @override
  State<_DoctorDialog> createState() => _DoctorDialogState();
}

class _DoctorDialogState extends State<_DoctorDialog> {
  late final controller = TextEditingController(text: widget.initial);
  String? error;
  bool saving = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('MI DR.'),
        content: TextField(
            controller: controller,
            enabled: !saving,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9)
            ],
            decoration: InputDecoration(
                labelText: 'Celular de mi Dr.',
                prefixText: '+51 ',
                helperText: '9 dígitos, empieza con 9',
                errorText: error)),
        actions: [
          TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!validDoctorPhone(controller.text)) {
                        setState(() =>
                            error = 'Ingresa un celular válido de 9 dígitos');
                        return;
                      }
                      setState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        final prefs = await SharedPreferences.getInstance();
                        final data = Map<String, dynamic>.from(jsonDecode(
                                prefs.getString('gestante_profile') ?? '{}')
                            as Map);
                        data['doctorPhone'] = controller.text;
                        if (!await prefs.setString(
                            'gestante_profile', jsonEncode(data)))
                          throw StateError('Guardar');
                        if (context.mounted)
                          Navigator.pop(context, controller.text);
                      } catch (_) {
                        if (mounted)
                          setState(() {
                            saving = false;
                            error = 'No se pudo guardar. Intenta nuevamente.';
                          });
                      }
                    },
              child: const Text('Guardar'))
        ],
      );
}
