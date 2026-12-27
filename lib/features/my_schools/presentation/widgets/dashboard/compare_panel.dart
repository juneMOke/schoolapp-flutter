import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/compare_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Comparer les écoles » : l'explication, la légende, les seuils du serveur,
/// et la grille.
class ComparePanel extends StatefulWidget {
  final SchoolsDashboard dashboard;
  final Map<String, SchoolLook> looks;
  final DateTime asOf;
  final CompareGroup? group;
  final CompareSort sort;
  final ValueChanged<CompareGroup?> onGroup;
  final ValueChanged<CompareSort> onSort;
  final ValueChanged<String> onSheet;
  final void Function(String schoolId, String landing)? onOpen;

  const ComparePanel({
    super.key,
    required this.dashboard,
    required this.looks,
    required this.asOf,
    required this.group,
    required this.sort,
    required this.onGroup,
    required this.onSort,
    required this.onSheet,
    required this.onOpen,
  });

  @override
  State<ComparePanel> createState() => _ComparePanelState();
}

class _ComparePanelState extends State<ComparePanel> {
  bool _thresholds = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grid = CompareGrid(
      dashboard: widget.dashboard,
      l10n: l10n,
      asOf: widget.asOf,
    );
    final groups = grid.groups;
    if (groups.isEmpty) return const SizedBox.shrink();
    // Un groupe de l'adresse que ce compte ne voit pas : toute la grille.
    final group = groups.contains(widget.group) ? widget.group : null;
    // « Élèves » n'a pas son onglet : une colonne ne fait pas une vue.
    final tabs = [
      for (final g in CompareGroup.values)
        if (g != CompareGroup.students && groups.contains(g)) g,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < MySchoolsDimensions.narrowMax;
        final segmented = tabs.length < 2
            ? null
            : ResultsSegmented<CompareGroup?>(
                value: group,
                proportional: true,
                options: [
                  (null, l10n.msThemeAll),
                  for (final g in tabs) (g, CompareGrid.groupTitle(g, l10n)),
                ],
                onChanged: widget.onGroup,
              );
        // Entre le téléphone et le poste, la bascule prendrait la place de
        // l'explication : elle passe dessous.
        final beside = constraints.maxWidth >= 1000;
        return ResultsPanel(
          icon: Icons.grid_view_outlined,
          tone: AppColors.bleuArdoise,
          toneSoft: AppColors.bleuArdoiseSoft,
          title: l10n.msCompareTitle,
          subtitle: l10n.msCompareLead,
          action: beside ? segmented : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!beside && segmented != null) ...[
                // Étroit, les onglets défilent : aucun ne s'abrège.
                Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: segmented,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              _legend(l10n),
              if (_thresholds) _thresholdLines(l10n),
              const SizedBox(height: AppSpacing.sm),
              CompareTable(
                grid: grid,
                looks: widget.looks,
                columns: grid.columns(group),
                sort: widget.sort,
                narrow: narrow,
                onSort: widget.onSort,
                onSheet: widget.onSheet,
                onOpen: widget.onOpen,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _legend(AppLocalizations l10n) => Wrap(
    spacing: 14,
    runSpacing: AppSpacing.xs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final (label, tone) in [
        (l10n.msLevelGood, SchoolTone.good),
        (l10n.msLevelWatch, SchoolTone.watch),
        (l10n.msLevelAlert, SchoolTone.alert),
        (l10n.msLevelNone, null),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: tone?.soft ?? AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: tone?.fill.withValues(alpha: 0.45) ?? AppColors.border,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.tight),
            Text(label, style: _small),
          ],
        ),
      TextButton(
        onPressed: () => setState(() => _thresholds = !_thresholds),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        ),
        child: Text(
          _thresholds ? l10n.msHideThresholds : l10n.msSeeThresholds,
          style: _small.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.bleuArdoise,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    ],
  );

  static final _small = AppTextStyles.body.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// Les seuils SERVIS : ceux qui ont coloré les cases, jamais une copie d'ici.
  Widget _thresholdLines(AppLocalizations l10n) {
    final names = {
      'recovery': l10n.msRecovered,
      'studentAttendance': l10n.msThresholdStudents,
      'staffPresence': l10n.msThresholdStaff,
      'grades': l10n.msColGrades,
      'success': l10n.msColSuccess,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(:key, value: name) in names.entries)
          if (widget.dashboard.thresholds[key] case final bounds?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                l10n.msThresholdLine(
                  name,
                  '${bounds.good.round()}',
                  '${bounds.alert.round()}',
                ),
                style: _small,
              ),
            ),
      ],
    );
  }
}
