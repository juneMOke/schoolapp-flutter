import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/reason_chip.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que rend la fenêtre d'absence : absent, justifié ou non.
class AbsentChoice {
  final StaffAttendanceJustification? justification;

  const AbsentChoice(this.justification);
}

/// « {NOM} est absent » ; `null` : annulé.
Future<AbsentChoice?> showAbsentPopin(BuildContext context, StaffDayRow row) =>
    etShowPopin<AbsentChoice>(
      context,
      (_) => AbsentPopin(row: row),
      blurred: true,
      overShell: true,
    );

/// L'absence est-elle justifiée ? Un motif, ou aucun — et ce que chacun veut
/// dire pour la paie, écrit avant de valider.
class AbsentPopin extends StatefulWidget {
  final StaffDayRow row;

  const AbsentPopin({super.key, required this.row});

  @override
  State<AbsentPopin> createState() => _AbsentPopinState();
}

class _AbsentPopinState extends State<AbsentPopin> {
  StaffAbsenceReason? _reason;

  void _pick(StaffAbsenceReason reason) =>
      setState(() => _reason = _reason == reason ? null : reason);

  void _confirm() {
    final reason = _reason;
    Navigator.of(context).pop(
      AbsentChoice(
        reason == null ? null : StaffAttendanceJustification(reason: reason),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final sheet = size.width < AppBreakpoints.detailCompactMax;
    const radius = AppRadius.card;
    final title = l10n.hrPresRegAbsentTitle(widget.row.member.displayName);
    return SafeArea(
      child: Align(
        alignment: sheet ? Alignment.bottomCenter : Alignment.center,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: sheet
                ? double.infinity
                : AppDimensions.hrPresRegAbsentWidth,
            maxHeight: size.height * AppDimensions.finCollectPopinMaxPart,
          ),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: sheet
                    ? const BorderRadius.vertical(top: radius)
                    : AppRadius.brCard,
                boxShadow: AppElevation.shadowPop,
              ),
              child: Material(
                color: AppColors.surfaceRaised,
                borderRadius: sheet
                    ? const BorderRadius.vertical(top: radius)
                    : AppRadius.brCard,
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _head(title),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.hrPresRegAbsentQuestion,
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final reason in StaffAbsenceReason.values)
                            ReasonChip(
                              label: StaffAttendanceLabels.reason(l10n, reason),
                              selected: reason == _reason,
                              onTap: () => _pick(reason),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _consequence(context, l10n),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          KubaButton(
                            label: l10n.presenceMarkCancel,
                            tone: KubaButtonTone.outline,
                            height: AppDimensions.minTouchTarget,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          KubaButton(
                            label: _reason == null
                                ? l10n.hrPresRegConfirmUnjustified
                                : l10n.hrPresRegConfirmJustified,
                            icon: Icons.highlight_off,
                            tone: KubaButtonTone.danger,
                            height: AppDimensions.minTouchTarget,
                            onPressed: _confirm,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _head(String title) {
    final member = widget.row.member;
    return Row(
      children: [
        PersonAvatar(
          firstName: member.firstName,
          lastName: member.lastName,
          personId: member.id,
          size: AppDimensions.minTouchTarget,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.serifTitle.copyWith(
                  color: AppColors.financeInk,
                  fontSize: AppTypography.titleLarge.fontSize,
                ),
              ),
              if (member.jobTitle case final job?)
                Text(
                  job,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _consequence(BuildContext context, AppLocalizations l10n) {
    final justified = _reason != null;
    return Semantics(
      liveRegion: true,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: justified
              ? AppColors.presenceMarkPresentSoft
              : AppColors.presenceMarkAbsentSoft,
          borderRadius: AppRadius.brMd,
          border: Border.all(
            color: justified
                ? AppColors.presenceMarkPresentBorder
                : AppColors.presenceMarkAbsentBorder,
          ),
        ),
        child: Text(
          justified
              ? l10n.hrPresRegAbsentWithReason
              : l10n.hrPresRegAbsentNoReason,
          style: AppTypography.bodySmall.copyWith(
            color: justified
                ? AppColors.presenceMarkPresentInk
                : AppColors.presenceMarkAbsentInk,
          ),
        ),
      ),
    );
  }
}
