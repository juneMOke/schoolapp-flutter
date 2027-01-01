import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';

/// Une ligne par leçon ou objectif, une colonne par classe. Étroit, les noms
/// et les cases se resserrent ; trop de classes, le tableau défile et la
/// première colonne reste.
class ChapterGrid extends StatelessWidget {
  final String lead;
  final List<ProgrammeClass> classes;
  final List<String> rows;
  final Widget Function(
    BuildContext context,
    int row,
    ProgrammeClass classroom, {
    required bool compact,
  })
  cell;

  const ChapterGrid({
    super.key,
    required this.lead,
    required this.classes,
    required this.rows,
    required this.cell,
  });

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.xs,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      double needed(double cell) =>
          (AppDimensions.crsChLeadMin + classes.length * cell) * scale +
          _padding.horizontal;
      final compact =
          box.maxWidth <
          needed(AppDimensions.crsChCell) + AppDimensions.crsChLeadMin * scale;
      final width =
          (compact ? AppDimensions.crsChCellCompact : AppDimensions.crsChCell) *
          scale;
      final widths = <double?>[null, for (final _ in classes) width];
      return EteeloColumnTable(
        minWidth: needed(
          compact ? AppDimensions.crsChCellCompact : AppDimensions.crsChCell,
        ),
        frozenFirstColumn: true,
        raised: true,
        tone: kCoursTableTone,
        headerPadding: const EdgeInsets.all(AppSpacing.md),
        widths: widths,
        headers: [lead, for (final c in classes) c.name],
        headerWidgets: {
          for (final (i, c) in classes.indexed)
            i + 1: Center(
              child: Text(
                compact ? ClassroomIdentity.inText(c.name) : c.name,
                textAlign: TextAlign.center,
                style: AppTypography.labelMedium.copyWith(
                  color: kCoursTableTone.headerInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        },
        rowCount: rows.length,
        row: (context, i) => EteeloColumnTableRow(
          widths: widths,
          padding: _padding,
          cells: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(
                rows[i],
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            for (final c in classes)
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                child: Center(child: cell(context, i, c, compact: compact)),
              ),
          ],
        ),
      );
    },
  );
}
