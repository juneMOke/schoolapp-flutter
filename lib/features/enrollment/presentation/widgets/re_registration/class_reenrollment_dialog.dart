import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/class_reenrollment_plan.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration/reenrollment_badges.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// O3 — « Réinscrire la classe » : la liste des élèves et leurs arriérés,
/// les exclus (ajournés) nommés, le rappel de R23. Toujours centrée.
/// Rend `true` sur confirmation.
Future<bool> showClassReenrollmentDialog(
  BuildContext context,
  ClassReenrollmentPlan plan,
) async {
  final l10n = AppLocalizations.of(context)!;
  final target = plan.targetLevelName;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AppConfirmationDialog(
      title: l10n.classReenrollDialogTitle(
        plan.admitted.length,
        target == null ? '' : l10n.classReenrollDialogTargetSuffix(target),
      ),
      message: l10n.classReenrollDialogEyebrow,
      confirmLabel: l10n.classReenrollConfirm(plan.admitted.length),
      cancelLabel: l10n.cancel_reenroll,
      headerIcon: Icons.groups_rounded,
      confirmIcon: Icons.check_rounded,
      details: _ClassReenrollmentDetails(plan: plan),
    ),
  );
  return confirmed ?? false;
}

class _ClassReenrollmentDetails extends StatelessWidget {
  final ClassReenrollmentPlan plan;

  const _ClassReenrollmentDetails({required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final small = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          // Une classe entière tient dans la boîte : elle défile au-delà.
          constraints: const BoxConstraints(maxHeight: 280),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final entry in plan.admitted)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _name(entry.summary),
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (entry.summary.reenrollment case final info?)
                        ArrearsBadge(info: info),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (plan.adjourned.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.classReenrollDialogExcluded(
              plan.adjourned.map(_name).join(', '),
            ),
            style: small.copyWith(color: AppColors.warningInk),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.classReenrollDialogRules, style: small),
      ],
    );
  }

  static String _name(EnrollmentSummary s) => PersonNameFormat.full(
    lastName: s.student.lastName,
    surname: s.student.surname,
    firstName: s.student.firstName,
  );
}
