import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dossier_incomplete_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de la liste nominative (R29). [compact] sous 760 : identité,
/// puis classe, type et dossier sur une seconde ligne.
class StudentDirectoryRowTile extends StatelessWidget {
  final StudentDirectoryRow row;
  final bool compact;

  const StudentDirectoryRowTile({
    super.key,
    required this.row,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final identity = PersonNameFormat.full(
      lastName: row.lastName,
      surname: row.surname,
      firstName: row.firstName,
    );
    final meta = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final sexAndDate = [
      if (row.gender == 'FEMALE') l10n.dirGenderFemale,
      if (row.gender == 'MALE') l10n.dirGenderMale,
      if (row.enrollmentDate case final d?) formatIsoDay(d),
    ].join(' · ');
    final classroom = row.classroomName ?? l10n.dirUnassigned;
    final type = switch (row.type) {
      DirectoryType.newStudent => l10n.dirTypeNew,
      DirectoryType.formerStudent => l10n.dirTypeFormer,
      null => '',
    };
    final dossier = _DossierCell(row: row);
    final student = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          identity,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (sexAndDate.isNotEmpty) Text(sexAndDate, style: meta),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                student,
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(classroom, style: meta),
                    if (type.isNotEmpty) Text(type, style: meta),
                    dossier,
                  ],
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: student),
                Expanded(flex: 2, child: Text(classroom, style: meta)),
                Expanded(flex: 2, child: Text(type, style: meta)),
                Expanded(
                  flex: 3,
                  child: Text(
                    row.guardianName == null
                        ? l10n.dirNoGuardian
                        : [row.guardianName, ?row.guardianPhone].join('\n'),
                    style: meta,
                  ),
                ),
                Expanded(flex: 3, child: dossier),
              ],
            ),
    );
  }
}

class _DossierCell extends StatelessWidget {
  final StudentDirectoryRow row;

  const _DossierCell({required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.labelSmall.copyWith(
      fontWeight: FontWeight.w600,
    );
    final owing = [
      for (final m in row.arrears?.entries ?? const [])
        if (m.amountInCents > 0) MoneyFormat.format(m),
    ];
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        if (row.deactivated)
          Text(
            l10n.dirDossierDeactivated,
            style: style.copyWith(color: AppColors.textSecondary),
          )
        else if (row.missing.isNotEmpty)
          Tooltip(
            message: l10n.dossierMissingList(
              DossierGapLabels.join(l10n, row.missing),
            ),
            child: const DossierIncompletePill(compact: true),
          )
        else
          Text(
            l10n.dirDossierComplete,
            style: style.copyWith(color: AppColors.success),
          ),
        if (owing.isNotEmpty)
          Text(
            l10n.arrearsAmount(owing.join(' · ')),
            style: style.copyWith(color: AppColors.error),
          ),
      ],
    );
  }
}
