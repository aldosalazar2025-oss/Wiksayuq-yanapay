import 'alarm_catalog.dart';
import 'package:flutter/material.dart';
import 'section_media_carousel.dart';

class FluidLossDetailScreen extends StatelessWidget {
  const FluidLossDetailScreen(
      {super.key, required this.onSeekCare, this.footer});
  final VoidCallback onSeekCare;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => ListView(
        key: const PageStorageKey('fluid-loss-detail'),
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(AlarmCatalog.titles[3],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold))),
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'El líquido amniótico rodea y protege a tu bebé. Si sale líquido por la vagina, puede haberse roto la bolsa amniótica. Acude lo antes posible al establecimiento de salud.',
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
            key: Key('fluid-loss-media-carousel'),
            title: AlarmCatalog.titles[3],
            photos: ['assets/images/perdida_liquido.jpeg'],
            videos: [],
            videoKeyPrefix: 'fluid-loss-video',
          ),
          if (footer != null) ...[const SizedBox(height: 24), footer!],
        ],
      );
}
