import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où en sont ses cours dans le programme.
class SheetCoursesPanel extends StatelessWidget {
  final List<SheetCourse> courses;

  const SheetCoursesPanel(this.courses, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classes = {for (final c in courses) c.className}.toList();
    return ResultsPanel(
      icon: Icons.layers_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.tjnCoursesTitle,
      subtitle: l10n.tjnCoursesHint,
      child: LayoutBuilder(
        builder: (context, box) {
          final columns =
              box.maxWidth >=
                  MediaQuery.textScalerOf(
                    context,
                  ).scale(AppDimensions.tjnRowMin)
              ? 2
              : 1;
          final width =
              (box.maxWidth - AppSpacing.xl * (columns - 1)) / columns;
          return Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.lg,
            children: [
              for (final c in courses)
                SizedBox(
                  width: width.floorToDouble(),
                  child: SuiviLead(
                    tile: CoursClassTile(
                      className: c.className,
                      toneIndex: classes.indexOf(c.className),
                    ),
                    title: c.subject,
                    subtitle: c.className,
                    pills: c.progress.idle || c.progress.seen == null
                        ? Text(l10n.opgIdleLong, style: AppTypography.bodySmall)
                        : ClassProgressGauge(c.progress),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
