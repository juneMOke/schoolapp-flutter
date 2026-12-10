import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/branches/palmares_branch_row.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/tabs/palmares_fetch_view.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum PalmaresBranchOrder { bulletin, best, weakest }

/// L'onglet Par branche (P14) : à la classe ou au niveau seulement (PD4) ;
/// au cycle ou à l'école, rien ne part et la page invite à choisir un
/// niveau.
class PalmaresBranchesTab extends StatefulWidget {
  final String academicYearId;
  final PalmaresProclamation proclamation;
  final ValueChanged<String> onShowGrid;

  const PalmaresBranchesTab({
    super.key,
    required this.academicYearId,
    required this.proclamation,
    required this.onShowGrid,
  });

  @override
  State<PalmaresBranchesTab> createState() => _PalmaresBranchesTabState();
}

class _PalmaresBranchesTabState extends State<PalmaresBranchesTab> {
  PalmaresBranchOrder _order = PalmaresBranchOrder.bulletin;

  ResultsQuestion get _question => widget.proclamation.entete.base.question;

  bool get _offered =>
      _question.scope == ResultsScope.classroom ||
      _question.scope == ResultsScope.level;

  void _ensure() {
    if (!_offered) return;
    unawaited(
      context.read<PalmaresBranchesCubit>().ensure((
        academicYearId: widget.academicYearId,
        question: _question,
      )),
    );
  }

  @override
  void initState() {
    super.initState();
    _ensure();
  }

  @override
  void didUpdateWidget(PalmaresBranchesTab old) {
    super.didUpdateWidget(old);
    _ensure();
  }

  List<PalmaresBranchStat> _sorted(List<PalmaresBranchStat> all) {
    final list = [...all];
    int byAverage(PalmaresBranchStat a, PalmaresBranchStat b) =>
        (b.moyenne ?? -1).compareTo(a.moyenne ?? -1);
    switch (_order) {
      case PalmaresBranchOrder.bulletin:
        list.sort((a, b) => a.ordre.compareTo(b.ordre));
      case PalmaresBranchOrder.best:
        list.sort(byAverage);
      case PalmaresBranchOrder.weakest:
        list.sort((a, b) => byAverage(b, a));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!_offered) {
      return EteeloEmptyResult(
        label: l10n.rplBranchesPickLevelTitle,
        description: l10n.rplBranchesPickLevelMessage,
        medallionIcon: Icons.account_tree_outlined,
      );
    }
    return BlocBuilder<
      PalmaresBranchesCubit,
      PalmaresFetchState<PalmaresScopeQuery, PalmaresBranches>
    >(
      builder: (context, state) => PalmaresFetchView<PalmaresBranches>(
        status: state.status,
        value: state.value,
        failure: state.failure,
        onRetry: context.read<PalmaresBranchesCubit>().retry,
        builder: (data) => Container(
          decoration: ResultsPanel.decoration(),
          padding: const EdgeInsets.all(AppDimensions.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.rplBranchesTitle,
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.bleuProfond,
                ),
              ),
              Text(
                l10n.rplBranchesSubtitle,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingM),
              SegmentedTabFilter<PalmaresBranchOrder>(
                style: SegmentedTabFilterStyle.window,
                selected: _order,
                onSelected: (o) => setState(() => _order = o),
                options: [
                  SegmentedTabOption(
                    label: l10n.rplBranchesOrderBulletin,
                    value: PalmaresBranchOrder.bulletin,
                  ),
                  SegmentedTabOption(
                    label: l10n.rplBranchesOrderBest,
                    value: PalmaresBranchOrder.best,
                  ),
                  SegmentedTabOption(
                    label: l10n.rplBranchesOrderWeakest,
                    value: PalmaresBranchOrder.weakest,
                  ),
                ],
              ),
              for (final grid in data.grilles) ...[
                const SizedBox(height: AppDimensions.spacingM),
                if (data.grilles.length > 1)
                  Text(
                    grid.classes.map((c) => c.classe).join(' · '),
                    style: AppTextStyles.bodyStrong,
                  ),
                for (final b in _sorted(grid.branches))
                  PalmaresBranchRow(
                    key: ValueKey(b.ligneBaremeId),
                    branch: b,
                    seuil: data.entete.base.seuil,
                    showClass: data.entete.classes > 1,
                  ),
                if (grid.classes.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () =>
                          widget.onShowGrid(grid.classes.first.classroomId),
                      icon: const Icon(Icons.grid_on_outlined),
                      label: Text(l10n.rplBranchesShowGrid),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          0,
                          AppDimensions.minTouchTarget,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
