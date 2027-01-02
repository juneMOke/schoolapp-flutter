import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les initiales d'une personne dont le serveur donne le nom entier.
class NamedAvatar extends StatelessWidget {
  final String id;
  final String name;
  final double size;

  const NamedAvatar({
    super.key,
    required this.id,
    required this.name,
    this.size = AppDimensions.crsAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final words = name.split(RegExp(r'\s+'));
    return PersonAvatar(
      firstName: words.first,
      lastName: words.length > 1 ? words[1] : '',
      personId: id,
      size: size,
    );
  }
}

/// « 54 % », et l'écart avec la période précédente.
class AverageCell extends StatelessWidget {
  final double? average;
  final double? delta;

  const AverageCell({super.key, required this.average, this.delta});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final average = this.average;
    final small = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    if (average == null) return Text(l10n.crsEvNotYet, style: small);
    final delta = this.delta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ClassEvaluationLabels.percent(average),
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: SuiviLabels.band(MarkBand.of(average)).ink,
          ),
        ),
        if (delta != null)
          Text(ClassEvaluationLabels.delta(l10n, delta), style: small),
      ],
    );
  }
}

/// « 5 sur 6 évaluations » sous sa jauge.
class EvaluationsGauge extends StatelessWidget {
  final int graded;
  final int total;

  const EvaluationsGauge({
    super.key,
    required this.graded,
    required this.total,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.tight,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.crsGaugeWidth,
        ),
        child: ExcludeSemantics(
          child: ResultsGauge(
            percent: total == 0 ? 0 : graded / total * 100,
            color: graded >= total ? AppColors.vertSavane : AppColors.orDoux,
            height: AppDimensions.crsGauge,
            roundEnd: true,
          ),
        ),
      ),
      Text(
        AppLocalizations.of(context)!.oevGradedOf(graded, total),
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}

/// « 4 élèves à surveiller » ; « Rien à signaler » quand tout va bien.
class FlaggedPill extends StatelessWidget {
  final int count;

  const FlaggedPill({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return count == 0
        ? Text(
            l10n.oevNothing,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          )
        : EteeloTonePill(
            icon: Icons.flag_outlined,
            label: l10n.oevFlagged(count),
            ink: AppColors.warningInk,
            soft: AppColors.crsTodoSoft,
          );
  }
}

/// Où en est une évaluation, vu de la direction.
class EvaluationStatePills extends StatelessWidget {
  final EvaluationLine line;
  final DateTime today;

  const EvaluationStatePills({
    super.key,
    required this.line,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = ClassEvaluationLabels.daysFrom(today, line.date);
    final (icon, label, ink, soft) = switch (line) {
      EvaluationLine(draft: true) => (
        Icons.edit_note_rounded,
        l10n.crsEvStageDraft,
        AppColors.textSecondary,
        AppColors.crsNeutralSoft,
      ),
      EvaluationLine(marksPublished: true) => (
        Icons.check_rounded,
        l10n.crsEvStagePublished,
        AppColors.vertSavane,
        AppColors.crsDoneSoft,
      ),
      EvaluationLine(marks: > 0) => (
        Icons.visibility_off_outlined,
        l10n.oevNotPublished,
        AppColors.textSecondary,
        AppColors.crsNeutralSoft,
      ),
      _ when days >= 0 => (
        Icons.calendar_today_outlined,
        l10n.crsEvInDays(days),
        AppColors.bleuArdoise,
        AppColors.bleuArdoiseSoft,
      ),
      _ => (
        Icons.schedule_rounded,
        l10n.oevAwaited,
        AppColors.warningInk,
        AppColors.crsTodoSoft,
      ),
    };
    return EteeloTonePill(icon: icon, label: label, ink: ink, soft: soft);
  }
}

/// Les onglets d'un bandeau : toute la largeur au téléphone, la leur ailleurs.
class HeroTabs<T> extends StatelessWidget {
  final T selected;
  final ValueChanged<T> onSelected;
  final List<(T, String)> tabs;

  const HeroTabs({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final narrow = AgendaHero.isNarrow(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: narrow ? null : 1,
      child: KubaBannerTabs<T>(
        expand: narrow,
        semanticsLabel: AppLocalizations.of(context)!.oevTabs,
        selected: selected,
        onSelected: onSelected,
        tabs: [
          for (final (value, label) in tabs)
            KubaBannerTab(value: value, label: label),
        ],
      ),
    );
  }
}

/// Une précision sous un nom, en petit.
class MutedLine extends StatelessWidget {
  final String text;

  const MutedLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Text(
      text,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    ),
  );
}
