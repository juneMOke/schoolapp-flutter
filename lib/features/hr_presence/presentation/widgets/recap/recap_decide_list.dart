import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_agent_name.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_leaving_rows.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les absences à trancher : justifier, ou confirmer la retenue. Le montant
/// d'un jour est indicatif — seul le total de l'agent fait foi.
class RecapDecideList extends StatelessWidget {
  final HrAttendanceRecap recap;
  final List<HrAttendanceUnjustifiedDay> absences;
  final bool stacked;

  const RecapDecideList({
    super.key,
    required this.recap,
    required this.absences,
    required this.stacked,
  });

  /// La Paie retiendra-t-elle ce jour ? Un vacataire à l'heure n'est payé que
  /// ses heures ; une école peut ne rien retenir. Sans droit de paie, on ne
  /// sait pas : on parle de retenue, comme la règle générale.
  static bool withheld(HrAttendanceRecap recap, HrAttendanceRecapRow? row) =>
      !(recap.hasPay && !recap.absenceDeductionEnabled) &&
      !(row?.agent.isHourly ?? false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = RecapGestures(context);
    final rows = {for (final row in recap.staff) row.agent.staffMemberId: row};
    final anyKept = absences.any(
      (absence) => withheld(recap, rows[absence.staffMemberId]),
    );
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RecapLeavingRows<HrAttendanceUnjustifiedDay>(
            items: absences,
            keyOf: (absence) => '${absence.staffMemberId}|${absence.date}',
            builder: (absence) => _Absence(
              absence: absence,
              row: rows[absence.staffMemberId],
              kept: withheld(recap, rows[absence.staffMemberId]),
              deductionOff: recap.hasPay && !recap.absenceDeductionEnabled,
              stacked: stacked,
            ),
          ),
          if (gestures.canWrite && absences.length > 1)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () =>
                    unawaited(gestures.retain(absences, kept: anyKept)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.presenceMarkAbsentInk,
                  minimumSize: const Size.square(AppDimensions.minTouchTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  textStyle: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(
                  anyKept
                      ? l10n.hrPresRecapKeepAll(absences.length)
                      : l10n.hrPresRecapConfirmAll(absences.length),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Absence extends StatelessWidget {
  final HrAttendanceUnjustifiedDay absence;
  final HrAttendanceRecapRow? row;
  final bool kept;
  final bool deductionOff;
  final bool stacked;

  const _Absence({
    required this.absence,
    required this.row,
    required this.kept,
    required this.deductionOff,
    required this.stacked,
  });

  @override
  Widget build(BuildContext context) {
    final agent = row?.agent;
    if (agent == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final gestures = RecapGestures(context);
    final day = RecapText.day(context, absence.date);
    final cents = absence.deductionInCents;
    final currency = absence.currency;
    final note = kept
        ? (cents == null || currency == null
              ? null
              : l10n.hrPresRecapAbsentIfKept(RecapText.money(cents, currency)))
        : deductionOff
        ? l10n.hrPresRecapAbsentOff
        : l10n.hrPresRecapAbsentHourly;
    final identity = Row(
      children: [
        PersonAvatar(
          firstName: agent.firstName ?? '',
          lastName: agent.lastName,
          personId: agent.staffMemberId,
          size: AppDimensions.hrPresRecapAvatar,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecapAgentName(agent),
              Text(
                [l10n.hrPresRecapAbsentOn(day), ?note].join(' · '),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.presenceMarkAbsentInk,
                ),
              ),
              if (!absence.classDay)
                Text(
                  l10n.hrPresRecapAbsentClosedDay,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    final name = RecapText.name(agent);
    final actions = !gestures.canWrite
        ? const <Widget>[]
        : [
            Semantics(
              button: true,
              label: l10n.hrPresRecapJustifyA11y(name, day),
              onTap: () => unawaited(gestures.justify(absence)),
              excludeSemantics: true,
              child: KubaButton(
                label: l10n.hrPresRecapJustify,
                tone: KubaButtonTone.outline,
                height: AppDimensions.minTouchTarget,
                dense: true,
                squared: true,
                onPressed: () => unawaited(gestures.justify(absence)),
              ),
            ),
            Semantics(
              button: true,
              label: kept
                  ? l10n.hrPresRecapKeepA11y(name, day)
                  : l10n.hrPresRecapConfirmA11y(name, day),
              onTap: () => unawaited(gestures.retain([absence], kept: kept)),
              excludeSemantics: true,
              child: KubaButton(
                label: kept ? l10n.hrPresRecapKeep : l10n.hrPresRecapConfirm,
                tone: kept ? KubaButtonTone.danger : KubaButtonTone.secondary,
                height: AppDimensions.minTouchTarget,
                dense: true,
                squared: true,
                onPressed: () =>
                    unawaited(gestures.retain([absence], kept: kept)),
              ),
            ),
          ];
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                identity,
                if (actions.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: actions,
                  ),
              ],
            )
          : Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: identity),
                ...actions,
              ],
            ),
    );
  }
}
