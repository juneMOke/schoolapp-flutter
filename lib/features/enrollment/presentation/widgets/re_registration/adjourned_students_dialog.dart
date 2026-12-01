import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/enrollment_outcome_dao.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Gérer les ajournés » (R24, décision D3 : geste manuel en V1) : un
/// interrupteur par élève de la classe pas encore réinscrit. Rend les gestes
/// des seuls élèves changés, ou `null` si l'agent annule.
Future<List<EnrollmentOutcomeGesture>?> showAdjournedStudentsDialog(
  BuildContext context,
  List<EnrollmentSummary> rows,
) async {
  final l10n = AppLocalizations.of(context)!;
  final eligible = [
    for (final r in rows)
      if (r.enrollmentId.isEmpty && r.reenrollment != null) r,
  ];
  final selection = <String, bool>{
    for (final r in eligible) r.student.id: r.reenrollment!.adjourned,
  };
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AppConfirmationDialog(
        title: l10n.adjournedManageTitle,
        message: l10n.adjournedManageMessage,
        confirmLabel: l10n.adjournedManageSave,
        cancelLabel: l10n.cancel_reenroll,
        headerIcon: Icons.hourglass_top_rounded,
        details: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final r in eligible)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    PersonNameFormat.full(
                      lastName: r.student.lastName,
                      surname: r.student.surname,
                      firstName: r.student.firstName,
                    ),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: r.reenrollment!.previousEnrollmentId == null
                      ? Text(
                          l10n.adjournedManageNoLink,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        )
                      : null,
                  value: selection[r.student.id] ?? false,
                  onChanged: r.reenrollment!.previousEnrollmentId == null
                      ? null
                      : (v) => setState(() => selection[r.student.id] = v),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  if (confirmed != true) return null;
  return [
    for (final r in eligible)
      if (r.reenrollment!.previousEnrollmentId case final previousId?)
        if (selection[r.student.id] != r.reenrollment!.adjourned)
          EnrollmentOutcomeGesture(
            previousEnrollmentId: previousId,
            studentId: r.student.id,
            outcome: selection[r.student.id]! ? 'ADJOURNED' : 'NONE',
          ),
  ];
}
