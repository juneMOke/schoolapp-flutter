import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_evolution_data.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  const motion = ChartMotion(
    progress: 1,
    duration: Duration.zero,
    curve: Curves.linear,
  );
  const series = [
    ResultsEvolutionSeries(
      scope: ResultsScope.school,
      libelle: 'Toute l’école',
      principale: true,
      points: [
        ResultsEvolutionPoint(code: 'É1', moyenne: 3.98, enCours: true),
        ResultsEvolutionPoint(code: 'É2', enCours: true),
      ],
    ),
  ];

  // Recette du 2026-12-09 : la bande de É1 débordait à gauche de l'axe,
  // sur les graduations et la marge du panneau.
  for (final selected in ['É1', 'É2']) {
    test('la bande de $selected reste dans l’axe', () {
      final data = ResultsEvolutionData(
        l10n: l10n,
        series: series,
        codes: const ['É1', 'É2'],
        hidden: const {},
        seuil: 50,
        selectedCodes: {selected},
      ).build(motion);
      final band = data.rangeAnnotations.verticalRangeAnnotations.single;
      expect(band.x1, greaterThanOrEqualTo(data.minX));
      expect(band.x2, lessThanOrEqualTo(data.maxX));
      expect(band.x2, greaterThan(band.x1));
    });
  }

  // Recette du 2026-12-09 : toutes les séries masquées, le seuil disparaissait
  // avec la courbe (fl_chart ne peint rien sans ligne).
  test('le seuil reste quand toutes les séries sont masquées', () {
    final data = ResultsEvolutionData(
      l10n: l10n,
      series: series,
      codes: const ['É1', 'É2'],
      hidden: const {0},
      seuil: 50,
      selectedCodes: const {'É1'},
    ).build(motion);
    expect(data.lineBarsData, isNotEmpty);
    expect(data.lineBarsData.every((b) => !b.show), isTrue);
    expect(data.extraLinesData.horizontalLines.single.y, 50);
  });
}
