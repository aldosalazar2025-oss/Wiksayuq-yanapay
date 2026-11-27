import 'alarm_catalog.dart';
import 'package:flutter/material.dart';
import 'section_media_carousel.dart';

class HeadacheDetailScreen extends StatelessWidget {
  const HeadacheDetailScreen(
      {super.key, required this.onSeekCare, this.footer});
  final VoidCallback onSeekCare;
  final Widget? footer;
  @override
  Widget build(BuildContext context) => ListView(
        key: const PageStorageKey('headache-detail'),
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(AlarmCatalog.titles[1],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold))),
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Durante el embarazo, el dolor de cabeza intenso, los zumbidos de oídos o el dolor en la boca del estómago pueden ser señales de preeclampsia. Busca atención médica de inmediato.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.4),
              )),
          const SizedBox(height: 24),
          FilledButton.icon(
              onPressed: onSeekCare,
              icon: const Icon(Icons.local_hospital_outlined, size: 20),
              label: const Text('Buscar atención')),
          const SizedBox(height: 36),
          SectionMediaCarousel(
            key: Key('headache-media-carousel'),
            title: AlarmCatalog.titles[1],
            photos: ['assets/images/dolor_cabeza_zumbidos.jpeg'],
            videos: [],
            videoKeyPrefix: 'headache-video',
          ),
          const SizedBox(height: 16),
          const Text('Fuente de la descripción: MINSA / INMP.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey)),
          if (footer != null) ...[const SizedBox(height: 24), footer!],
        ],
      );
}
