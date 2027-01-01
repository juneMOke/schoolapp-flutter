import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_inputs.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_row_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_statut_buttons.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les largeurs fixes d'une ligne de la grille ; l'élève prend le reste.
class CoteCourseRowWidths {
  final double number;
  final double input;
  final double result;
  final double statuts;
  final double state;

  /// La colonne « Rappel P2 » (grand écran) ; 0 : le rappel suit le prénom.
  final double reminder;
  final double stickyHeight;

  const CoteCourseRowWidths._({
    required this.number,
    required this.input,
    required this.result,
    required this.statuts,
    required this.state,
    required this.reminder,
    required this.stickyHeight,
  });

  factory CoteCourseRowWidths.of(
    BuildContext context, {
    required CoteCourseSheetData data,
    required double width,
    required bool reminder,
  }) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    CoteCourseRowWidths withState(double state) => CoteCourseRowWidths._(
      number: AppDimensions.coteCourseNumber * scale,
      input: AppDimensions.coteCourseCellWidth * scale,
      result: AppDimensions.coteCourseResult * scale,
      statuts: AppDimensions.coteCourseStatuts * scale,
      state: state * scale,
      reminder: reminder ? AppDimensions.coteCourseReminder * scale : 0,
      stickyHeight: AppDimensions.coteBarHeight * scale,
    );
    // Avec deux notes par étape, l'état large pousserait la grille hors cadre.
    final wide = withState(AppDimensions.coteCourseStateWide);
    return width >= AppDimensions.coteCourseStateWideMin * scale &&
            wide.minWidth(data) <= width
        ? wide
        : withState(AppDimensions.coteCourseStatus);
  }

  /// En deçà, la grille défile de côté.
  double minWidth(CoteCourseSheetData data) =>
      number +
      AppDimensions.coteCourseStudentMin +
      reminder +
      input * data.inputs.length +
      (data.unit.result == null ? 0 : result) +
      (data.locked ? 0 : statuts) +
      state;
}

/// L'en-tête terre cuite : #, Élève, « P3 · sur 20 », Absent · Disp., État.
class CoteCourseHeaderRow extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteCourseRowWidths widths;

  const CoteCourseHeaderRow({
    super.key,
    required this.data,
    required this.widths,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget cell(String text, {double? width, TextAlign? align}) => SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: align,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final reminder = data.reminderHeader(l10n);
    return ColoredBox(
      color: AppColors.terreCuite,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.coteCourseHeader,
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
              child: cell('#', width: widths.number - AppSpacing.md),
            ),
            Expanded(child: cell(l10n.coteCourseColStudent)),
            if (widths.reminder > 0)
              cell(
                reminder == null ? '' : l10n.coteCourseColReminder(reminder),
                width: widths.reminder,
              ),
            for (final column in data.inputs)
              Tooltip(
                message: CoteLabels.columnLong(l10n, data.state.classe, column),
                child: cell(
                  l10n.coteCourseColNote(
                    data.inputs.length > 1
                        ? CoteLabels.courseColumn(
                            l10n,
                            data.state.classe,
                            column,
                          )
                        : CoteLabels.columnShort(
                            l10n,
                            data.state.classe.decoupage,
                            column,
                          ),
                    column.maxFor(data.cours),
                  ),
                  width: widths.input,
                  align: TextAlign.center,
                ),
              ),
            if (data.unit.result != null)
              cell(
                l10n.coteCourseColResult,
                width: widths.result,
                align: TextAlign.center,
              ),
            if (!data.locked)
              cell(l10n.coteCourseColStatuts, width: widths.statuts),
            cell(l10n.coteCourseColStatus, width: widths.state),
          ],
        ),
      ),
    );
  }
}

/// Une ligne de la grille (R6). Celle où l'on tape est éclairée, avec un filet.
class CoteCourseRowView extends StatefulWidget {
  final CoteCourseSheetData data;
  final CoteEleve eleve;
  final int number;
  final CoteCourseRowWidths widths;

  const CoteCourseRowView({
    super.key,
    required this.data,
    required this.eleve,
    required this.number,
    required this.widths,
  });

  @override
  State<CoteCourseRowView> createState() => _CoteCourseRowViewState();
}

class _CoteCourseRowViewState extends State<CoteCourseRowView> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = widget.data;
    final eleve = widget.eleve;
    final widths = widget.widths;
    final inColumn = widths.reminder > 0;
    final note = inColumn ? data.reminderNote(eleve) : null;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.fast,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.coteCourseRow,
          ),
          decoration: BoxDecoration(
            color: _focused
                ? AppColors.bleuArdoiseSoft
                : _hovered
                ? AppColors.coteGridZebra
                : AppColors.surfaceRaised,
            border: const Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
                child: Row(
                  children: [
                    SizedBox(
                      width: widths.number,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: AppSpacing.sm,
                        ),
                        child: Text(
                          '${widget.number}',
                          textAlign: TextAlign.end,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMutedAa,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    PersonAvatar(
                      firstName: eleve.firstName,
                      lastName: eleve.lastName,
                      personId: eleve.studentId,
                      size: AvatarSize.md,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: AppSpacing.sm,
                        ),
                        child: CoteStudentName(
                          eleve: eleve,
                          detail: inColumn ? null : data.reminder(l10n, eleve),
                        ),
                      ),
                    ),
                    if (inColumn)
                      SizedBox(
                        width: widths.reminder,
                        child: Text(
                          note ?? '—',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    for (final column in data.inputs)
                      SizedBox(
                        width: widths.input,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: AppSpacing.md,
                          ),
                          child: CoteCourseInput(
                            data: data,
                            column: column,
                            eleve: eleve,
                            stickyHeight: widths.stickyHeight,
                          ),
                        ),
                      ),
                    if (data.unit.result != null) _result(data, eleve),
                    if (!data.locked)
                      SizedBox(
                        width: widths.statuts,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: CoteStatutButtons(data: data, eleve: eleve),
                        ),
                      ),
                    SizedBox(
                      width: widths.state,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: AppSpacing.xs,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: CoteRowState(data: data, eleve: eleve),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_focused)
                const PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: AppDimensions.coteListActiveRule,
                  child: ColoredBox(color: AppColors.bleuArdoise),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result(CoteCourseSheetData data, CoteEleve eleve) {
    final row = data.row(eleve);
    final centis = row.centis;
    final ink = centis == null
        ? AppColors.textMutedAa
        : coteScoreInk(centis, row.maxCentis) ?? AppColors.textPrimary;
    return SizedBox(
      width: widget.widths.result,
      child: Text(
        centis == null ? '—' : formatCentis(centis),
        textAlign: TextAlign.center,
        style: AppTypography.labelLarge.copyWith(
          color: ink,
          decoration: coteScoreMark(centis, row.maxCentis),
          decorationColor: ink,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// « MBAYA NUMBI », puis « Emmanuel · P2 : 12/20 ».
class CoteStudentName extends StatelessWidget {
  final CoteEleve eleve;
  final String? detail;
  final TextStyle? style;

  const CoteStudentName({
    super.key,
    required this.eleve,
    this.detail,
    this.style,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        PersonNameFormat.family(
          lastName: eleve.lastName,
          surname: eleve.middleName,
        ),
        maxLines: style == null ? 1 : 2,
        overflow: TextOverflow.ellipsis,
        style:
            style ??
            AppTypography.labelLarge.copyWith(
              color: AppColors.bleuProfond,
              fontWeight: FontWeight.w600,
            ),
      ),
      Text(
        [PersonNameFormat.given(eleve.firstName), ?detail].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textMutedAa,
          fontWeight: FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}
