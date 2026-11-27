import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';
import 'registration_screen.dart';

/// Semanas completas desde la FUR, usando días de calendario locales.
int? gestationWeeks(DateTime lastPeriod, DateTime today) {
  final start = DateTime.utc(lastPeriod.year, lastPeriod.month, lastPeriod.day);
  final end = DateTime.utc(today.year, today.month, today.day);
  final days = end.difference(start).inDays;
  return days < 0 ? null : days ~/ 7;
}

class PregnancyHomeScreen extends StatefulWidget {
  const PregnancyHomeScreen(
      {super.key,
      required this.onSigns,
      required this.onAdvice,
      this.onControls,
      required this.onContact});
  final VoidCallback onSigns, onAdvice, onContact;
  final VoidCallback? onControls;
  @override
  State<PregnancyHomeScreen> createState() => _PregnancyHomeScreenState();
}

class _PregnancyHomeScreenState extends State<PregnancyHomeScreen>
    with WidgetsBindingObserver {
  int? weeks;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadWeeks();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) loadWeeks();
  }

  Future<void> loadWeeks() async {
    int? result;
    try {
      final storage = await SharedPreferences.getInstance();
      final raw = storage.getString(RegistrationScreen.storageKey);
      if (raw != null) {
        final profile = jsonDecode(raw) as Map<String, dynamic>;
        final date = DateTime.tryParse(profile['lastPeriod'] as String? ?? '');
        if (date != null) result = gestationWeeks(date, DateTime.now());
      }
    } catch (_) {
      // Los datos ausentes o inválidos no deben mostrar una semana inventada.
    }
    if (mounted)
      setState(() {
        weeks = result;
        loading = false;
      });
  }

  Widget tile(String title, String image, VoidCallback? onTap,
          {bool urgent = false, required String id}) =>
      Material(
        key: Key(id),
        color: Colors.white,
        elevation: 2,
        shadowColor: const Color(0x22642581),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.asset(image,
                  width: 65,
                  height: 65,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true),
              const SizedBox(height: 14),
              Text(title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 15,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: urgent
                          ? const Color(0xFFBC2026)
                          : const Color(0xFF302338))),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(
        key: const PageStorageKey('home'),
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  loading
                      ? 'Calculando semana de gestación…'
                      : weeks == null
                          ? 'Registra tu fecha de última regla'
                          : 'Semana de gestación: $weeks',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700)),
              if (weeks != null) ...[
                const SizedBox(height: 15),
                ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: TweenAnimationBuilder<double>(
                      tween:
                          Tween(begin: 0, end: (weeks! / 40).clamp(0.0, 1.0)),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 1500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) =>
                          LinearProgressIndicator(
                        key: const Key('gestation-progress'),
                        value: value,
                        minHeight: 12,
                        backgroundColor: Colors.white,
                        color: const Color(0xFFEBA8D2),
                        semanticsLabel: 'Progreso estimado de gestación',
                      ),
                    )),
                const SizedBox(height: 10),
                const Text('Estimación según tu última regla',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ]),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
              builder: (context, constraints) => GridView.count(
                    crossAxisCount:
                        MediaQuery.textScalerOf(context).scale(15) > 19 ? 1 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 190 +
                        (MediaQuery.textScalerOf(context).scale(15) - 15) * 4,
                    children: [
                      tile('SIGNOS DE ALARMA\n(URGENTE)',
                          'assets/images/inicio_alarma.png', widget.onSigns,
                          urgent: true, id: 'home-signs'),
                      tile(
                          'MIS CONTROLES',
                          'assets/images/inicio_controles.png',
                          widget.onControls,
                          id: 'home-controls'),
                      tile('CONSEJOS DEL DÍA',
                          'assets/images/inicio_consejos.png', widget.onAdvice,
                          id: 'home-attention'),
                      tile('CONTACTA AL CENTRO DE SALUD',
                          'assets/images/inicio_contacto.png', widget.onContact,
                          id: 'home-contact'),
                    ],
                  )),
        ],
      );
}
