import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrenatalControl {
  const PrenatalControl(
      {required this.id,
      required this.date,
      required this.facility,
      this.name = 'Control prenatal',
      this.completed = false});
  final String id;
  final String name;
  final DateTime date;
  final String facility;
  final bool completed;
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date': date.toIso8601String(),
        'facility': facility,
        'completed': completed
      };
  factory PrenatalControl.fromJson(Map<String, dynamic> json) =>
      PrenatalControl(
          id: json['id'] as String,
          name: json['name'] as String? ?? 'Control prenatal',
          date: DateTime.parse(json['date'] as String),
          facility: json['facility'] as String,
          completed: json['completed'] == true);
  bool dueOn(DateTime now) =>
      !completed &&
      date.year == now.year &&
      date.month == now.month &&
      date.day == now.day;
}

String controlDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
String controlLongDate(DateTime date) {
  const months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre'
  ];
  return '${date.day} de ${months[date.month - 1]}';
}

class PrenatalStore extends ChangeNotifier {
  static final instance = PrenatalStore();
  List<PrenatalControl> _controls = [];
  List<PrenatalControl> get controls => List.unmodifiable(_controls);
  Uint8List? photo;
  Future<void>? _loading;
  Future<void> load() => _loading ??= _load();
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('prenatal_controls') ?? [];
    _controls = [];
    for (final value in raw) {
      try {
        _controls.add(PrenatalControl.fromJson(
            jsonDecode(value) as Map<String, dynamic>));
      } catch (_) {/* Ignore invalid entries. */}
    }
    _controls.sort((a, b) => a.date.compareTo(b.date));
    try {
      final encoded = prefs.getString('profile_photo');
      photo = encoded == null ? null : base64Decode(encoded);
    } catch (_) {
      photo = null;
    }
    notifyListeners();
  }

  List<PrenatalControl> due(DateTime now) =>
      _controls.where((control) => control.dueOn(now)).toList();
  void refreshDay() => notifyListeners();
  Future<void> savePhoto(Uint8List bytes) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString('profile_photo', base64Encode(bytes)))
      throw StateError('No se pudo guardar');
    photo = bytes;
    notifyListeners();
  }

  Future<void> add(DateTime date, String facility,
      {String name = 'Control prenatal'}) async {
    await load();
    final item = PrenatalControl(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        date: DateTime(date.year, date.month, date.day),
        name: name.trim().isEmpty ? 'Control prenatal' : name.trim(),
        facility: facility.trim().isEmpty ? 'CS Chilca' : facility.trim());
    await _save([..._controls, item]..sort((a, b) => a.date.compareTo(b.date)));
  }

  Future<void> complete(String id) async {
    await load();
    await _save(_controls
        .map((item) => item.id == id
            ? PrenatalControl(
                id: item.id,
                name: item.name,
                date: item.date,
                facility: item.facility,
                completed: true)
            : item)
        .toList());
  }

  Future<void> _save(List<PrenatalControl> next) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setStringList('prenatal_controls',
        next.map((item) => jsonEncode(item.toJson())).toList()))
      throw StateError('No se pudo guardar');
    _controls = next;
    notifyListeners();
  }
}
