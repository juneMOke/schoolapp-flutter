import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'dart:async';

import 'package:school_app_flutter/features/result_documents/presentation/pages/documents_generate_tab.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/documents_flight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_history_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_open_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_address.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_choices.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/documents_hero.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/history/documents_detail_dialog.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/history/documents_history_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_plain.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le corps de la page : le bandeau, puis l'onglet ouvert.
class DocumentsBody extends StatefulWidget {
  final VoidCallback onRetry;
  final VoidCallback onContactAdmin;

  const DocumentsBody({
    super.key,
    required this.onRetry,
    required this.onContactAdmin,
  });

  @override
  State<DocumentsBody> createState() => _DocumentsBodyState();
}

class _DocumentsBodyState extends State<DocumentsBody> {
  final _tabsKey = GlobalKey();
  GlobalKey? _iconKey;

  /// La ligne qui vient d'être ajoutée à l'historique.
  String? _flashId;

  void _apply(DocumentsAddress address) =>
      context.read<DocumentsViewCubit>().apply(address);

  /// Un autre choix : l'issue de la génération d'avant a été lue.
  void _choose(ResultDocumentChoice choice) {
    context.read<DocumentGenerationCubit>().dismiss();
    _apply(context.read<DocumentsViewCubit>().state.copyWith(choice: choice));
  }

  void _tab(DocumentsTab tab) {
    // La ligne neuve ne brille qu'une fois.
    if (tab != DocumentsTab.history) _flashId = null;
    _apply(context.read<DocumentsViewCubit>().state.copyWith(tab: tab));
  }

  String? get _year =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  /// Fini : l'historique se relit, l'icône s'envole vers son onglet.
  void _onGenerated(BuildContext context, DocumentGenerationState state) {
    unawaited(context.read<DocumentHistoryCubit>().refresh());
    unawaited(context.read<DocumentPreviewCubit>().reload());
    final document = state.document;
    if (state.status != DocumentGenerationStatus.done ||
        document == null ||
        state.already ||
        state.blocked ||
        // La génération d'un autre poste, suivie à l'ouverture.
        (state.choice == null && !document.mine)) {
      return;
    }
    setState(() => _flashId = document.id);
    final icon = _iconKey;
    if (icon != null &&
        context.read<DocumentsViewCubit>().state.tab == DocumentsTab.generate) {
      flyDocument(
        context,
        kind: document.choice.kind,
        from: icon,
        to: _tabsKey,
      );
    }
  }

  Future<void> _openDetail(ResultDocument document) async {
    final action = await DocumentsDetailDialog.show(context, document);
    if (action == null || !mounted) return;
    switch (action) {
      case DocumentsDetailAction.open:
        unawaited(context.read<DocumentOpenCubit>().open(document.id));
      case DocumentsDetailAction.regenerate:
        final year = _year;
        if (year == null) return;
        if (context.read<DocumentGenerationCubit>().state.busy) {
          AppSnackBar.showWarning(
            context,
            AppLocalizations.of(context)!.docRegenerateBusy,
          );
          return;
        }
        _apply(DocumentsAddress(choice: document.choice));
        unawaited(
          context.read<DocumentGenerationCubit>().generate(
            year,
            document.choice,
          ),
        );
      case DocumentsDetailAction.origin:
        context.go(
          AppRoutesNames.homeSubMenuPath(switch (document.choice.kind) {
            ResultDocumentKind.bulletins => MenuConstants.resultatsBulletinsId,
            ResultDocumentKind.palmares ||
            ResultDocumentKind.cotes ||
            ResultDocumentKind.prix => MenuConstants.resultatsPalmaresId,
            _ => MenuConstants.resultatsClasseId,
          }),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final address = context.watch<DocumentsViewCubit>().state;
    final year = context.watch<AcademicYearContextBloc>().state.context;
    final frise = context.watch<DocumentsFriseCubit>().state;
    final history = context.watch<DocumentHistoryCubit>().state;
    final rooms = context.select<ClassroomOfflineBloc, List<OfflineClassroom>>(
      (b) => b.state.classrooms,
    );
    final frises = frise.frises;
    final failure = frise.failure;
    final opening = context.select<DocumentOpenCubit, String?>(
      (c) => c.state.busyId,
    );
    const gap = SizedBox(height: AppDimensions.rdHeroGap);
    if (frises == null) {
      if (failure == null) return const ResultsDashboardSkeleton();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsHeroPlain(title: AppLocalizations.of(context)!.docMenu),
          gap,
          ResultsDashboardErrorState(
            failure: failure,
            onRetry: widget.onRetry,
            onReconnect: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
            onContactAdmin: widget.onContactAdmin,
            forbiddenMessage: AppLocalizations.of(context)!.docForbidden,
          ),
        ],
      );
    }
    final choices = DocumentsChoices(
      frises: frises,
      catalog: ResultsScopeCatalog.of(year, rooms),
      showPrizes: PermissionGate.allowsAccess(
        context,
        const ModuleAccess([Perm.academicsStatsRead]),
      ),
    );
    final choice = choices.settle(address.choice);
    return BlocListener<DocumentGenerationCubit, DocumentGenerationState>(
      listenWhen: (p, c) => p.busy && !c.busy,
      listener: _onGenerated,
      child: ResultsBoardText(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DocumentsHero(
              yearLabel: year?.academicYear.name ?? frise.yearLabel ?? '—',
              frises: frises,
              cibleKey: choice.cibleKey,
              onCible: (key) {
                if (choice.kind.asksPeriod && choices.offers(choice, key)) {
                  context.read<DocumentGenerationCubit>().dismiss();
                  _apply(DocumentsAddress(choice: choice.withCible(key)));
                }
              },
              history: history.page,
              tab: address.tab,
              onTab: _tab,
              tabsKey: _tabsKey,
            ),
            gap,
            EtStepSwitcher(
              stepKey: address.tab,
              forward: address.tab == DocumentsTab.history,
              child: address.tab == DocumentsTab.generate
                  ? DocumentsGenerateTab(
                      academicYearId: year?.academicYear.id,
                      choices: choices,
                      choice: choice,
                      onChoice: _choose,
                      onHistory: () => _tab(DocumentsTab.history),
                      onIcon: (key) => _iconKey = key,
                    )
                  : DocumentsHistoryPanel(
                      state: history,
                      hasMore: context.read<DocumentHistoryCubit>().hasMore,
                      kinds: choices.kinds,
                      flashId: _flashId,
                      openingId: opening,
                      onFilter: context.read<DocumentHistoryCubit>().filter,
                      onMore: context.read<DocumentHistoryCubit>().loadMore,
                      onRetry: context.read<DocumentHistoryCubit>().refresh,
                      onContactAdmin: widget.onContactAdmin,
                      onOpen: _openDetail,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
