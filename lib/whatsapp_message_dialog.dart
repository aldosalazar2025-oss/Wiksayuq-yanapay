import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'doctor_contact.dart';

Uri consultationWhatsAppUri(String message, {required String phone}) =>
    doctorWhatsAppUri(phone, message: message);

class WhatsAppMessageDialog extends StatefulWidget {
  const WhatsAppMessageDialog({super.key});
  @override
  State<WhatsAppMessageDialog> createState() => _WhatsAppMessageDialogState();
}

class _WhatsAppMessageDialogState extends State<WhatsAppMessageDialog> {
  final message = TextEditingController();
  String? error;
  bool opening = false;
  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('ESCRIBE TU MENSAJE'),
        content: TextField(
            controller: message,
            minLines: 3,
            maxLines: 6,
            enabled: !opening,
            textCapitalization: TextCapitalization.sentences,
            decoration:
                InputDecoration(hintText: 'Escribe aquí…', errorText: error)),
        actions: [
          TextButton(
              onPressed: opening ? null : () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: opening
                  ? null
                  : () async {
                      if (message.text.trim().isEmpty) {
                        setState(() => error = 'Escribe un mensaje');
                        return;
                      }
                      setState(() {
                        opening = true;
                        error = null;
                      });
                      try {
                        var phone = await savedDoctorPhone();
                        if (!context.mounted) return;
                        phone ??= await editDoctorPhone(context);
                        if (phone == null) {
                          if (mounted) setState(() => opening = false);
                          return;
                        }
                        final success = await launchUrl(
                            consultationWhatsAppUri(message.text, phone: phone),
                            mode: LaunchMode.externalApplication);
                        if (!success) throw StateError('No disponible');
                        if (context.mounted) Navigator.pop(context);
                      } catch (_) {
                        if (mounted)
                          setState(() {
                            opening = false;
                            error =
                                'No se pudo abrir WhatsApp. Intenta nuevamente.';
                          });
                      }
                    },
              child: const Text('Abrir WhatsApp'))
        ],
      );
}
