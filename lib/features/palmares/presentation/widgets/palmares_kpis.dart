import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_band.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_card_data.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres de la classe sur la portée choisie : la moyenne, la
/// réussite, l'effectif et le meilleur pourcentage.
class PalmaresKpis extends StatelessWidget {
  final PalmaresStats stats;

  const PalmaresKpis({super.key, required this.stats});

  static const _softPercent = 12;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ranked = stats.ranked.length;
    final first = stats.ranked.firstOrNull;
    String pct(double? value) => value == null
        ? PalmaresFormat.dash
        : l10n.palmaresPercentValue(PalmaresFormat.percent(value));
    EteeloKpiCardData card({
      required String label,
      required String value,
      required Color accent,
      required IconData icon,
      String? subline,
      int? percent,
    }) => EteeloKpiCardData(
      label: label,
      valueText: value,
      accent: accent,
      accentSoft: DashboardTones.teinte(accent, _softPercent),
      icon: icon,
      subline: subline,
      percent: percent,
    );
    return EteeloKpiBand(
      cards: [
        card(
          label: l10n.palmaresKpiAverage,
          value: pct(stats.average),
          accent: DashboardSense.marque,
          icon: Icons.insights_outlined,
          subline: stats.lowest == null
              ? null
              : l10n.palmaresKpiAverageRange(
                  PalmaresFormat.percent(stats.lowest!),
                  PalmaresFormat.percent(stats.highest!),
                ),
        ),
        card(
          label: l10n.palmaresKpiPassed,
          value: l10n.palmaresKpiPassedValue(stats.passed, ranked),
          accent: DashboardSense.encaisse,
          icon: Icons.verified_outlined,
          percent: ranked == 0 ? null : (stats.passed * 100 / ranked).round(),
          subline: l10n.palmaresKpiPassedFailed(ranked - stats.passed),
        ),
        card(
          label: l10n.palmaresKpiEffectif,
          value: '${stats.effectif}',
          accent: DashboardSense.attendu,
          icon: Icons.groups_outlined,
          subline: l10n.palmaresKpiEffectifSub(
            stats.girls,
            stats.boys,
            stats.notRanked,
          ),
        ),
        card(
          label: l10n.palmaresKpiBest,
          value: pct(stats.highest),
          accent: AppColors.bleuProfond,
          icon: Icons.emoji_events_outlined,
          subline: first == null ? null : PalmaresFormat.name(first),
        ),
      ],
    );
  }
}
