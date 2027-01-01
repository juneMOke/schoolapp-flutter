import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_table.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grid_legend.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/prizes/palmares_prize_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Feuille de cotes (R8) : la classe de la page, la cible du
/// bandeau ; Notes, Pourcentages ou Les deux, tri par une branche, impression
/// GN.
class PalmaresGridTab extends StatefulWidget {
  final PalmaresProclamation proclamation;
  final PalmaresClassBlock block;

  const PalmaresGridTab({
    super.key,
    required this.proclamation,
    required this.block,
  });

  @override
  State<PalmaresGridTab> createState() => _PalmaresGridTabState();
}

class _PalmaresGridTabState extends State<PalmaresGridTab> {
  PalmaresCellMode _mode = PalmaresCellMode.both;
  String? _sorted;

  PalmaresQuery get _query => PalmaresQuery(
    classroomId: widget.block.classroomId,
    cibleKey: widget.proclamation.entete.base.cibleKey,
  );

  @override
  void initState() {
    super.initState();
    unawaited(context.read<PalmaresGridCubit>().ensure(_query));
  }

  @override
  void didUpdateWidget(PalmaresGridTab old) {
    super.didUpdateWidget(old);
    if (old.block.classroomId != widget.block.classroomId) _sorted = null;
    if (old.proclamation != widget.proclamation) {
      unawaited(context.read<PalmaresGridCubit>().ensure(_query));
    }
  }

  static PalmaresGridDisplay _display(PalmaresCellMode mode) => switch (mode) {
    PalmaresCellMode.notes => PalmaresGridDisplay.notes,
    PalmaresCellMode.percents => PalmaresGridDisplay.pourcentages,
    PalmaresCellMode.both => PalmaresGridDisplay.lesDeux,
  };

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        PalmaresGridCubit,
        PalmaresFetchState<PalmaresQuery, Palmares>
      >(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;
          final narrow = ResultsHeroFrame.isNarrow(context);
          // La grille d'une autre question ne passe jamais sous ce titre.
          final grid = state.query == _query ? state.value : null;
          final query = _query;
          final display = _display(_mode);
          final tools = Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ResultsSegmented<PalmaresCellMode>(
                proportional: true,
                value: _mode,
                onChanged: (m) => setState(() => _mode = m),
                options: [
                  (PalmaresCellMode.notes, l10n.palmaresGridModeNotes),
                  (PalmaresCellMode.percents, l10n.palmaresGridModePercents),
                  (PalmaresCellMode.both, l10n.palmaresGridModeBoth),
                ],
              ),
              PalmaresPrintButton(
                title: l10n.rplGridDocumentTitle(widget.block.classe),
                load: (repository) => repository.gridPdf(query, display),
              ),
            ],
          );
          return ResultsBoardCard(
            large: narrow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResultsBoardHead(
                  icon: Icons.grid_on_outlined,
                  ink: AppColors.bleuArdoise,
                  soft: AppColors.rdEye,
                  title: l10n.rplGridDocumentTitle(widget.block.classe),
                  subtitle: [
                    ?widget.block.niveau,
                    widget.proclamation.entete.base.cibleLibelle,
                    l10n.rplGridPanelNote,
                  ].join(' · '),
                  action: narrow ? null : tools,
                  below: narrow ? tools : null,
                ),
                PalmaresGridLegend(
                  sortedName: grid?.branches
                      .where((b) => b.ligneId == _sorted)
                      .firstOrNull
                      ?.libelle,
                  onClearSort: () => setState(() => _sorted = null),
                ),
                const SizedBox(height: AppSpacing.sm),
                PalmaresPrizeBody<Palmares>(
                  value: grid,
                  failure: state.query == _query ? state.failure : null,
                  onRetry: context.read<PalmaresGridCubit>().retry,
                  builder: _table,
                ),
              ],
            ),
          );
        },
      );

  Widget _table(Palmares grid) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(borderRadius: AppRadius.brMd),
    foregroundDecoration: BoxDecoration(
      border: Border.all(color: AppColors.border),
      borderRadius: AppRadius.brMd,
    ),
    child: PalmaresGradeTable(
      palmares: grid,
      mode: _mode,
      sortedLigneId: _sorted,
      onSort: (id) => setState(() => _sorted = _sorted == id ? null : id),
    ),
  );
}
