import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_tiles.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_segmented.dart';

import '../../../helpers/capture_bench.dart';

void main() {
  Widget page({VoidCallback? onTile, ValueChanged<int>? onChanged}) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AgendaHero(
            eyebrow: 'Agenda & Horaires',
            title: 'Calendriers scolaires',
            subtitle:
                'Le cadre national et les événements de l’école, un '
                'calendrier par année scolaire.',
            action: AgendaHeroAction(
              label: 'Nouveau calendrier',
              icon: Icons.add_rounded,
              onPressed: () {},
            ),
            blocks: [
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const AgendaRing(
                    percent: 36,
                    label: '36%',
                    semantics: '36 %',
                  ),
                  const AgendaHeroPill('En vigueur', tone: AgendaPillTone.live),
                  AgendaHeroAction(
                    label: 'Ouvrir le calendrier',
                    trailing: Icons.arrow_forward_rounded,
                    veiled: true,
                    onPressed: () {},
                  ),
                ],
              ),
              AgendaHeroTiles(
                tiles: [
                  AgendaHeroTile(
                    icon: Icons.schedule_rounded,
                    label: 'En ce moment',
                    text: 'Examens du 1er semestre',
                    detail: '21 → 30 déc.',
                    lead: true,
                    onTap: onTile ?? () {},
                  ),
                  const AgendaHeroTile(
                    icon: Icons.import_contacts_rounded,
                    label: 'Période',
                    text: 'Hors période',
                    detail: 'entre deux périodes',
                  ),
                  const AgendaHeroTile(
                    icon: Icons.event_outlined,
                    label: 'Prochaine échéance',
                    text: 'J−4',
                    detail: 'Vacances de Noël et Nouvel An',
                    valueColor: AppColors.agendaHeroGold,
                  ),
                  const AgendaHeroTile(
                    icon: Icons.warning_amber_rounded,
                    label: 'À vérifier',
                    count: 7,
                    detail: 'dates reprises, année prochaine',
                    valueColor: AppColors.agendaHeroGold,
                    selected: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          AgendaSegmented<int>(
            value: 1,
            semanticLabel: 'Cycle',
            onChanged: onChanged ?? (_) {},
            segments: const [
              AgendaSegment(0, 'Primaire', count: 0),
              AgendaSegment(1, 'Secondaire', count: 5),
              AgendaSegment(2, 'Mois', icon: Icons.calendar_today_outlined),
            ],
          ),
        ],
      ),
    ),
  );

  for (final (size, scale) in const [
    (Size(1440, 900), 1.0),
    (Size(1280, 800), 1.0),
    (Size(800, 1280), 1.0),
    (Size(600, 960), 1.3),
    (Size(360, 740), 1.0),
    (Size(360, 740), 1.3),
  ]) {
    testWidgets('${size.width.toInt()} ×$scale : rien ne déborde', (t) async {
      await CaptureBench.pump(t, page(), size: size, textScale: scale);
      expect(t.takeException(), isNull);
      expect(find.text('7'), findsOneWidget);
      await CaptureBench.shoot(t, 'hero-${size.width.toInt()}-$scale');
    });
  }

  testWidgets('une tuile et un choix répondent ; le choix actif, non', (
    t,
  ) async {
    var tiles = 0;
    final picked = <int>[];
    await CaptureBench.pump(
      t,
      page(onTile: () => tiles++, onChanged: picked.add),
    );
    await t.tap(find.text('Examens du 1er semestre'));
    await t.tap(find.text('Secondaire'));
    await t.tap(find.text('Primaire'));
    expect(tiles, 1);
    expect(picked, [0]);
    final segment = find.ancestor(
      of: find.text('Primaire'),
      matching: find.byType(InkWell),
    );
    expect(t.getSize(segment.first).height, greaterThanOrEqualTo(48));
  });
}
