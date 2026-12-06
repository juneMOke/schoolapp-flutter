import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_pickers.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_sheet.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_units_bar.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_stats.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La saisie par cours : on choisit une étape, puis un cours, et l'on recopie
/// la fiche de l'enseignant élève après élève. Les chiffres du cours suivent
/// la frappe.
class CoteCourseView extends StatefulWidget {
  final CoteCourseSelection selection;

  /// Changer de cours ou d'étape : ce qui a été saisi part.
  final VoidCallback? onPlaceChanged;

  const CoteCourseView({
    super.key,
    required this.selection,
    this.onPlaceChanged,
  });

  @override
  State<CoteCourseView> createState() => _CoteCourseViewState();
}

class _CoteCourseViewState extends State<CoteCourseView> {
  CoteCourseFocus? _focus;
  String? _focusKey;

  @override
  void initState() {
    super.initState();
    widget.selection.addListener(_onSelection);
  }

  @override
  void didUpdateWidget(covariant CoteCourseView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selection == widget.selection) return;
    oldWidget.selection.removeListener(_onSelection);
    widget.selection.addListener(_onSelection);
  }

  @override
  void dispose() {
    widget.selection.removeListener(_onSelection);
    _focus?.dispose();
    super.dispose();
  }

  void _onSelection() {
    if (mounted) setState(() {});
  }

  /// Une fiche par cours, étape et liste d'élèves : le focus en dépend.
  CoteCourseFocus _focusFor(
    CoteCours cours,
    CoteCourseUnit unit,
    List<CoteEleve> eleves,
  ) {
    final current = _focus;
    final students = [for (final e in eleves) e.studentId];
    final key = [
      cours.coursId,
      unit.id,
      for (final c in unit.inputs) '${c.id}:${c.locked}',
      ...students,
    ].join('|');
    if (current != null && key == _focusKey) return current;
    _focusKey = key;
    // Libéré après ce cadre : les cases de l'ancienne fiche s'en détachent
    // d'abord.
    if (current != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => current.dispose());
    }
    return _focus = CoteCourseFocus(
      cours: cours,
      students: students,
      columns: unit.inputs,
    );
  }

  void _select({String? coursId, String? unitId}) {
    widget.onPlaceChanged?.call();
    if (unitId != null) widget.selection.unitId = unitId;
    if (coursId != null) widget.selection.coursId = coursId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<CoteSaisieBloc, CoteSaisieState>(
      buildWhen: (previous, current) =>
          current is CoteSaisieReady &&
          (previous is! CoteSaisieReady ||
              previous.cells != current.cells ||
              previous.year != current.year ||
              previous.eleves != current.eleves ||
              previous.cours != current.cours),
      builder: (context, state) {
        if (state is! CoteSaisieReady) return const SizedBox.shrink();
        final units = CoteCourseUnit.of(state.year);
        if (units.isEmpty) {
          return Text(
            l10n.coteCourseNoUnit,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          );
        }
        final progress = {
          for (final u in units)
            u.id: CoteCourseProgress.ofUnit(
              eleves: state.eleves,
              cours: state.cours,
              unit: u,
              cells: state.cells,
            ),
        };
        final unit =
            units.where((u) => u.id == widget.selection.unitId).firstOrNull ??
            units.where((u) => progress[u.id]! < 1).firstOrNull ??
            units.first;
        final students = state.eleves.length;
        final counts = <CoteCourseCount>[
          for (final c in state.cours)
            if (unit.inputsOf(c).isNotEmpty)
              (
                cours: c,
                done: CoteCourseProgress.completeOf(
                  eleves: state.eleves,
                  cours: c,
                  unit: unit,
                  cells: state.cells,
                ),
              ),
        ];
        if (counts.isEmpty) return const SizedBox.shrink();
        final current =
            counts
                .where((c) => c.cours.coursId == widget.selection.coursId)
                .firstOrNull ??
            counts.where((c) => c.done < students).firstOrNull ??
            counts.first;
        final cours = current.cours;
        final focus = _focusFor(cours, unit, state.eleves);
        final summary = CoteCourseSummary.of(
          eleves: state.eleves,
          cours: cours,
          unit: unit,
          cells: state.cells,
        );
        void nextCourse() {
          final i = counts.indexOf(current);
          _select(coursId: counts[(i + 1) % counts.length].cours.coursId);
        }

        final unitsBar = CoteUnitsBar(
          units: [
            for (final u in units)
              (
                id: u.id,
                label: CoteLabels.unitShort(l10n, state.classe, u.head),
                progress: progress[u.id]!,
              ),
          ],
          selectedId: unit.id,
          onSelected: (id) => _select(unitId: id),
        );
        final sheet = CoteCourseSheet(
          state: state,
          cours: cours,
          unit: unit,
          focus: focus,
          summary: summary,
          onNextEmpty: () => focus
              .firstEmpty(
                (sid, column) =>
                    state.cells
                        .cell(sid, cours.coursId, column.id)
                        ?.countedValue ==
                    null,
              )
              ?.requestFocus(),
          onNextCourse: nextCourse,
        );
        final stats = CoteCourseStats(
          summary: summary,
          students: students,
          showPartialNote: unit.result != null,
        );
        return CoteCourseLayout(
          unitsBar: unitsBar,
          rail: CoteCourseRail(
            counts: counts,
            students: students,
            selectedId: cours.coursId,
            onSelected: (id) => _select(coursId: id),
          ),
          select: CoteCourseSelect(
            counts: counts,
            students: students,
            selectedId: cours.coursId,
            onSelected: (id) => _select(coursId: id),
          ),
          sheet: sheet,
          stats: stats,
        );
      },
    );
  }
}
