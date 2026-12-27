import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_panel.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/to_mark_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que vaut une arrivée pointée maintenant.
enum ArrivalNow { onTime, late, past }

/// « À pointer » : une ligne par agent, « Absent » et « Arrivé ».
class ToMarkPanel extends StatelessWidget {
  final List<StaffDayRow> rows;
  final StaffDayRegister register;
  final ArrivalNow now;

  /// Une disposition de téléphone : boutons réduits, lignes qui glissent.
  final bool compact;

  const ToMarkPanel({
    super.key,
    required this.rows,
    required this.register,
    required this.now,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = StaffRegisterActions(context);
    final canEdit = actions.canEditDay;
    final bulk = canEdit && rows.any((row) => row.hasContract);
    return RegisterPanel(
      icon: Icons.front_hand_outlined,
      title: l10n.hrPresRegToMark,
      count: rows.length,
      color: AppColors.presenceMarkNone,
      soft: AppColors.presenceMarkNoneSoft,
      action: !bulk
          ? null
          : Semantics(
              label: l10n.hrPresRegMarkRest,
              button: true,
              excludeSemantics: true,
              onTap: () => actions.markUnmarked(PresenceStatus.present),
              child: OutlinedButton.icon(
                onPressed: () => actions.markUnmarked(PresenceStatus.present),
                icon: const Icon(
                  Icons.checklist_rounded,
                  size: AppDimensions.hrInsightIconSize,
                ),
                label: Text(
                  compact ? l10n.hrPresRegAllShort : l10n.hrPresRegAllPresent,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  foregroundColor: AppColors.financeInk,
                  textStyle: AppTypography.labelMedium,
                  side: const BorderSide(color: AppColors.border),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                  ),
                ),
              ),
            ),
      footer: rows.isEmpty || !canEdit
          ? null
          : switch (now) {
              ArrivalNow.onTime => l10n.hrPresRegHintOnTime,
              ArrivalNow.late => l10n.hrPresRegHintLate,
              ArrivalNow.past => l10n.hrPresRegHintPast,
            },
      child: rows.isEmpty
          ? _EveryoneMarked(
              // La validation n'est à portée que si elle a un sens : tout le
              // registre pointé, pas seulement la liste filtrée.
              onValidate: canEdit && register.count(PresenceStatus.none) == 0
                  ? () => actions.validate(register)
                  : null,
            )
          : Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.border),
                  ToMarkRow(
                    key: ValueKey(row.member.id),
                    row: row,
                    late: now == ArrivalNow.late,
                    frozen: register.frozen,
                    canEdit: canEdit,
                    compact: compact,
                  ),
                ],
              ],
            ),
    );
  }
}

class _EveryoneMarked extends StatelessWidget {
  final VoidCallback? onValidate;

  const _EveryoneMarked({required this.onValidate});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EtRiseIn(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            Container(
              width: AppDimensions.hrPresRegDoneMedallion,
              height: AppDimensions.hrPresRegDoneMedallion,
              decoration: const BoxDecoration(
                color: AppColors.presenceMarkPresent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: AppColors.textOnDark),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.hrPresRegEveryoneMarked,
              textAlign: TextAlign.center,
              style: AppTypography.serifTitle.copyWith(
                color: AppColors.financeInk,
                fontSize: AppTypography.titleLarge.fontSize,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.hrPresRegDoneBody,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (onValidate case final validate?) ...[
              const SizedBox(height: AppSpacing.lg),
              KubaButton(
                label: l10n.staffAttendanceValidateReport,
                icon: Icons.task_outlined,
                height: AppDimensions.minTouchTarget,
                onPressed: validate,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
