import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/list/schools_table_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Beaucoup d'écoles : une ligne chacune. Le nom ouvre la fiche, « Entrer »
/// ouvre l'école.
class SchoolsTable extends StatelessWidget {
  final List<SchoolLook> schools;
  final SchoolsDashboard? dashboard;

  /// L'heure des chiffres, à l'heure de l'école.
  final DateTime asOf;
  final String? enteringId;
  final ValueChanged<String> onSheet;
  final ValueChanged<String>? onEnter;

  const SchoolsTable({
    super.key,
    required this.schools,
    required this.dashboard,
    required this.asOf,
    required this.enteringId,
    required this.onSheet,
    required this.onEnter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final figures = dashboard?.schools ?? const <SchoolFigures>[];
    // Une colonne qu'aucune école n'ouvre à ce compte ne paraît pas.
    final columns = SchoolsColumns(
      students: figures.any((s) => s.students?.count != null),
      recovery: figures.any((s) => s.recovery != null),
      usage: figures.any((s) => s.usage != null),
    );
    return DecoratedBox(
      decoration: ResultsPanel.decoration(),
      child: ClipRRect(
        borderRadius: AppRadius.brCard,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final narrow =
                constraints.maxWidth <
                (columns.width + schoolNameWidth) * scale;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!narrow) _head(l10n, columns, scale),
                for (final (index, look) in schools.indexed) ...[
                  if (index > 0 || !narrow)
                    const Divider(height: 1, color: AppColors.border),
                  SchoolsTableRow(
                    look: look,
                    figures: dashboard?.byId(look.school.id),
                    columns: columns,
                    asOf: asOf,
                    scale: scale,
                    narrow: narrow,
                    isEntering: enteringId == look.school.id,
                    onSheet: () => onSheet(look.school.id),
                    onEnter: onEnter == null
                        ? null
                        : () => onEnter!(look.school.id),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, SchoolsColumns columns, double scale) {
    Widget title(String text, double width, {bool end = false}) => SizedBox(
      width: width * scale,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: _headStyle,
      ),
    );
    return ExcludeSemantics(
      child: Container(
        color: AppColors.finCollectNextWash,
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
        child: Row(
          children: [
            Expanded(child: Text(l10n.msColSchool, style: _headStyle)),
            if (columns.students) title(l10n.msStudents, 70, end: true),
            if (columns.recovery)
              title(l10n.msRecovered, schoolRecoveryWidth, end: true),
            if (columns.usage) ...[
              const SizedBox(width: AppSpacing.lg),
              title(l10n.msLastEntry, 130),
            ],
            const SizedBox(width: AppSpacing.lg),
            title(l10n.msColTodoShort, 96),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(width: 104 * scale),
          ],
        ),
      ),
    );
  }

  static final _headStyle = AppTextStyles.caption.copyWith(
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.finCollectNextInk,
  );
}
