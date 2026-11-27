import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'consultation_rules.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key, required this.test, required this.reason});
  final ConsultationTest test;
  final String reason;
  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  static const red = Color(0xFFCD2027);
  late ConsultationTest selected = widget.test;
  List<Map<String, String>> contacts = [];
  int? contact;
  bool loading = true;
  bool calling = false;
  LatLng location = const LatLng(-12.090388283022795, -75.20291607116414);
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
        final item = Map<String, String>.from(jsonDecode(raw) as Map);
        if (item['phone']?.isNotEmpty == true) items.add(item);
      } catch (_) {/* Skip invalid contacts. */}
    }
    final lat = prefs.getDouble('health_latitude');
    final lon = prefs.getDouble('health_longitude');
    if (!mounted) return;
    setState(() {
      contacts = items;
      if (lat != null &&
          lon != null &&
          lat.isFinite &&
          lon.isFinite &&
          lat.abs() <= 90 &&
          lon.abs() <= 180) location = LatLng(lat, lon);
      loading = false;
    });
  }

  Future<void> open(Uri uri) async {
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication))
        throw StateError('No disponible');
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'No se pudo abrir. Verifica que tengas una aplicación compatible.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: red,
        appBar: AppBar(
            backgroundColor: red,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : ListView(padding: const EdgeInsets.all(20), children: [
                  const Text('¡EMERGENCIA\nDETECTADA!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          height: 1.1,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  Text(
                      'Estás aquí por esta alerta: ${widget.test.label}.\n${widget.reason}',
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                  const SizedBox(height: 16),
                  const Text('SELECCIONA EL SIGNO',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final test in ConsultationTest.values)
                          ChoiceChip(
                              label: Text(switch (test) {
                                ConsultationTest.bleeding => 'Sangrado',
                                ConsultationTest.fever => 'Fiebre',
                                ConsultationTest.swelling => 'Hinchazón',
                                ConsultationTest.movement => 'No se mueve',
                                ConsultationTest.headache => 'Dolor de cabeza',
                              }),
                              selected: selected == test,
                              selectedColor: const Color(0xFFFFDAD9),
                              onSelected: (_) =>
                                  setState(() => selected = test)),
                      ]),
                  const SizedBox(height: 18),
                  FilledButton(
                      onPressed: contact == null || calling
                          ? null
                          : () async {
                              setState(() => calling = true);
                              await open(Uri(
                                  scheme: 'tel',
                                  path: contacts[contact!]['phone']));
                              if (mounted) setState(() => calling = false);
                            },
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: red,
                          disabledBackgroundColor: const Color(0xFFEA9296),
                          disabledForegroundColor: const Color(0xFF762126),
                          shape: const StadiumBorder()),
                      child: Text(
                          calling ? 'ABRIENDO LLAMADA…' : 'CONFIRMAR Y LLAMAR',
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                  const SizedBox(height: 18),
                  Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22)),
                      child: Column(children: [
                        if (contacts.isEmpty)
                          const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                  'Aún no tienes contactos guardados. Agrégalos en CONTACTAR AL C.S. para poder llamar.',
                                  textAlign: TextAlign.center)),
                        for (var i = 0; i < contacts.length; i++)
                          Material(
                              color: Colors.transparent,
                              child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const CircleAvatar(
                                      child: Icon(Icons.person)),
                                  title: Text(contacts[i]['name'] ?? '',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(contacts[i]['phone'] ?? ''),
                                  trailing: Icon(
                                      contact == i
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      color: red),
                                  onTap: () => setState(() => contact = i))),
                        const SizedBox(height: 12),
                        ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                                height: 200,
                                child: FlutterMap(
                                    options: MapOptions(
                                        initialCenter: location,
                                        initialZoom: 16,
                                        interactionOptions:
                                            const InteractionOptions(
                                                flags: InteractiveFlag.none),
                                        onTap: (_, point) => open(Uri.https(
                                                'www.google.com',
                                                '/maps/dir/', {
                                              'api': '1',
                                              'destination':
                                                  '${location.latitude},${location.longitude}',
                                              'dir_action': 'navigate'
                                            }))),
                                    children: [
                                      TileLayer(
                                          urlTemplate:
                                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                          userAgentPackageName:
                                              'com.wiksayuq.yanapay'),
                                      MarkerLayer(markers: [
                                        Marker(
                                            point: location,
                                            child: const Icon(
                                                Icons.location_pin,
                                                color: red,
                                                size: 40))
                                      ]),
                                    ]))),
                        TextButton(
                            onPressed: () => open(Uri.parse(
                                'https://www.openstreetmap.org/copyright')),
                            child: const Text('© OpenStreetMap',
                                style: TextStyle(fontSize: 10))),
                        const Text('Toca el mapa para ver cómo llegar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12)),
                      ])),
                ]),
        ))),
      );
}
