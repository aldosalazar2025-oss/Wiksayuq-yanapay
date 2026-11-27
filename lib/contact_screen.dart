import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_colors.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});
  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  List<Map<String, String>> contacts = [];
  LatLng location = const LatLng(-12.090388283022795, -75.20291607116414);
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final items = <Map<String, String>>[];
    for (final raw in prefs.getStringList('health_contacts') ?? <String>[]) {
      try {
        items.add(Map<String, String>.from(jsonDecode(raw) as Map));
      } catch (_) {/* Keep other valid contacts. */}
    }
    final lat = prefs.getDouble('health_latitude');
    final lon = prefs.getDouble('health_longitude');
    if (!mounted) return;
    setState(() {
      contacts = items;
      if (lat != null && lon != null && validCoordinate(lat, lon))
        location = LatLng(lat, lon);
      loading = false;
    });
  }

  static bool validCoordinate(double lat, double lon) =>
      lat.isFinite &&
      lon.isFinite &&
      lat >= -90 &&
      lat <= 90 &&
      lon >= -180 &&
      lon <= 180;
  Future<void> open(Uri uri) async {
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication))
        throw StateError('No se pudo abrir');
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'No se pudo abrir. Verifica que tengas una aplicación compatible.')));
    }
  }

  Future<void> editContact([int? index]) async {
    final name = TextEditingController(
        text: index == null ? '' : contacts[index]['name']);
    final phone = TextEditingController(
        text: index == null ? '' : contacts[index]['phone']);
    await showDialog<void>(
        context: context,
        builder: (context) => _EditorDialog(
              title: index == null ? 'Registrar contacto' : 'Editar contacto',
              fields: [
                TextField(
                    controller: name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nombre')),
                TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]'))
                    ],
                    decoration: const InputDecoration(labelText: 'Teléfono'))
              ],
              save: () async {
                final number = phone.text.replaceAll(RegExp(r'[ ()-]'), '');
                if (name.text.trim().isEmpty) return 'Ingresa el nombre';
                if (!RegExp(r'^\+?[0-9]{6,15}$').hasMatch(number))
                  return 'Ingresa un teléfono válido';
                final updated = [...contacts];
                final value = {'name': name.text.trim(), 'phone': number};
                if (index == null) {
                  updated.add(value);
                } else {
                  updated[index] = value;
                }
                final prefs = await SharedPreferences.getInstance();
                if (!await prefs.setStringList(
                    'health_contacts', updated.map(jsonEncode).toList()))
                  throw StateError('Guardar');
                if (mounted) setState(() => contacts = updated);
                return null;
              },
            ));
    // El diálogo termina su animación antes de liberar sus controladores.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    name.dispose();
    phone.dispose();
  }

  Future<void> editLocation() async {
    final latitude = TextEditingController(text: location.latitude.toString());
    final longitude =
        TextEditingController(text: location.longitude.toString());
    await showDialog<void>(
        context: context,
        builder: (context) => _EditorDialog(
              title: 'Editar ubicación de la posta',
              fields: [
                TextField(
                    controller: latitude,
                    keyboardType: const TextInputType.numberWithOptions(
                        signed: true, decimal: true),
                    decoration: const InputDecoration(labelText: 'Latitud')),
                TextField(
                    controller: longitude,
                    keyboardType: const TextInputType.numberWithOptions(
                        signed: true, decimal: true),
                    decoration: const InputDecoration(labelText: 'Longitud'))
              ],
              save: () async {
                final lat =
                    double.tryParse(latitude.text.trim().replaceAll(',', '.'));
                final lon =
                    double.tryParse(longitude.text.trim().replaceAll(',', '.'));
                if (lat == null || lon == null || !validCoordinate(lat, lon))
                  return 'Ingresa una latitud entre -90 y 90 y longitud entre -180 y 180';
                final prefs = await SharedPreferences.getInstance();
                if (!await prefs.setDouble('health_latitude', lat) ||
                    !await prefs.setDouble('health_longitude', lon))
                  throw StateError('Guardar');
                if (mounted) setState(() => location = LatLng(lat, lon));
                return null;
              },
            ));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    latitude.dispose();
    longitude.dispose();
  }

  Widget section(String title, IconData icon, Widget body) => Padding(
        padding: const EdgeInsets.only(bottom: 26),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10)),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 9),
                Flexible(
                    child: Text(title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)))
              ])),
          const SizedBox(height: 16),
          body,
        ]),
      );
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.all(20), children: [
      section(
          'Teléfono',
          Icons.call,
          Column(children: [
            for (var i = 0; i < contacts.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.person, color: AppColors.primary)),
                title: Text(contacts[i]['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(contacts[i]['phone'] ?? ''),
                onTap: () =>
                    open(Uri(scheme: 'tel', path: contacts[i]['phone'])),
                trailing: IconButton(
                    tooltip: 'Editar contacto ${contacts[i]['name']}',
                    icon: const Icon(Icons.edit_outlined,
                        size: 20, color: AppColors.primary),
                    onPressed: () => editContact(i)),
              ),
            FilledButton.icon(
                onPressed: () => editContact(),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Registrar contacto')),
          ])),
      section(
          'Ubicación',
          Icons.location_on,
          Column(children: [
            const Text('Mariano Ignacio Prado S/N Chilca,\nChilca, Perú',
                textAlign: TextAlign.center),
            const SizedBox(height: 14),
            ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                    height: 210,
                    child: Stack(children: [
                      FlutterMap(
                          key: ValueKey(
                              '${location.latitude},${location.longitude}'),
                          options: MapOptions(
                              initialCenter: location,
                              initialZoom: 16,
                              interactionOptions: const InteractionOptions(
                                  flags: InteractiveFlag.none),
                              onTap: (_, point) => open(Uri.https(
                                      'www.google.com', '/maps/dir/', {
                                    'api': '1',
                                    'dir_action': 'navigate',
                                    'destination':
                                        '${location.latitude},${location.longitude}'
                                  }))),
                          children: [
                            TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.wiksayuq.yanapay'),
                            MarkerLayer(markers: [
                              Marker(
                                  point: location,
                                  width: 44,
                                  height: 44,
                                  child: const Icon(Icons.location_pin,
                                      color: Colors.red, size: 44))
                            ]),
                          ]),
                      Positioned(
                          top: 6,
                          right: 6,
                          child: Material(
                              color: Colors.white,
                              shape: const CircleBorder(),
                              child: IconButton(
                                  tooltip: 'Editar coordenadas',
                                  onPressed: editLocation,
                                  icon: const Icon(Icons.edit,
                                      size: 18, color: AppColors.primary)))),
                      Positioned(
                          bottom: 0,
                          right: 0,
                          child: Material(
                              color: Colors.white,
                              child: InkWell(
                                  onTap: () => open(Uri.parse(
                                      'https://www.openstreetmap.org/copyright')),
                                  child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Text('© OpenStreetMap',
                                          style: TextStyle(fontSize: 10)))))),
                    ]))),
            const SizedBox(height: 8),
            TextButton.icon(
                onPressed: () =>
                    open(Uri.https('www.google.com', '/maps/dir/', {
                      'api': '1',
                      'dir_action': 'navigate',
                      'destination':
                          '${location.latitude},${location.longitude}'
                    })),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Cómo llegar desde mi ubicación')),
          ])),
      section(
          'Horario de atención',
          Icons.more_time,
          const Text('Lunes a viernes: 08:00 am - 05:30 pm',
              textAlign: TextAlign.center)),
      const Text('“TE RECOMENDAMOS EL CENTRO DE SALUD DE CHILCA”',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.bold)),
    ]);
  }
}

class _EditorDialog extends StatefulWidget {
  const _EditorDialog(
      {required this.title, required this.fields, required this.save});
  final String title;
  final List<Widget> fields;
  final Future<String?> Function() save;
  @override
  State<_EditorDialog> createState() => _EditorDialogState();
}

class _EditorDialogState extends State<_EditorDialog> {
  bool saving = false;
  String? error;
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title,
            style: const TextStyle(color: AppColors.primary)),
        content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final field in widget.fields)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: field),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.red)),
        ])),
        actions: [
          TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        final message = await widget.save();
                        if (!context.mounted) return;
                        if (message == null) {
                          Navigator.pop(context);
                        } else {
                          setState(() {
                            saving = false;
                            error = message;
                          });
                        }
                      } catch (_) {
                        if (mounted)
                          setState(() {
                            saving = false;
                            error = 'No se pudo guardar. Intenta nuevamente.';
                          });
                      }
                    },
              child: Text(saving ? 'Guardando…' : 'Guardar'))
        ],
      );
}
