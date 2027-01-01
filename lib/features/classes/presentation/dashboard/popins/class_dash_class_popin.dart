import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_class_foot.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_class_summary.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_exit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_student_tile.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_search.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fenêtre d'une classe. [rows] : les classes dans l'ordre du tableau
/// filtré, que suivent « précédente » et « suivante ».
class ClassDashClassPopin extends StatefulWidget {
  final List<ClassDashRow> rows;
  final int initialIndex;

  /// Ouvre sur les inactifs (venu de la fenêtre des inactifs).
  final bool onInactives;

  /// Le droit d'ouvrir un dossier.
  final bool canOpenDossier;

  /// Les liens vers les deux autres onglets : l'année en cours seulement, et
  /// le droit de les ouvrir.
  final bool canNavigate;

  const ClassDashClassPopin({
    super.key,
    required this.rows,
    required this.initialIndex,
    required this.canOpenDossier,
    required this.canNavigate,
    this.onInactives = false,
  });

  static Future<ClassDashExit?> show(
    BuildContext context,
    ClassDashClassPopin popin,
  ) => showKubaPopin<ClassDashExit>(context, popin);

  @override
  State<ClassDashClassPopin> createState() => _ClassDashClassPopinState();
}

class _ClassDashClassPopinState extends State<ClassDashClassPopin> {
  late int _index = widget.initialIndex;
  late bool _inactives = widget.onInactives;
  String _search = '';

  ClassDashRow get _row => widget.rows[_index];

  void _step(int by) => setState(() {
    _index = (_index + by).clamp(0, widget.rows.length - 1);
    _inactives = false;
    _search = '';
  });

  void _leave(ClassDashExit exit) => Navigator.of(context).pop(exit);

  List<BoardStudent> get _students => [
    for (final s
        in _inactives ? _row.classroom.suspended : _row.classroom.active)
      if (SearchNormalizationHelper.containsAllWords([
        s.lastName,
        s.surname,
        s.firstName,
      ], _search))
        s,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      // Le niveau seul : le cycle est déjà sur son étiquette (Q8).
      overtitle: _row.level.name.toUpperCase(),
      title: _row.classroom.name,
      width: AppDimensions.clsDashClassPopin,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          ClassDashClassSummary(key: ValueKey(_row.id), row: _row),
          _controls(l10n),
          ClassDashStudentList(
            key: ValueKey((_row.id, _inactives)),
            students: _students,
            emptyLabel: _search.isNotEmpty
                ? l10n.clsDashNoStudentMatch
                : _inactives
                ? l10n.clsDashClassNoInactive
                : l10n.clsDashClassNoActive,
            tile: _tile,
          ),
        ],
      ),
      foot: ClassDashClassFoot(
        index: _index,
        count: widget.rows.length,
        onStep: _step,
        onDistribution: widget.canNavigate
            ? () => _leave(ClassDashToDistribution(_row))
            : null,
        onLists: widget.canNavigate
            ? () => _leave(ClassDashToLists(_row))
            : null,
      ),
    );
  }

  Widget _tile(BoardStudent student) {
    final enrollmentId = student.enrollmentId;
    return ClassDashStudentTile(
      student: student,
      onTap: widget.canOpenDossier && enrollmentId != null
          ? () => _leave(ClassDashToDossier(enrollmentId))
          : null,
      trailing: ClassDashGenderBadge(gender: student.gender),
    );
  }

  Widget _controls(AppLocalizations l10n) {
    final segments = ClassDashSegments<bool>(
      semanticLabel: l10n.clsDashStudents,
      selected: _inactives,
      colored: false,
      onSelected: (v) => setState(() => _inactives = v),
      segments: [
        ClassDashSegment(
          value: false,
          label: l10n.clsDashActivesShort,
          count: _row.load.total,
          tone: AppColors.financeInk,
        ),
        ClassDashSegment(
          value: true,
          label: l10n.clsDashInactives,
          count: _row.inactive,
          tone: AppColors.financeInk,
          dot: AppColors.warningInk,
        ),
      ],
    );
    final search = ClassDashSearch(
      query: _search,
      label: l10n.clsDashSearchStudent,
      hint: l10n.clsDashSearchStudent,
      onChanged: (text) => setState(() => _search = text),
    );
    if (classDashNarrow(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [segments, search],
      );
    }
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: segments,
          ),
        ),
        SizedBox(width: AppDimensions.clsDashStudentSearch, child: search),
      ],
    );
  }
}
