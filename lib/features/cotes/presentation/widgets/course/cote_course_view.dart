import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_checks.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_list.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La saisie par cours : on recopie la fiche de l'enseignant élève après élève.
/// Les chiffres du cours suivent la frappe.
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

  /// Téléphone : un élève à la fois, et lequel.
  bool _oneByOne = true;
  String? _studentId;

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
      '${cours.arrete}',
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
    _studentId = null;
    return _focus = CoteCourseFocus(
      cours: cours,
      students: students,
      columns: unit.inputs,
    )..onStudent = _showStudent;
  }

  void _showStudent(String studentId) {
    if (mounted && studentId != _studentId) {
      setState(() => _studentId = studentId);
    }
  }

  void _select(String coursId) {
    widget.onPlaceChanged?.call();
    widget.selection.coursId = coursId;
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
        final step = state.stepBoard.resolve(widget.selection.unitId);
        if (step == null) {
          return Text(
            l10n.coteCourseNoUnit,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          );
        }
        final unit = step.unit;
        final stepName = CoteStepLabels.long(l10n, state.classe, step);
        final students = state.eleves.length;
        final units = CoteCourseUnit.of(state.year);
        final sheets = {
          for (final c in state.cours)
            if (unit.inputsOf(c).isNotEmpty)
              c.coursId: (
                summary: CoteCourseSummary.of(
                  eleves: state.eleves,
                  cours: c,
                  unit: unit,
                  cells: state.cells,
                ),
                checks: CoteCourseChecks(
                  cours: c,
                  unit: unit,
                  cells: state.cells,
                  units: units,
                ),
              ),
        };
        final items = [
          for (final c in state.cours)
            if (sheets[c.coursId] case final sheet?)
              CoteCourseItem(
                cours: c,
                done: sheet.summary.complete,
                invalid: sheet.summary.invalid,
                alerts: sheet.checks.alerts(sheet.summary),
                max: unit.head.maxFor(c),
              ),
        ];
        if (items.isEmpty || state.eleves.isEmpty) {
          return const SizedBox.shrink();
        }
        final domains = CoteCourseDomain.of(state.classe, items);
        // L'ordre du bulletin : celui des domaines.
        final ordered = [for (final d in domains) ...d.items];
        final CoteCourseItem current =
            ordered
                .where((i) => i.cours.coursId == widget.selection.coursId)
                .firstOrNull ??
            ordered.where((i) => !i.completeFor(students)).firstOrNull ??
            ordered.first;
        final cours = current.cours;
        final at = ordered.indexOf(current);
        // Le prochain cours incomplet, dans l'ordre du bulletin (S13).
        final next = [
          ...ordered.skip(at + 1),
          ...ordered.take(at),
        ].where((i) => !i.completeFor(students)).firstOrNull?.cours;
        final sheet = sheets[cours.coursId]!;
        final data = CoteCourseSheetData(
          state: state,
          cours: cours,
          unit: unit,
          stepName: stepName,
          summary: sheet.summary,
          checks: sheet.checks,
          focus: _focusFor(cours, unit, state.eleves),
        );
        // L'élève montré reste le même pendant la frappe : il se choisit à
        // l'ouverture de la fiche, sur la première case à remplir.
        final student = _studentId ??=
            (data.firstToFill ?? state.eleves.first).studentId;
        return CoteCourseLayout(
          list: CoteCourseList(
            domains: domains,
            students: students,
            selectedId: cours.coursId,
            replayKey: unit.id,
            onSelected: _select,
          ),
          strip: CoteCourseStrip(
            domains: domains,
            students: students,
            selectedId: cours.coursId,
            onSelected: _select,
          ),
          sheet: (layout) => CoteCourseSheet(
            data: data,
            layout: layout,
            next: next,
            onGoNext: () {
              if (next != null) _select(next.coursId);
            },
            oneByOne: _oneByOne,
            onOneByOne: (value) => setState(() => _oneByOne = value),
            studentId: student,
            onStudent: _showStudent,
          ),
        );
      },
    );
  }
}
