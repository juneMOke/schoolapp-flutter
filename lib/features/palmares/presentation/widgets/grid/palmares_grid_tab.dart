import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_codes.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grade_table.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_heading.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/tabs/palmares_fetch_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Grille des notes (P12) : une classe du périmètre à la fois, la
/// cible du bandeau ; affichage Notes / % / Les deux, tri par une branche
/// (puce ✕ pour revenir au classement), impression GN.
class PalmaresGridTab extends StatefulWidget {
  final PalmaresProclamation proclamation;
  final String? classroomId;
  final ValueChanged<String> onClassroom;

  const PalmaresGridTab({
    super.key,
    required this.proclamation,
    required this.classroomId,
    required this.onClassroom,
  });

  @override
  State<PalmaresGridTab> createState() => _PalmaresGridTabState();
}

class _PalmaresGridTabState extends State<PalmaresGridTab> {
  PalmaresCellMode _mode = PalmaresCellMode.notes;
  String? _sorted;

  /// La classe demandée si elle est du périmètre, sinon la première.
  PalmaresClassBlock get _block {
    final blocks = widget.proclamation.blocs;
    return blocks
            .where((b) => b.classroomId == widget.classroomId)
            .firstOrNull ??
        blocks.first;
  }

  PalmaresQuery get _query => PalmaresQuery(
    classroomId: _block.classroomId,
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
    if (old.classroomId != widget.classroomId ||
        old.proclamation != widget.proclamation) {
      _sorted = null;
      unawaited(context.read<PalmaresGridCubit>().ensure(_query));
    }
  }

  static PalmaresGridDisplay _display(PalmaresCellMode mode) => switch (mode) {
    PalmaresCellMode.notes => PalmaresGridDisplay.notes,
    PalmaresCellMode.percents => PalmaresGridDisplay.pourcentages,
    PalmaresCellMode.both => PalmaresGridDisplay.lesDeux,
  };

  void _print(AppLocalizations l10n) {
    final query = _query;
    final display = _display(_mode);
    unawaited(
      context.read<PalmaresPrintCubit>().print(
        l10n.rplGridDocumentTitle(_block.classe),
        () => GetIt.instance<PalmaresRepository>().gridPdf(query, display),
      ),
    );
  }

  /// Le nom de la branche qui classe la grille, pour la pastille ✕.
  String? _sortedName(BuildContext context) {
    final id = _sorted;
    if (id == null) return null;
    return context
        .watch<PalmaresGridCubit>()
        .state
        .value
        ?.branches
        .where((b) => b.ligneId == id)
        .firstOrNull
        ?.libelle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocks = widget.proclamation.blocs;
    final block = _block;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppDimensions.spacingM,
          runSpacing: AppDimensions.spacingS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (blocks.length > 1)
              DropdownMenu<String>(
                initialSelection: block.classroomId,
                label: Text(l10n.rplGridClassroom),
                onSelected: (id) {
                  if (id != null) widget.onClassroom(id);
                },
                dropdownMenuEntries: [
                  for (final b in blocks)
                    DropdownMenuEntry(value: b.classroomId, label: b.classe),
                ],
              ),
            if (_sortedName(context) case final name?)
              InputChip(
                label: Text(l10n.rplGridSortedChip(name)),
                onDeleted: () => setState(() => _sorted = null),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
            BlocBuilder<PalmaresPrintCubit, PalmaresPrintState>(
              buildWhen: (p, c) => p.busy != c.busy,
              builder: (context, print) => OutlinedButton.icon(
                onPressed: print.busy ? null : () => _print(l10n),
                icon: const Icon(Icons.print_outlined),
                label: Text(l10n.rplGridPrint),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bleuProfond,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  side: const BorderSide(color: AppColors.rtbOutlineButton),
                  textStyle: AppTextStyles.action,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingM),
        BlocBuilder<
          PalmaresGridCubit,
          PalmaresFetchState<PalmaresQuery, Palmares>
        >(
          builder: (context, state) => PalmaresFetchView<Palmares>(
            status: state.status,
            value: state.value,
            failure: state.failure,
            onRetry: context.read<PalmaresGridCubit>().retry,
            builder: (palmares) {
              final sorted = palmares.branches
                  .where((b) => b.ligneId == _sorted)
                  .firstOrNull;
              return Container(
                decoration: ResultsPanel.decoration(),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PalmaresGridHeading(
                      sortedName: sorted?.libelleCourt,
                      mode: _mode,
                      onMode: (m) => setState(() => _mode = m),
                    ),
                    PalmaresGradeTable(
                      palmares: palmares,
                      codes: PalmaresCodes.of(palmares.branches),
                      mode: _mode,
                      sortedLigneId: _sorted,
                      onSort: (id) =>
                          setState(() => _sorted = _sorted == id ? null : id),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
