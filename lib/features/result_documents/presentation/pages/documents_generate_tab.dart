import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_open_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_choices.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/documents_sticky.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_kind_grid.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_period_step.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_scope_step.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_step_card.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_suggestions.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_action.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_preview_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Générer : les suggestions, les trois questions, l'aperçu — à
/// droite et collé, ou sous les étapes quand la place manque.
class DocumentsGenerateTab extends StatefulWidget {
  final String? academicYearId;
  final DocumentsChoices choices;

  /// Le choix **valable** ; l'adresse peut en garder un autre.
  final ResultDocumentChoice choice;
  final ValueChanged<ResultDocumentChoice> onChoice;
  final VoidCallback onHistory;

  /// D'où part l'envol. Chaque onglet a sa clé : pendant une bascule rapide,
  /// l'ancien et le nouveau vivent ensemble.
  final ValueChanged<GlobalKey> onIcon;

  const DocumentsGenerateTab({
    super.key,
    required this.academicYearId,
    required this.choices,
    required this.choice,
    required this.onChoice,
    required this.onHistory,
    required this.onIcon,
  });

  @override
  State<DocumentsGenerateTab> createState() => _DocumentsGenerateTabState();
}

class _DocumentsGenerateTabState extends State<DocumentsGenerateTab> {
  final _row = GlobalKey();
  final _icon = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.onIcon(_icon);
    _ask();
  }

  @override
  void didUpdateWidget(covariant DocumentsGenerateTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.choice != widget.choice ||
        oldWidget.academicYearId != widget.academicYearId) {
      _ask();
    }
  }

  /// L'aperçu suit le choix ; la classe d'un élève donne sa liste. Après le
  /// rendu : un cubit n'émet pas pendant une construction.
  void _ask() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final year = widget.academicYearId;
    if (!mounted || year == null || !widget.choices.hasPeriods) return;
    final choice = widget.choice;
    final room = choice.scopeId;
    if (choice.scope == ResultDocumentScope.student && room != null) {
      unawaited(context.read<DocumentsRosterCubit>().ensure(room));
    }
    unawaited(context.read<DocumentPreviewCubit>().ensure(year, choice));
  });

  void _generate() {
    final year = widget.academicYearId;
    if (year == null) return;
    unawaited(
      context.read<DocumentGenerationCubit>().generate(year, widget.choice),
    );
  }

  String _subtitle(AppLocalizations l10n, DocumentsRosterState roster) {
    final choice = widget.choice;
    final path = widget.choices.pathOf(choice);
    String? named(List<ResultsScopeItem> items, String? id) =>
        items.where((i) => i.id == id).firstOrNull?.label;
    final catalog = widget.choices.catalog;
    final room = named(catalog.classrooms, path.classroomId);
    final student = roster.students
        .where((s) => s.studentId == choice.studentId)
        .firstOrNull;
    final scope = switch (choice.scope) {
      ResultDocumentScope.school => l10n.docScopeSchool,
      ResultDocumentScope.cycle => named(catalog.cycles, path.cycleId),
      ResultDocumentScope.level => named(catalog.levels, path.levelId),
      ResultDocumentScope.classroom =>
        room == null ? null : l10n.rdClassLabel(room),
      ResultDocumentScope.student => [
        if (student != null) DocumentsRosterCubit.nameOf(student),
        ?room,
      ].join(' · '),
    };
    final when = !choice.kind.asksPeriod
        ? l10n.docYearCurrent
        : widget.choices.isYear(choice.cibleKey)
        ? l10n.docYear
        : widget.choices.cibleLabel(choice.cibleKey);
    return [?scope, ?when].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!widget.choices.hasPeriods) {
      return EteeloEmptyResult(
        medallionIcon: Icons.print_disabled_outlined,
        label: l10n.docNothingTitle,
        description: l10n.docNothingNote(ResultsUnitScope.of(context)),
        fullWidthCard: true,
      );
    }
    final choice = widget.choice;
    final suggestions = widget.choices.suggestions;
    final steps = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg + 1,
      children: [
        ResultsCascade.list(
          index: 2,
          child: DocumentsStepCard(
            number: 1,
            title: l10n.docStepWhat,
            child: DocumentsKindGrid(
              kinds: widget.choices.kinds,
              selected: choice.kind,
              onPick: (kind) => widget.onChoice(choice.copyWith(kind: kind)),
            ),
          ),
        ),
        ResultsCascade.list(
          index: 4,
          child: DocumentsScopeStep(
            choices: widget.choices,
            choice: choice,
            onChanged: widget.onChoice,
          ),
        ),
        ResultsCascade.list(
          index: 6,
          child: DocumentsPeriodStep(
            choices: widget.choices,
            choice: choice,
            onPick: (key) => widget.onChoice(choice.withCible(key)),
          ),
        ),
      ],
    );
    final preview = ResultsCascade.list(index: 4, child: _preview(l10n));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (suggestions.isNotEmpty) ...[
          DocumentsSuggestions(
            suggestions: suggestions,
            onPick: (s) => widget.onChoice(
              ResultDocumentChoice(
                kind: s.kind,
                cibleKey: s.cibleKey,
                order: choice.order,
                packing: choice.packing,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth <
                  MediaQuery.textScalerOf(
                    context,
                  ).scale(AppBreakpoints.documentsPreviewSideMin)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg + 1,
                  children: [steps, preview],
                )
              : Row(
                  key: _row,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: steps),
                    const SizedBox(width: AppSpacing.lg + 1),
                    DocumentsSticky(
                      columnKey: _row,
                      width: AppDimensions.docPreviewWidth,
                      child: preview,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _preview(AppLocalizations l10n) =>
      BlocBuilder<DocumentPreviewCubit, DocumentPreviewState>(
        builder: (context, state) =>
            BlocBuilder<DocumentsRosterCubit, DocumentsRosterState>(
              builder: (context, roster) => DocumentsPreviewCard(
                choice: widget.choice,
                subtitle: _subtitle(l10n, roster),
                state: state,
                onChanged: widget.onChoice,
                onRetry: context.read<DocumentPreviewCubit>().reload,
                iconKey: _icon,
                action: _action(state),
              ),
            ),
      );

  Widget _action(DocumentPreviewState state) =>
      BlocBuilder<DocumentGenerationCubit, DocumentGenerationState>(
        builder: (context, generation) =>
            BlocBuilder<DocumentOpenCubit, DocumentOpenState>(
              buildWhen: (p, c) => p.busyId != c.busyId,
              builder: (context, open) => DocumentsAction(
                choice: widget.choice,
                preview: state,
                generation: generation,
                opening: open.busyId != null,
                onGenerate: _generate,
                onOpen: context.read<DocumentOpenCubit>().open,
                onHistory: widget.onHistory,
              ),
            ),
      );
}
