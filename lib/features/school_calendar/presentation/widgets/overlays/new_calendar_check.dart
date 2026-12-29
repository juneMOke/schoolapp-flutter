import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_dialog_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/new_calendar_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 2 : ce qui va être créé, avant de l'envoyer.
class NewCalendarCheck extends StatelessWidget {
  final NewCalendarYear year;
  final NewCalendarFacts? facts;

  const NewCalendarCheck({super.key, required this.year, this.facts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final integrated = year.framework == FrameworkState.integrated;
    final known = facts;
    Widget row(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          Expanded(child: a),
          Expanded(child: b),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        row(
          _Fact(l10n.agdCalFactYear, year.yearLabel),
          _Fact(
            l10n.agdCalFactStatus,
            CalendarLabels.phase(l10n, CalendarPhase.draft),
          ),
        ),
        row(
          _Fact(
            l10n.agdCalFactStart,
            known == null
                ? l10n.agdCalFactStartUnknown
                : CalendarLabels.weekdayWithYear(context, known.start),
          ),
          _Fact(
            l10n.agdCalFactNational,
            !integrated
                ? l10n.agdCalFactNationalNone
                : known == null
                ? l10n.agdCalFactNationalAwaited
                : '${known.national}',
          ),
        ),
        integrated
            ? CalendarFrameworkNotice(year: year.yearLabel, integrated: true)
            : EteeloNotice.tinted(
                message: l10n.agdCalNewEmptyNotice,
                icon: Icons.schedule_rounded,
                ink: AppColors.staffPartialInk,
                background: AppColors.feeStatusPartialSoft,
              ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  final String label;
  final String value;

  const _Fact(this.label, this.value);

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.agdCalFact,
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: AppTypography.capsLetterSpacing,
            ),
          ),
          Text(
            value,
            style: AppTypography.titleSmall.copyWith(
              color: AppColors.bleuProfond,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
