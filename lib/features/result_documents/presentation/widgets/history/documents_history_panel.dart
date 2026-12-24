import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_notice.dart';
import 'dart:async';

import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_step_card.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_search_field.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_history_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/documents_select.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/history/documents_history_row.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Déjà générés » : le filtre, la recherche, une ligne par génération (R9).
class DocumentsHistoryPanel extends StatefulWidget {
  final DocumentHistoryState state;
  final bool hasMore;

  /// Les documents proposés au filtre (les prix demandent un droit).
  final List<ResultDocumentKind> kinds;
  final String? flashId;

  /// Le document qui s'ouvre : sa ligne le montre.
  final String? openingId;
  final ValueChanged<ResultDocumentsFilter> onFilter;
  final VoidCallback onMore;
  final VoidCallback onRetry;
  final VoidCallback onContactAdmin;
  final ValueChanged<ResultDocument> onOpen;

  const DocumentsHistoryPanel({
    super.key,
    required this.state,
    required this.hasMore,
    required this.kinds,
    required this.flashId,
    required this.openingId,
    required this.onFilter,
    required this.onMore,
    required this.onRetry,
    required this.onContactAdmin,
    required this.onOpen,
  });

  @override
  State<DocumentsHistoryPanel> createState() => _DocumentsHistoryPanelState();
}

/// Un choix du filtre ; tout à `null`/faux : « Tous les documents ».
typedef _Filter = ({ResultDocumentKind? kind, bool outdated});

class _DocumentsHistoryPanelState extends State<DocumentsHistoryPanel> {
  late final _search = TextEditingController(text: widget.state.filter.search);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      AppConstants.resultDocumentsSearchDebounce,
      () => _submit(text),
    );
  }

  void _submit(String text) {
    _debounce?.cancel();
    if (mounted) widget.onFilter(widget.state.filter.withSearch(text));
  }

  void _clear() {
    _debounce?.cancel();
    _search.clear();
    widget.onFilter(const ResultDocumentsFilter());
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final table = constraints.maxWidth >= AppBreakpoints.documentsTableMin;
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: documentsCard(),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_tools(context, table), ..._content(context, table)],
          ),
        ),
      );
    },
  );

  Widget _tools(BuildContext context, bool table) {
    final l10n = AppLocalizations.of(context)!;
    final filter = widget.state.filter;
    final select = DocumentsSelect<_Filter>(
      label: l10n.docFilterLabel,
      placeholder: l10n.docFilterAll,
      value: (kind: filter.kind, outdated: filter.outdatedOnly),
      items: [
        ((kind: null, outdated: false), l10n.docFilterAll),
        (
          (kind: null, outdated: true),
          l10n.docFilterOutdated(widget.state.page?.outdated ?? 0),
        ),
        for (final k in widget.kinds)
          ((kind: k, outdated: false), DocumentsLook.label(l10n, k)),
      ],
      onChanged: (v) => widget.onFilter(
        ResultDocumentsFilter(
          kind: v.kind,
          outdatedOnly: v.outdated,
          search: _search.text.trim(),
        ),
      ),
    );
    final search = ClassSearchField(
      controller: _search,
      hint: l10n.docSearch(ResultsUnitScope.of(context)),
      onChanged: _typed,
      onSubmitted: _submit,
    );
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: table ? AppSpacing.lg : AppSpacing.md,
        vertical: table ? AppDimensions.rdTilePad : AppSpacing.md,
      ),
      child: table
          ? Row(
              children: [
                SizedBox(
                  width: AppDimensions.docFilterWidth * scale,
                  child: select,
                ),
                const Spacer(),
                SizedBox(
                  width: AppDimensions.docSearchWidth * scale,
                  child: search,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [select, search],
            ),
    );
  }

  List<Widget> _content(BuildContext context, bool table) {
    final l10n = AppLocalizations.of(context)!;
    final s = widget.state;
    const line = Divider(height: 1, thickness: 1, color: AppColors.rdRowLine);
    Widget padded(Widget child) =>
        Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child);
    if (s.items.isEmpty) {
      return [
        line,
        if (s.failure case final failure?)
          padded(
            ResultsDashboardErrorState(
              failure: failure,
              onRetry: widget.onRetry,
              onContactAdmin: widget.onContactAdmin,
              forbiddenMessage: l10n.docForbidden,
            ),
          )
        else if (s.loading || s.page == null)
          padded(const EteeloBarRowsSkeleton(rows: 5))
        else
          padded(
            EteeloEmptyResult(
              medallionIcon: Icons.description_outlined,
              label: s.filter.isActive
                  ? l10n.docHistoryEmpty
                  : l10n.docHistoryNone,
              minHeight: AppDimensions.docStateDetailMax,
              primaryAction: s.filter.isActive
                  ? EteeloButton.secondary(
                      label: l10n.docClearFilters,
                      icon: Icons.close_rounded,
                      fullWidth: false,
                      onPressed: _clear,
                    )
                  : null,
              fullWidthCard: true,
            ),
          ),
      ];
    }
    return [
      for (final (i, d) in s.items.indexed) ...[
        line,
        ResultsCascade.list(
          key: ValueKey(d.id),
          index: i,
          child: DocumentsHistoryRow(
            document: d,
            table: table,
            flash: d.id == widget.flashId,
            opening: d.id == widget.openingId,
            onOpen: () => widget.onOpen(d),
          ),
        ),
      ],
      // Les lignes lues restent : on dit que la suite, ou la relecture, manque.
      if (s.failure case final failure?) ...[
        line,
        padded(
          DocumentsNotice(
            text: DocumentsLook.failure(
              l10n,
              failure,
              ResultsUnitScope.of(context),
            ),
            action: widget.onRetry,
            actionLabel: l10n.docRetry,
          ),
        ),
      ],
      if (widget.hasMore) ...[
        line,
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ResultsBoardButton(
              icon: Icons.expand_more_rounded,
              label: l10n.docShowMore,
              onPressed: s.loadingMore ? null : widget.onMore,
            ),
          ),
        ),
      ],
    ];
  }
}
