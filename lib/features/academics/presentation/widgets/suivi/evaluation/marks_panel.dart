import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/note_eleve.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/saisie_draft_controller.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/eval/note_commentaire_button.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/eval/saisie_focus.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/mark_cells.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une façon de saisir : toute la classe, ou un élève à la fois.
enum MarksMode { list, one }

/// La saisie des notes de la classe.
class MarksPanel extends StatefulWidget {
  final List<NoteEleve> students;
  final SaisieDraftController draft;

  /// « Notes publiées le 18/05/2026 », sinon l'effectif.
  final String subtitle;

  /// Faux : épreuve à venir, enregistrement en cours, compte en lecture.
  final bool enabled;
  final ValueChanged<NoteEleve>? onComment;

  const MarksPanel({
    super.key,
    required this.students,
    required this.draft,
    required this.subtitle,
    required this.enabled,
    required this.onComment,
  });

  @override
  State<MarksPanel> createState() => _MarksPanelState();
}

class _MarksPanelState extends State<MarksPanel> {
  MarksMode _mode = MarksMode.list;
  final Map<String, FocusNode> _nodes = {};

  FocusNode _nodeOf(int i) => _nodes.putIfAbsent(
    widget.students[i].studentId,
    () => FocusNode(debugLabel: 'note'),
  );

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _next(int i) => i + 1 < widget.students.length
      ? _nodeOf(i + 1).requestFocus()
      : _nodeOf(i).unfocus();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsPanel(
      icon: Icons.edit_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.crsEdMarksTitle,
      subtitle: widget.subtitle,
      action: SizedBox(
        width: AppDimensions.crsModeSwitch,
        child: SegmentedTabFilter<MarksMode>(
          semanticsLabel: l10n.crsEdModeSemantics,
          selected: _mode,
          onSelected: (mode) => setState(() => _mode = mode),
          expand: true,
          options: [
            SegmentedTabOption(
              label: l10n.crsEdModeList,
              value: MarksMode.list,
            ),
            SegmentedTabOption(label: l10n.crsEdModeOne, value: MarksMode.one),
          ],
        ),
      ),
      child: _mode == MarksMode.one
          ? SaisieFocus(
              students: widget.students,
              draft: widget.draft,
              inputsEnabled: widget.enabled,
            )
          : _table(context, l10n),
    );
  }

  Widget _table(BuildContext context, AppLocalizations l10n) => SuiviTable(
    minWidth: AppDimensions.crsMarksTableMin,
    widths: const [
      AppDimensions.crsColNumber,
      null,
      AppDimensions.crsColMark,
      AppDimensions.crsColAbsence,
      AppDimensions.crsColComment,
    ],
    headers: [
      l10n.crsEdColNumber,
      l10n.crsEdColStudent,
      l10n.crsEdColMark(SuiviLabels.points(context, widget.draft.maxPoints)),
      l10n.crsEdColAbsence,
      '',
    ],
    count: widget.students.length,
    onOpen: (i) {
      if (widget.enabled) _nodeOf(i).requestFocus();
    },
    cells: (context, i) => [
      Text('${i + 1}', style: AppTypography.bodyMedium),
      MarkStudent(draft: widget.draft, student: widget.students[i]),
      _field(i),
      _absence(i),
      _comment(i),
    ],
    card: (context, i) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        MarkStudent(draft: widget.draft, student: widget.students[i]),
        Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(child: _field(i)),
            _absence(i, compact: true),
            _comment(i),
          ],
        ),
      ],
    ),
  );

  Widget _field(int i) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
    child: MarkField(
      key: ValueKey(widget.students[i].studentId),
      draft: widget.draft,
      student: widget.students[i],
      focusNode: _nodeOf(i),
      enabled: widget.enabled,
      onNext: () => _next(i),
    ),
  );

  Widget _absence(int i, {bool compact = false}) => AbsenceChoice(
    draft: widget.draft,
    studentId: widget.students[i].studentId,
    enabled: widget.enabled,
    compact: compact,
  );

  Widget _comment(int i) {
    final onComment = widget.onComment;
    return onComment == null
        ? const SizedBox.shrink()
        : NoteCommentaireButton(
            student: widget.students[i],
            enabled: widget.enabled,
            onPressed: () => onComment(widget.students[i]),
          );
  }
}
