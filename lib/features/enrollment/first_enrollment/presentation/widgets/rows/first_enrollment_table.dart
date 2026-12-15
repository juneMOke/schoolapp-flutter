import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_cells.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_dossier_cell.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_row_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _litPercent = 10;

/// La sélection vue du tableau : qui est coché, et les deux gestes.
class FeCheck {
  final bool Function(FirstEnrollmentRow row) isSelected;
  final ValueChanged<FirstEnrollmentRow> onToggle;

  /// La case « tout sélectionner » : cochée, décochée, ou `null` quand une
  /// partie de la page l'est.
  final bool? pageState;

  /// Faux quand la page n'a rien à cocher (que des brouillons).
  final bool pageEnabled;
  final VoidCallback onTogglePage;

  const FeCheck({
    required this.isSelected,
    required this.onToggle,
    required this.pageState,
    required this.pageEnabled,
    required this.onTogglePage,
  });
}

/// Bloc E en colonnes. Large : case · Matricule · Élève · classe · Tuteur ·
/// Dossier · frais · Actions, Classe et Frais séparés dès
/// [AppBreakpoints.feTableSplitMin]. Resserré (600-975 de page) : élève,
/// dossier et frais, actions. Toute la ligne ouvre le dossier (I7) ; la
/// ligne [lit] s'éclaire au retour.
class FirstEnrollmentTable extends StatelessWidget {
  final List<FirstEnrollmentRow> rows;
  final bool compact;
  final bool seesFees;
  final DateTime today;
  final FeCheck? check;
  final FeRowCallbacks callbacks;
  final Set<String> lit;

  /// Les lignes arrivent en cascade (§6) ; une autre question (page, liste,
  /// tri, critère) la rejoue, une relecture non.
  final Object? replayKey;

  const FirstEnrollmentTable({
    super.key,
    required this.rows,
    required this.compact,
    required this.seesFees,
    required this.today,
    required this.check,
    required this.callbacks,
    this.lit = const {},
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) {
        final split =
            !compact && box.maxWidth >= AppBreakpoints.feTableSplitMin;
        final check = this.check;
        final widths = <double?>[
          if (check != null) AppDimensions.feColCheck,
          if (!compact) AppDimensions.feColMatricule,
          null,
          if (split) AppDimensions.feColClassroom,
          if (!compact) AppDimensions.feColGuardian,
          AppDimensions.feColDossier,
          if (split && seesFees) AppDimensions.feColFees,
          AppDimensions.feColActions,
        ];
        final headers = [
          if (check != null) '',
          if (!compact) l10n.feColMatricule,
          compact
              ? l10n.feColStudentFull
              : split
              ? l10n.feColStudent
              : l10n.feColStudentClass,
          if (split) l10n.feColClassroom,
          if (!compact) l10n.feColGuardian,
          split || !seesFees ? l10n.feColDossier : l10n.feColDossierFees,
          if (split && seesFees) l10n.feColFees,
          l10n.feColActions,
        ];
        return EteeloColumnTable(
          tone: ListingTones.tableLight,
          minWidth: compact
              ? AppDimensions.feTableCompactMinWidth
              : AppDimensions.feTableMinWidth,
          widths: widths,
          headers: headers,
          endAligned: {headers.length - 1},
          headerWidgets: {
            if (check != null)
              0: Checkbox(
                tristate: true,
                value: check.pageState,
                semanticLabel: l10n.feSelectPage,
                onChanged: check.pageEnabled
                    ? (_) => check.onTogglePage()
                    : null,
              ),
          },
          rowCount: rows.length,
          row: (context, i) => ResultsCascade(
            index: i,
            replayKey: replayKey,
            child: _row(context, rows[i], split: split, widths: widths),
          ),
        );
      },
    );
  }

  EteeloColumnTableRow _row(
    BuildContext context,
    FirstEnrollmentRow row, {
    required bool split,
    required List<double?> widths,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final check = this.check;
    final classroom = FirstEnrollmentRowText.classroom(row, l10n);
    final meta = FirstEnrollmentRowText.meta(
      row,
      today,
      l10n,
      classroom: split || compact ? null : classroom,
    );
    final identity = FeIdentity(row: row, meta: meta);
    return EteeloColumnTableRow(
      // Survol de la maquette : la ligne prend la teinte pêche, l'œil se
      // remplit (FeRowActions).
      hoverBackground: DashboardTones.teinte(AppColors.insOcre, _litPercent),
      // Un brouillon ne se reprend qu'avec le droit d'inscrire (U7).
      onTap: row.isDraft && !callbacks.canResume
          ? null
          : () => callbacks.onOpen(row),
      background: lit.contains(row.enrollmentId)
          ? DashboardTones.teinte(AppColors.insOcre, _litPercent)
          : check != null && check.isSelected(row)
          ? DashboardTones.teinte(AppColors.bleuArdoise, feSoftPercent ~/ 2)
          : null,
      accent: check != null && check.isSelected(row)
          ? AppColors.bleuProfond
          : null,
      widths: widths,
      cells: [
        if (check != null)
          row.isSelectable
              ? Checkbox(
                  value: check.isSelected(row),
                  semanticLabel: l10n.feSelectRow(row.lastName),
                  onChanged: (_) => check.onToggle(row),
                )
              : const SizedBox.shrink(),
        if (!compact)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FeMatricule(row: row),
          ),
        if (compact)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              identity,
              const SizedBox(height: AppSpacing.xs),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppDimensions.feAvatar + AppSpacing.sm,
                ),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (row.displayMatricule != null) FeMatricule(row: row),
                    Text(classroom, style: AppTypography.bodySmall),
                  ],
                ),
              ),
            ],
          )
        else
          identity,
        if (split) Text(classroom, maxLines: 2),
        if (!compact) FeGuardian(row: row),
        FeDossierCell(
          row: row,
          today: today,
          withGuardian: compact,
          withFees: seesFees && !split,
        ),
        if (split && seesFees) FeFees(row: row),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FeRowActions(row: row, callbacks: callbacks),
        ),
      ],
    );
  }
}
