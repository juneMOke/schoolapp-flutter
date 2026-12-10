import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_sheet_body.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_sheet_header.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_sheet_nav.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fiche d'un élève (C19) : une page à part, retour à la classe, élève
/// précédent / suivant (‹ › ou ← →) dans l'ordre de la liste filtrée. Les
/// listes Trimestre / Période sont celles de la classe.
class ClassResultsSheetView extends StatefulWidget {
  final ClassResults results;
  final ValueChanged<String> onCible;
  final ValueChanged<String> onStudent;
  final VoidCallback? onOpenEntry;

  const ClassResultsSheetView({
    super.key,
    required this.results,
    required this.onCible,
    required this.onStudent,
    this.onOpenEntry,
  });

  @override
  State<ClassResultsSheetView> createState() => _ClassResultsSheetViewState();
}

class _ClassResultsSheetViewState extends State<ClassResultsSheetView> {
  final _focus = FocusNode(debugLabel: 'class-results-sheet');

  /// Le sens du dernier passage : la fiche glisse de ce côté.
  bool _fromStart = false;
  bool _moved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      _toTop();
    });
  }

  /// La fiche s'ouvre en haut de page (I9), sur poste comme sur tablette :
  /// le défilement de la page n'est pas un contrôleur primaire sur bureau.
  void _toTop() {
    if (!mounted) return;
    unawaited(Scrollable.ensureVisible(context));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _go(List<String> order, int index, int step) {
    final next = index + step;
    if (index < 0 || next < 0 || next >= order.length) return;
    setState(() {
      _fromStart = step < 0;
      _moved = true;
    });
    widget.onStudent(order[next]);
    WidgetsBinding.instance.addPostFrameCallback((_) => _toTop());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filters = context.watch<ClassResultsViewCubit>().state;
    final order = [for (final s in filters.apply(widget.results)) s.studentId];
    return BlocBuilder<ClassResultsSheetCubit, ClassResultsSheetState>(
      builder: (context, state) {
        final studentId = state.question?.studentId;
        final index = studentId == null ? -1 : order.indexOf(studentId);
        final sheet = state.sheet;
        Widget content;
        if (sheet == null) {
          content = state.failure != null
              ? ClassResultsErrorState(
                  failure: state.failure!,
                  sheet: true,
                  onRetry: () =>
                      unawaited(context.read<ClassResultsSheetCubit>().retry()),
                )
              : const ResultsDashboardSkeleton();
        } else {
          final busy = context.select(
            (ClassResultsDocumentsCubit c) => c.state.busy,
          );
          content = ResultsSlideIn(
            key: ValueKey(sheet.eleve.identite.studentId),
            fromStart: _fromStart,
            enabled: _moved,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EteeloEntrance(
                  index: 0,
                  child: ClassResultsSheetHeader(
                    sheet: sheet,
                    frise: widget.results.frise,
                    busy: busy,
                    onCible: widget.onCible,
                    onOpenEntry: widget.onOpenEntry,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingM),
                if (sheet.eleve.nonClasse)
                  EteeloEmptyResult(
                    medallionIcon: Icons.hourglass_empty,
                    label: l10n.rclSheetUnrankedTitle,
                    description: l10n.rclSheetUnrankedMessage(
                      sheet.entete.cibleLibelle,
                    ),
                    fullWidthCard: true,
                  )
                else
                  ClassResultsSheetBody(
                    sheet: sheet,
                    results: widget.results,
                    replayKey: state.generation,
                  ),
              ],
            ),
          );
        }
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                _go(order, index, -1),
            const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                _go(order, index, 1),
          },
          child: Focus(
            focusNode: _focus,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClassResultsSheetNav(
                  classe: widget.results.entete.classe,
                  index: index,
                  count: order.length,
                  onBack: context.read<ClassResultsSheetCubit>().clear,
                  onPrevious: index > 0 ? () => _go(order, index, -1) : null,
                  onNext: index >= 0 && index < order.length - 1
                      ? () => _go(order, index, 1)
                      : null,
                ),
                const SizedBox(height: AppDimensions.spacingM),
                content,
                // Le rappel des flèches, seulement là où un clavier est
                // probable (pas au téléphone).
                if (MediaQuery.sizeOf(context).width >=
                    AppBreakpoints.classResultsCardsMax) ...[
                  const SizedBox(height: AppDimensions.spacingM),
                  Text(
                    l10n.rclSheetKeysHint,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
