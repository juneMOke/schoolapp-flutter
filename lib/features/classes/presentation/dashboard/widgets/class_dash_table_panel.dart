import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_class_cards.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_class_table.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_search.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_segments.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_sort_select.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_footer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Détail des classes » : filtre de cycle, recherche, tableau trié (cartes
/// à l'étroit), total et pages.
class ClassDashTablePanel extends StatelessWidget {
  final ClassDashFigures figures;
  final ClassDashQuestion question;
  final ValueChanged<String?> onCycle;
  final ValueChanged<String> onSearch;
  final ValueChanged<ClassDashSort> onSort;
  final ValueChanged<int> onPage;
  final ValueChanged<int> onSize;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashTablePanel({
    super.key,
    required this.figures,
    required this.question,
    required this.onCycle,
    required this.onSearch,
    required this.onSort,
    required this.onPage,
    required this.onSize,
    required this.onClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = classDashNarrow(context);
    final table = ClassDashTable.of(figures, question);
    final cycle = figures.cycle(question.cycleKey);
    // Une page au-delà de la fin (adresse, filtre, tirage) revient à la
    // dernière, dans l'adresse aussi.
    if (table.page != question.page) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onPage(table.page);
      });
    }
    return ResultsPanel(
      icon: Icons.format_list_bulleted,
      tone: AppColors.terreCuite,
      toneSoft: AppColors.terreCuiteSoft,
      title: l10n.clsDashDetailTitle,
      subtitle: narrow
          ? l10n.clsDashDetailHintCards(table.rows.length)
          : cycle == null
          ? l10n.clsDashDetailHint(table.rows.length)
          : l10n.clsDashDetailHintCycle(
              table.rows.length,
              ClassDashCycleStyle.nameOf(cycle.family, cycle.name, l10n),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _controls(l10n, narrow, cycle?.key),
          if (table.rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Text(
                l10n.clsDashNoMatch,
                textAlign: TextAlign.center,
                style: AppTypography.finance.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            )
          else ...[
            if (narrow)
              ClassDashClassCards(table: table, onClass: onClass)
            else
              ClassDashClassTable(
                table: table,
                largest: _largest,
                sort: question.sort,
                ascending: question.ascending,
                onSort: onSort,
                onClass: onClass,
              ),
            RegisterListFooter(
              range: l10n.clsDashRange(
                table.first,
                table.last,
                table.rows.length,
              ),
              size: question.size,
              page: table.page,
              pages: table.pages,
              onSize: onSize,
              onPage: onPage,
            ),
          ],
        ],
      ),
    );
  }

  /// La plus grande classe de l'école : une barre garde sa longueur quand on
  /// filtre.
  int get _largest =>
      figures.rows.map((r) => r.load.total).fold(0, (a, b) => a > b ? a : b);

  Widget _controls(AppLocalizations l10n, bool narrow, String? selected) {
    final segments = ClassDashSegments<String?>(
      semanticLabel: l10n.clsDashColCycle,
      selected: selected,
      onSelected: onCycle,
      segments: [
        ClassDashSegment(
          value: null,
          label: l10n.clsDashAll,
          count: figures.classCount,
          tone: AppColors.financeInk,
        ),
        for (final c in figures.cycles)
          ClassDashSegment(
            value: c.key,
            label: ClassDashCycleStyle.codeOf(c.family, c.name, l10n),
            fullLabel: ClassDashCycleStyle.nameOf(c.family, c.name, l10n),
            count: c.rows.length,
            tone: ClassDashCycleStyle.of(c.family).ink,
          ),
      ],
    );
    final search = ClassDashSearch(
      query: question.search,
      label: l10n.clsDashSearch,
      hint: l10n.clsDashSearchHint,
      onChanged: onSearch,
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          segments,
          search,
          ClassDashSortSelect(
            sort: question.sort,
            ascending: question.ascending,
            onSort: onSort,
          ),
        ],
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
        SizedBox(width: AppDimensions.clsDashSearch, child: search),
      ],
    );
  }
}
