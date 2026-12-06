import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_note_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_static_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les largeurs fixes d'une ligne de la fiche ; l'élève et la barre se
/// partagent le reste.
class CoteCourseRowWidths {
  final double input;
  final double result;
  final double status;
  final double height;

  const CoteCourseRowWidths._(
    this.input,
    this.result,
    this.status,
    this.height,
  );

  factory CoteCourseRowWidths.of(CoteCourseUnit unit, double scale) =>
      CoteCourseRowWidths._(
        AppDimensions.coteCourseInput * scale,
        AppDimensions.coteCourseResult * scale,
        AppDimensions.coteCourseStatus * scale,
        AppDimensions.coteCourseRow * scale,
      );
}

const _studentFlex = 3;
const _barFlex = 2;

/// L'en-tête de la fiche, sur la terre cuite des tables de résultats.
class CoteCourseHeaderRow extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCourseUnit unit;
  final CoteCourseRowWidths widths;

  const CoteCourseHeaderRow({
    super.key,
    required this.state,
    required this.unit,
    required this.widths,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = ListingTones.table;
    final style = AppTypography.labelMedium.copyWith(
      color: tone.headerInk,
      fontWeight: FontWeight.w700,
    );
    final result = unit.result;
    // Mêmes marges et mêmes largeurs que les lignes : chaque titre tombe
    // au-dessus de sa colonne.
    return Container(
      color: tone.header,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            flex: _studentFlex,
            child: Text(l10n.coteCourseColStudent, style: style),
          ),
          for (final column in unit.inputs)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.sm),
              child: SizedBox(
                width: widths.input - AppSpacing.sm,
                child: Tooltip(
                  message: CoteLabels.columnLong(l10n, state.classe, column),
                  child: Text(
                    CoteLabels.courseColumn(l10n, state.classe, column),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
              ),
            ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: _barFlex,
            child: result == null
                ? const SizedBox.shrink()
                : Text.rich(
                    TextSpan(
                      text: l10n.coteCourseColResult,
                      children: [
                        TextSpan(
                          text: ' · ${l10n.coteCourseResultHint}',
                          style: style.copyWith(
                            color: tone.headerInkSorted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
          ),
          SizedBox(
            width: widths.status,
            child: Text(
              l10n.coteCourseColStatus,
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

/// Une ligne : l'élève, ses notes, la note qui le résume avec sa barre (le
/// trait marque la moitié des points), et où il en est.
class CoteCourseRowView extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteCourseUnit unit;
  final CoteEleve eleve;
  final CoteCourseEntry row;
  final CoteCourseFocus focus;
  final CoteCourseRowWidths widths;
  final bool zebra;

  const CoteCourseRowView({
    super.key,
    required this.state,
    required this.cours,
    required this.unit,
    required this.eleve,
    required this.row,
    required this.focus,
    required this.widths,
    required this.zebra,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = ListingTones.table;
    final centis = row.centis;
    final ink = centis == null
        ? AppColors.textMuted
        : coteScoreInk(centis, row.maxCentis) ?? AppColors.textPrimary;
    return Container(
      height: widths.height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: zebra ? tone.zebra : AppColors.surfaceRaised,
        border: Border(bottom: BorderSide(color: tone.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: _studentFlex,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eleve.lastName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLarge,
                ),
                Text(
                  [
                    eleve.middleName,
                    eleve.firstName,
                  ].where((p) => p != null && p.trim().isNotEmpty).join(' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          for (final column in unit.inputs)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.sm),
              child: SizedBox(
                width: widths.input - AppSpacing.sm,
                child: _input(l10n, column),
              ),
            ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: _barFlex,
            child: Row(
              children: [
                SizedBox(
                  width: widths.result,
                  child: Text(
                    centis == null ? '—' : formatCentis(centis),
                    style: AppTypography.labelLarge.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                      decoration: centis == null
                          ? null
                          : coteScoreMark(centis, row.maxCentis),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: CoteCourseBar(row: row)),
              ],
            ),
          ),
          SizedBox(
            width: widths.status,
            child: Text(
              _statusLabel(l10n),
              textAlign: TextAlign.end,
              style: AppTypography.labelMedium.copyWith(color: _statusInk),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(AppLocalizations l10n, CoteColumn column) {
    final height = widths.height - 2 * AppSpacing.sm;
    if (!column.appliesTo(cours)) {
      return CoteStaticCell(
        text: '—',
        height: height,
        background: Colors.transparent,
        ink: AppColors.textMuted,
        tooltip: l10n.coteCourseNotApplicable,
      );
    }
    if (!CoteFocusRegistry.isEditable(cours, column)) {
      final value = state.cells
          .cell(eleve.studentId, cours.coursId, column.id)
          ?.displayedValue;
      return CoteStaticCell(
        text: value == null ? '—' : formatCote(value),
        height: height,
        tooltip: l10n.coteCellLocked,
      );
    }
    return CoteNoteCell(
      key: ValueKey('${eleve.studentId}|${cours.coursId}|${column.id}'),
      cours: cours,
      column: column,
      registry: focus.rowOf(eleve.studentId),
      height: height,
      columnLabel:
          '${CoteLabels.columnLong(l10n, state.classe, column)} · ${eleve.fullName}',
      enterMove: CoteMove.down,
    );
  }

  String _statusLabel(AppLocalizations l10n) => switch (row.status) {
    CoteRowStatus.complete => l10n.coteRowComplete,
    CoteRowStatus.partial => l10n.coteRowPartial,
    CoteRowStatus.empty => l10n.coteRowEmpty,
    CoteRowStatus.invalid => l10n.coteRowInvalid,
  };

  Color get _statusInk => switch (row.status) {
    CoteRowStatus.complete => AppColors.vertSavane,
    CoteRowStatus.partial => AppColors.warningInk,
    CoteRowStatus.empty => AppColors.textMuted,
    CoteRowStatus.invalid => AppColors.error,
  };
}
