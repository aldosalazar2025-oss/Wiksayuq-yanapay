import 'doctor_contact.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'prenatal_store.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';
import 'registration_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onControls});
  final VoidCallback onControls;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final store = PrenatalStore.instance;
  bool picking = false;
  late Future<Map<String, dynamic>> profile = load();
  @override
  void initState() {
    super.initState();
    store.load();
    recoverPhoto();
  }

  Future<void> recoverPhoto() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final response = await ImagePicker().retrieveLostData();
      if (response.files?.isNotEmpty == true) {
        await store.load();
        await store.savePhoto(await response.files!.first.readAsBytes());
      }
    } catch (_) {
      /* La imagen anterior se conserva si la selección se interrumpe. */
    }
  }

  Future<void> pickPhoto() async {
    if (picking) return;
    setState(() => picking = true);
    try {
      final image = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 85);
      if (image != null) await store.savePhoto(await image.readAsBytes());
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No se pudo cargar la foto. Intenta nuevamente.')));
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<Map<String, dynamic>> load() async {
    final storage = await SharedPreferences.getInstance();
    final raw = storage.getString(RegistrationScreen.storageKey);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
        future: profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data ?? {};
          final date = DateTime.tryParse(data['lastPeriod'] as String? ?? '');
          final formatted = date == null
              ? 'Sin registrar'
              : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
          return AnimatedBuilder(
              animation: store,
              builder: (context, _) => ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 24),
                    children: [
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                                width: 84,
                                height: 84,
                                child: Stack(children: [
                                  ClipOval(
                                      child: Container(
                                          width: 78,
                                          height: 78,
                                          color: AppColors.primaryLight,
                                          child: store.photo == null
                                              ? Image.asset(
                                                  'assets/images/bienvenida_retrato_morado.png',
                                                  fit: BoxFit.cover,
                                                  alignment:
                                                      Alignment.topCenter,
                                                  excludeFromSemantics: true)
                                              : Image.memory(store.photo!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, error,
                                                          stack) =>
                                                      const Icon(Icons.person,
                                                          color: AppColors
                                                              .primary)))),
                                  Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: SizedBox(
                                          width: 44,
                                          height: 44,
                                          child: IconButton(
                                              tooltip: 'Cambiar foto de perfil',
                                              onPressed:
                                                  picking ? null : pickPhoto,
                                              padding: EdgeInsets.zero,
                                              icon: Container(
                                                  width: 25,
                                                  height: 25,
                                                  decoration: BoxDecoration(
                                                      color: AppColors.primary,
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                          color: Colors.white,
                                                          width: 2)),
                                                  child: const Icon(Icons.edit,
                                                      size: 14,
                                                      color: Colors.white))))),
                                ])),
                            const SizedBox(width: 16),
                            Expanded(
                                child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    'Nombre: ${data['name'] ?? 'Sin registrar'}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Text('DNI: ${data['dni'] ?? 'Sin registrar'}'),
                                const SizedBox(height: 6),
                                Text('FUR: $formatted'),
                                InkWell(
                                    onTap: () async {
                                      final phone =
                                          await editDoctorPhone(context);
                                      if (phone != null && mounted)
                                        setState(() => profile = load());
                                    },
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        child: Row(children: [
                                          Expanded(
                                              child: Text(
                                                  'MI DR.: ${data['doctorPhone'] ?? 'Agregar celular'}')),
                                          const Icon(Icons.edit_outlined,
                                              size: 16,
                                              color: AppColors.primary)
                                        ]))),
                              ],
                            )),
                          ]),
                      const SizedBox(height: 32),
                      const Text('MIS CONTROLES PRENATALES',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 18),
                      if (store.controls.isEmpty)
                        const Padding(
                            padding: EdgeInsets.all(18),
                            child: Text('Aún no tienes controles registrados.',
                                textAlign: TextAlign.center))
                      else
                        for (final control in store.controls)
                          Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Row(children: [
                                  Icon(
                                      control.completed
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: control.completed
                                          ? const Color(0xFF278144)
                                          : AppColors.primary,
                                      size: 21),
                                  const SizedBox(width: 10),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(
                                            '${controlDate(control.date)} · ${control.facility}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600)),
                                      ])),
                                ]),
                              )),
                      const SizedBox(height: 20),
                      Center(
                          child: FilledButton(
                        onPressed: widget.onControls,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(180, 44),
                            disabledBackgroundColor: AppColors.primary,
                            disabledForegroundColor: Colors.white,
                            shape: const StadiumBorder()),
                        child: const Text('Añadir control'),
                      )),
                    ],
                  ));
        },
      );
}
