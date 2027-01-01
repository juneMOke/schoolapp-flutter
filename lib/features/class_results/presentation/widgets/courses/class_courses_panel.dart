import 'package:school_app_flutter/features/class_results/presentation/widgets/courses/class_course_row.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Où la 7e A est forte, où elle décroche » : une ligne par cours, qui se
/// déplie sur ses élèves. Le tri se fait ici ; l'ordre servi est celui du
/// bulletin.
class ClassCoursesPanel extends StatefulWidget {
  final ClassResults results;
  final ValueChanged<String> onStudent;

  const ClassCoursesPanel({
    super.key,
    required this.results,
    required this.onStudent,
  });

  @override
  State<ClassCoursesPanel> createState() => _ClassCoursesPanelState();
}

class _ClassCoursesPanelState extends State<ClassCoursesPanel> {
  bool _weakest = true;
  String? _open;

  /// Du plus faible au plus fort ; un cours sans note ferme la liste.
  List<ClassResultsCourse> get _courses {
    final served = widget.results.cours;
    if (!_weakest) return served;
    final order = [for (final (i, c) in served.indexed) (i, c)]
      ..sort((a, b) {
        final byAverage = (a.$2.moyenneClasse ?? double.infinity).compareTo(
          b.$2.moyenneClasse ?? double.infinity,
        );
        return byAverage != 0 ? byAverage : a.$1.compareTo(b.$1);
      });
    return [for (final (_, c) in order) c];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final segments = ResultsBoardSegments<bool>(
      value: _weakest,
      items: [(true, l10n.rcvWeakestFirst), (false, l10n.rcvReportOrder)],
      onChanged: (v) => setState(() => _weakest = v),
    );
    final narrow = ResultsHeroFrame.isNarrow(context);
    return ResultsBoardCard(
      large: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            large: true,
            icon: Icons.import_contacts_outlined,
            ink: AppColors.bleuArdoise,
            soft: AppColors.rdEye,
            title: l10n.rcvCoursesTitle(widget.results.entete.classe),
            subtitle: l10n.rcvCoursesText,
            action: narrow ? null : segments,
            below: narrow ? segments : null,
          ),
          for (final (i, c) in _courses.indexed) ...[
            if (i > 0) const SizedBox(height: AppDimensions.rcvCourseGap),
            ClassCourseRow(
              key: ValueKey(c.ligneBaremeId),
              course: c,
              results: widget.results,
              open: _open == c.ligneBaremeId,
              onToggle: () => setState(
                () => _open = _open == c.ligneBaremeId ? null : c.ligneBaremeId,
              ),
              onStudent: widget.onStudent,
            ),
          ],
        ],
      ),
    );
  }
}
