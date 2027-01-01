import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_context.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fond d'une bande, posé par chacune des trois zones : la teinte du
/// domaine, plus pâle pour une branche.
class CoteRubriqueStrip extends StatelessWidget {
  final CoteRubriqueRow row;
  final CoteGridContext grid;
  final Widget? child;

  const CoteRubriqueStrip({
    super.key,
    required this.row,
    required this.grid,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: grid.heights.of(row),
      decoration: BoxDecoration(
        color: row.isDomain ? row.tone.soft : row.tone.wash,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: child,
    );
  }
}

/// Les cibles qui replient les rubriques, à placer dans la pile de la grille.
/// À la souris, la bande entière ; au doigt, 48 dp sur la colonne des cours,
/// en débordant sur le nom du cours suivant, qui ne répond à aucun appui.
List<Widget> coteRubriqueTargets(BuildContext context, CoteGridContext grid) {
  final targets = <Widget>[];
  final mouse = isMousePlatform(context);
  var top = grid.rowsTop;
  for (final row in grid.rows) {
    final height = grid.heights.of(row);
    if (row is CoteRubriqueRow) {
      targets.add(
        Positioned(
          key: ValueKey(row.id),
          top: top,
          left: 0,
          right: mouse ? 0 : null,
          width: mouse ? null : grid.metrics.courseWidth,
          height: pointerTarget(context, height),
          child: _RubriqueTarget(row: row, grid: grid, bandHeight: height),
        ),
      );
    }
    top += height;
  }
  return targets;
}

/// Le nom d'une rubrique, qu'un appui replie ou déplie. Il reste hors de Tab :
/// passer d'une note à l'autre ne doit pas s'y arrêter.
class _RubriqueTarget extends StatefulWidget {
  final CoteRubriqueRow row;
  final CoteGridContext grid;
  final double bandHeight;

  const _RubriqueTarget({
    required this.row,
    required this.grid,
    required this.bandHeight,
  });

  @override
  State<_RubriqueTarget> createState() => _RubriqueTargetState();
}

class _RubriqueTargetState extends State<_RubriqueTarget> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final row = widget.row;
    final grid = widget.grid;
    void toggle() => grid.onToggleRubrique(row.rubrique.id);
    return ExcludeFocusTraversal(
      // excludeSemantics retire l'action de l'InkWell : le Semantics la
      // reporte, sinon le lecteur d'écran annonce un bouton inerte.
      child: Semantics(
        button: true,
        onTap: toggle,
        expanded: !row.collapsed,
        label: row.rubrique.label,
        hint: row.collapsed
            ? l10n.coteRubriqueExpand
            : l10n.coteRubriqueCollapse,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: toggle,
            onHover: (value) => setState(() => _hovered = value),
            hoverColor: AppColors.stateHover,
            // Au doigt, la cible déborde de la bande : pas d'encre qui
            // peindrait la ligne d'en dessous.
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: grid.metrics.courseWidth,
                height: widget.bandHeight,
                child: _label(l10n, row, grid),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(AppLocalizations l10n, CoteRubriqueRow row, CoteGridContext g) {
    final style = AppTypography.coteGridBand.copyWith(color: row.tone.ink);
    return Padding(
      padding: EdgeInsets.only(
        left: AppDimensions.coteGridEdge + row.depth * AppSpacing.md,
        right: AppSpacing.sm,
      ),
      child: Row(
        children: [
          _Mark(row: row, open: _hovered && !row.collapsed),
          const SizedBox(width: AppDimensions.coteBandDotGap),
          Expanded(
            child: EteeloOverflowText(
              (row.rubrique.label ?? '').toUpperCase(),
              style: style,
            ),
          ),
          if (row.collapsed) _HiddenAlert(row: row, grid: g),
        ],
      ),
    );
  }
}

/// La puce du domaine. Repliée, ou sous la souris, elle devient la flèche qui
/// dit ce que fait l'appui — sans pousser le nom.
class _Mark extends StatelessWidget {
  final CoteRubriqueRow row;
  final bool open;

  const _Mark({required this.row, required this.open});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppDimensions.coteBandDot,
      child: OverflowBox(
        maxWidth: AppDimensions.coteChevron,
        maxHeight: AppDimensions.coteChevron,
        child: row.collapsed || open
            ? AnimatedRotation(
                turns: row.collapsed ? -0.25 : 0,
                duration: AppMotion.fast,
                curve: AppMotion.outCurve,
                child: Icon(
                  Icons.expand_more_rounded,
                  size: AppDimensions.coteChevron,
                  color: row.tone.ink,
                ),
              )
            : Container(
                width: AppDimensions.coteBandDot,
                height: AppDimensions.coteBandDot,
                decoration: BoxDecoration(
                  color: row.isDomain ? row.tone.ink : row.tone.mark,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }
}

/// Une rubrique repliée ne cache pas une cote à corriger ni une cote refusée.
class _HiddenAlert extends StatelessWidget {
  final CoteRubriqueRow row;
  final CoteGridContext grid;

  const _HiddenAlert({required this.row, required this.grid});

  bool _hasAlert(CoteSaisieState state) {
    if (state is! CoteSaisieReady) return false;
    for (final cours in row.rubrique.allCours) {
      for (final column in grid.columns) {
        final cell = state.cells.cell(grid.studentId, cours.coursId, column.id);
        if (cell != null && (cell.isInvalid || cell.isRejected)) return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CoteSaisieBloc, CoteSaisieState, bool>(
      selector: _hasAlert,
      builder: (context, alert) => alert
          ? Icon(
              Icons.error_rounded,
              size: AppDimensions.coteChevron,
              color: AppColors.error,
              semanticLabel: AppLocalizations.of(context)!.coteRubriqueAlert,
            )
          : const SizedBox.shrink(),
    );
  }
}
