import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La teinte du bouton œil.
const int _eyePercent = 10;

/// La teinte de la ligne survolée.
const int _hoverPercent = 8;

/// Le tableau de la liste nominative (E) : en-tête terre cuite clair,
/// Élève · Classe · Type · Tuteur · Dossier · œil ; une carte par élève
/// sous 760 (Q6). Toucher un élève ouvre son dossier (I8) ; la ligne
/// [lit] s'éclaire au retour.
class InsTdbStudentsTable extends StatelessWidget {
  final List<StudentDirectoryRow> rows;
  final ValueChanged<StudentDirectoryRow> onOpen;
  final String? lit;

  /// Change à chaque retour : l'éclat repart.
  final Object? litTrigger;

  const InsTdbStudentsTable({
    super.key,
    required this.rows,
    required this.onOpen,
    this.lit,
    this.litTrigger,
  });

  static const List<double?> _widths = [
    null,
    AppDimensions.enrollmentDirColClass,
    AppDimensions.enrollmentDirColType,
    AppDimensions.enrollmentDirColGuardian,
    AppDimensions.enrollmentDirColDossier,
    AppDimensions.insTdbColEye,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        return EteeloColumnTable(
          tone: ListingTones.tableLight,
          cardsBelow: AppBreakpoints.detailCompactMax,
          minWidth: AppDimensions.enrollmentDirMinWidth,
          widths: _widths,
          headers: [
            l10n.insTdbColStudent,
            l10n.insTdbColClassroom,
            l10n.insTdbColType,
            l10n.insTdbColGuardian,
            l10n.insTdbColDossier,
            '',
          ],
          rowCount: rows.length,
          row: (context, i) => _row(context, rows[i], cards: cards),
        );
      },
    );
  }

  EteeloColumnTableRow _row(
    BuildContext context,
    StudentDirectoryRow row, {
    required bool cards,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final openable = row.enrollmentId?.isNotEmpty ?? false;
    final date = row.enrollmentDate == null
        ? null
        : formatIsoDay(row.enrollmentDate!);
    final meta = switch (row.gender) {
      'FEMALE' when date != null => l10n.insTdbEnrolledGirl(date),
      'MALE' when date != null => l10n.insTdbEnrolledBoy(date),
      'FEMALE' => l10n.insTdbGenderGirl,
      'MALE' => l10n.insTdbGenderBoy,
      _ when date != null => l10n.insTdbEnrolledOn(date),
      _ => null,
    };
    final name = PersonNameFormat.full(
      lastName: row.lastName,
      surname: row.surname,
      firstName: row.firstName,
    );
    return EteeloColumnTableRow(
      onTap: openable ? () => onOpen(row) : null,
      // Survol : fond terre cuite très pâle, comme la maquette animée (M4) ;
      // au retour de son dossier, la ligne s'éclaire en bleu puis s'estompe
      // (M6).
      hoverBackground: DashboardTones.teinte(
        AppColors.terreCuite,
        _hoverPercent,
      ),
      flash: row.studentId == lit ? AppColors.info : null,
      flashTrigger: litTrigger,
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
                    name,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (meta != null)
                    Text(
                      meta,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        Text(
          row.classroomName ?? l10n.insTdbNoClass,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
        ),
        if (row.type case final type?)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InsTdbTypePill(type: type),
          )
        else
          const SizedBox.shrink(),
        InsTdbGuardianCell(row: row),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: InsTdbDossierCell(row: row),
        ),
        if (cards || !openable)
          const SizedBox.shrink()
        else
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _EyeButton(
              tooltip: l10n.insTdbOpenFile(name),
              onPressed: () => onOpen(row),
            ),
          ),
      ],
    );
  }
}

/// Le bouton œil d'une ligne : bleu pâle au repos, plein quand la ligne est
/// survolée (M4, comme la liste Première inscription).
class _EyeButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;

  const _EyeButton({required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final filled = EteeloColumnRowHover.of(context);
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        animationDuration: resultsMotion(context)
            ? AppMotion.medium
            : Duration.zero,
        backgroundColor: filled
            ? AppColors.bleuProfond
            : DashboardTones.teinte(AppColors.bleuArdoise, _eyePercent),
        foregroundColor: filled ? AppColors.textOnDark : AppColors.bleuArdoise,
      ),
      icon: const Icon(
        Icons.visibility_outlined,
        size: AppDimensions.insTdbLegendLine + 4,
      ),
    );
  }
}
