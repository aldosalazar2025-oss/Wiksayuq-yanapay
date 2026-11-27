import 'package:flutter/material.dart';
import 'app_colors.dart';

const dailyTips = <({String topic, String advice, IconData icon})>[
  (
    topic: 'Hidratación',
    advice: 'Bebe suficiente agua durante el día.',
    icon: Icons.water_drop_outlined
  ),
  (
    topic: 'Alimentación',
    advice: 'Consume frutas y verduras variadas.',
    icon: Icons.eco_outlined
  ),
  (
    topic: 'Descanso',
    advice: 'Procura dormir y descansar lo suficiente.',
    icon: Icons.bedtime_outlined
  ),
  (
    topic: 'Controles prenatales',
    advice: 'No faltes a tus controles médicos.',
    icon: Icons.calendar_month_outlined
  ),
  (
    topic: 'Higiene',
    advice: 'Mantén una buena higiene personal.',
    icon: Icons.clean_hands_outlined
  ),
  (
    topic: 'Actividad física',
    advice: 'Realiza caminatas suaves si tu profesional de salud lo permite.',
    icon: Icons.directions_walk
  ),
  (
    topic: 'Salud emocional',
    advice: 'Comparte tus preocupaciones con alguien de confianza.',
    icon: Icons.favorite_outline
  ),
  (
    topic: 'Alimentación',
    advice: 'Incluye alimentos ricos en hierro.',
    icon: Icons.restaurant_outlined
  ),
  (
    topic: 'Medicamentos',
    advice: 'No tomes medicamentos sin indicación médica.',
    icon: Icons.medication_outlined
  ),
  (
    topic: 'Movimientos fetales',
    advice: 'Presta atención al patrón habitual de movimientos de tu bebé.',
    icon: Icons.child_care
  ),
  (
    topic: 'Postura',
    advice: 'Evita permanecer demasiado tiempo en una misma posición.',
    icon: Icons.accessibility_new
  ),
  (
    topic: 'Lactancia',
    advice: 'Infórmate sobre los beneficios de la lactancia materna.',
    icon: Icons.baby_changing_station
  ),
  (
    topic: 'Preparación',
    advice: 'Prepara con anticipación tu bolso para el parto.',
    icon: Icons.work_outline
  ),
  (
    topic: 'Salud bucal',
    advice: 'No descuides tu higiene dental.',
    icon: Icons.health_and_safety_outlined
  ),
  (
    topic: 'Señales de alarma',
    advice: 'Aprende a reconocer las señales de peligro del embarazo.',
    icon: Icons.warning_amber_rounded
  ),
];

class DailyTipsScreen extends StatelessWidget {
  const DailyTipsScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: dailyTips.length,
        separatorBuilder: (_, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final tip = dailyTips[index];
          return Container(
            key: ValueKey('daily-tip-${index + 1}'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primaryLight)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(tip.icon, color: AppColors.primary)),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('DÍA ${index + 1}',
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(tip.topic,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 7),
                    Text(tip.advice,
                        style: const TextStyle(fontSize: 14, height: 1.4)),
                  ])),
            ]),
          );
        },
      );
}
