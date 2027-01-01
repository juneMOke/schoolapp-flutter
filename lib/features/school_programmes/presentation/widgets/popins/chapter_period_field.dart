import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La période d'un chapitre. Une période clôturée, ou qu'une classe a déjà
/// dépassée, ne se choisit plus ; un chapitre commencé garde la sienne.
class ChapterPeriodField extends StatelessWidget {
  final ProgrammeDetail programme;
  final ProgrammeChapter? chapter;
  final DateTime today;
  final String? value;
  final String? error;
  final ValueChanged<String>? onChanged;

  /// Faux : l'enseignant range son chapitre dans toute période ouverte, même
  /// derrière un chapitre commencé.
  final bool keepsOrder;

  const ChapterPeriodField({
    super.key,
    required this.programme,
    required this.chapter,
    required this.today,
    required this.value,
    required this.error,
    required this.onChanged,
    this.keepsOrder = true,
  });

  /// Rangé en fin de période, il ne doit précéder aucun chapitre commencé.
  static bool isOpen(
    ProgrammeDetail programme,
    ProgrammeChapter? chapter,
    ProgrammePeriod period,
  ) {
    if (chapter?.periodId == period.id) return true;
    if (chapter?.settled ?? false) return false;
    // Un chapitre commencé sans période rejoint celle où il a été vu.
    if (chapter?.started ?? false) return true;
    if (period.closed) return false;
    return !_behind(programme, period);
  }

  static bool _behind(ProgrammeDetail programme, ProgrammePeriod period) =>
      programme.chapters.any(
        (c) =>
            c.started &&
            (programme.period(c.periodId)?.rank ?? 0) > period.rank,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locked = chapter?.settled ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(l10n.opgFieldPeriod, style: AppTypography.labelMedium),
        LayoutBuilder(
          builder: (context, box) {
            final min = MediaQuery.textScalerOf(
              context,
            ).scale(AppDimensions.crsNumberField);
            const gap = AppSpacing.sm;
            final columns = ((box.maxWidth + gap) / (min + gap)).floor().clamp(
              1,
              4,
            );
            final width = ((box.maxWidth - gap * (columns - 1)) / columns)
                .floorToDouble();
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final p in programme.periods)
                  SizedBox(width: width, child: _choice(l10n, p, locked)),
              ],
            );
          },
        ),
        if (locked)
          Text(
            l10n.opgPeriodLocked(
              ProgrammeLabels.startedIn(l10n, programme, chapter!),
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        if (error case final error?) CreationIssue(error),
      ],
    );
  }

  Widget _choice(AppLocalizations l10n, ProgrammePeriod period, bool locked) {
    final selected = period.id == value;
    final open =
        !locked &&
        onChanged != null &&
        (isOpen(programme, chapter, period) || (!keepsOrder && !period.closed));
    final label = ProgrammeLabels.period(l10n, period);
    final state = period.closed
        ? l10n.opgPeriodClosed
        : !open && _behind(programme, period) && !selected
        ? l10n.opgPeriodBehind
        : period.isCurrentOn(today)
        ? l10n.opgOngoing
        : period.isComingOn(today)
        ? l10n.opgComing
        : period.end == null
        ? null
        : l10n.opgPeriodOver;
    final ink = selected
        ? AppColors.textOnDark
        : open
        ? AppColors.textPrimary
        : AppColors.textMutedAa;
    final onTap = open ? () => onChanged!(period.id) : null;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      enabled: open,
      label: [label, ?state].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? AppColors.bleuArdoise
            : open
            ? AppColors.surfaceRaised
            : AppColors.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(
            color: selected ? AppColors.bleuArdoise : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: AppTypography.labelLarge.copyWith(color: ink),
                  ),
                  if (state != null)
                    Text(
                      state,
                      style: AppTypography.bodySmall.copyWith(color: ink),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
