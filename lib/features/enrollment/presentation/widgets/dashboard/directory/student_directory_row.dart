import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_listing_tones.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_pills.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_entry_type_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau de la liste nominative (R29) : en-tête terre cuite (l'habillage
/// des listes d'inscription), zébrure, une ligne par élève — avatar et
/// identité, classe, type en pastille, tuteur et son téléphone, dossier en
/// pastille. Sous [AppBreakpoints.dataTableCardsMax], une carte par élève.
class StudentDirectoryTable extends StatelessWidget {
  final List<StudentDirectoryRow> rows;

  /// Ouvre la vue dossier de l'élève (Q3) ; une ligne sans inscription
  /// connue ne s'ouvre pas.
  final ValueChanged<StudentDirectoryRow>? onOpen;

  const StudentDirectoryTable({super.key, required this.rows, this.onOpen});

  static const List<double?> _widths = [
    null,
    AppDimensions.enrollmentDirColClass,
    AppDimensions.enrollmentDirColType,
    AppDimensions.enrollmentDirColGuardian,
    AppDimensions.enrollmentDirColDossier,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloColumnTable(
      tone: EnrollmentListingTones.table,
      cardsBelow: AppBreakpoints.dataTableCardsMax,
      minWidth: AppDimensions.enrollmentDirMinWidth,
      frozenFirstColumn: true,
      widths: _widths,
      headers: [
        l10n.dirColStudent,
        l10n.dirColClass,
        l10n.dirColType,
        l10n.dirColGuardian,
        l10n.dirColDossier,
      ],
      rowCount: rows.length,
      row: (context, index) => _row(context, rows[index]),
    );
  }

  EteeloColumnTableRow _row(BuildContext context, StudentDirectoryRow row) {
    final l10n = AppLocalizations.of(context)!;
    final meta = AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa);
    final sexAndDate = [
      if (row.gender == 'FEMALE') l10n.dirGenderFemale,
      if (row.gender == 'MALE') l10n.dirGenderMale,
      if (row.enrollmentDate case final d?) formatIsoDay(d),
    ].join(' · ');
    final type = row.type;
    final onOpen = this.onOpen;
    final openable = onOpen != null && (row.enrollmentId?.isNotEmpty ?? false);
    return EteeloColumnTableRow(
      onTap: openable ? () => onOpen(row) : null,
      widths: _widths,
      cells: [
        Row(
          children: [
            PersonAvatar(
              firstName: row.firstName ?? '',
              lastName: row.lastName,
              personId: row.studentId,
              studentPhotoOf: row.studentId,
              size: AppDimensions.enrollmentDashboardDayAvatarSize,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PersonNameFormat.full(
                      lastName: row.lastName,
                      surname: row.surname,
                      firstName: row.firstName,
                    ),
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (sexAndDate.isNotEmpty) Text(sexAndDate, style: meta),
                ],
              ),
            ),
          ],
        ),
        Text(
          row.classroomName ?? l10n.dirUnassigned,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
        ),
        if (type == null)
          const SizedBox.shrink()
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: EnrollmentEntryTypePill(
              label: type == DirectoryType.formerStudent
                  ? l10n.dirTypeFormer
                  : l10n.dirTypeNew,
              isReturning: type == DirectoryType.formerStudent,
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              row.guardianName ?? l10n.dirNoGuardian,
              style: AppTypography.bodySmall.copyWith(
                color: row.guardianName == null
                    ? AppColors.textMutedAa
                    : AppColors.textPrimary,
              ),
            ),
            if (row.guardianPhone case final phone?) Text(phone, style: meta),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DirectoryDossierCell(row: row),
        ),
      ],
    );
  }
}
