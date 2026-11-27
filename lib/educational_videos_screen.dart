import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'asset_video_player.dart';
import 'page_app_bar.dart';
import 'video_previews.dart';

const educationalVideos = <({String title, String asset})>[
  (title: 'Sangrado vaginal', asset: 'assets/videos/sangrado_vaginal.mp4'),
  (
    title: 'Dolor de cabeza y zumbidos',
    asset: 'assets/videos/dolor_cabeza_zumbidos.mp4'
  ),
  (
    title: 'Pérdida de líquido amniótico',
    asset: 'assets/videos/perdida_liquido_amniotico.mp4'
  ),
  (title: 'Náuseas y vómitos', asset: 'assets/videos/nauseas_vomitos.mp4'),
  (
    title: 'Disminución o ausencia de movimientos fetales',
    asset: 'assets/videos/disminucion_movimientos_fetales.mp4'
  ),
];
String videoSearchText(String value) {
  var text = value.toLowerCase().trim();
  const accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u'};
  for (final entry in accents.entries) {
    text = text.replaceAll(entry.key, entry.value);
  }
  return text;
}

class EducationalVideosScreen extends StatefulWidget {
  const EducationalVideosScreen({super.key});
  @override
  State<EducationalVideosScreen> createState() =>
      _EducationalVideosScreenState();
}

class _EducationalVideosScreenState extends State<EducationalVideosScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final matches = educationalVideos
        .where((item) =>
            videoSearchText(item.title).contains(videoSearchText(query)))
        .toList();
    return Column(children: [
      Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Buscar',
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide:
                          const BorderSide(color: Color(0xFFE4DFE7)))))),
      Expanded(
          child: matches.isEmpty
              ? const Center(child: Text('No se encontraron videos.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: matches.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 18),
                  itemBuilder: (context, index) {
                    final item = matches[index];
                    return Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                          onTap: () => Navigator.of(context)
                              .push(MaterialPageRoute<void>(
                                  builder: (context) => Scaffold(
                                        appBar: pageAppBar(context,
                                            title: item.title,
                                            leading: const BackButton()),
                                        body: SafeArea(
                                            child: Center(
                                                child: ConstrainedBox(
                                                    constraints:
                                                        const BoxConstraints(
                                                            maxWidth: 600),
                                                    child: SizedBox(
                                                        width: double.infinity,
                                                        height:
                                                            MediaQuery.sizeOf(
                                                                        context)
                                                                    .height *
                                                                .65,
                                                        child: AssetVideoPlayer(
                                                            asset:
                                                                item.asset))))),
                                      ))),
                          child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(children: [
                                SizedBox(
                                    width:
                                        (MediaQuery.sizeOf(context).width * .40)
                                            .clamp(100.0, 180.0),
                                    height: 105,
                                    child:
                                        Stack(fit: StackFit.expand, children: [
                                      ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.asset(
                                              videoPreviews[item.asset]!.image,
                                              fit: BoxFit.cover)),
                                      const Center(
                                          child: Icon(Icons.play_circle_fill,
                                              color: Colors.white, size: 44)),
                                    ])),
                                const SizedBox(width: 14),
                                Expanded(
                                    child: Text(item.title,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            height: 1.2,
                                            fontWeight: FontWeight.w800))),
                              ]))),
                    );
                  },
                )),
    ]);
  }
}

class AlarmFooter extends StatelessWidget {
  const AlarmFooter(
      {super.key, required this.onVideos, required this.onContact});
  final VoidCallback onVideos, onContact;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Ñawpaqman atiparquy.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold)),
          const Text('¡Juntos por una maternidad segura!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 12)),
          const SizedBox(height: 8),
          for (final entry in [
            ('Aprender más (Video)', onVideos),
            ('¡LLAMAR A ESTABLECIMIENTO!', onContact)
          ])
            Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: entry.$2,
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          shape: const StadiumBorder()),
                      child: Text(entry.$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13)),
                    ))),
        ]),
      );
}
