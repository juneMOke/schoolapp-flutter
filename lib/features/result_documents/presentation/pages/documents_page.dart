import 'dart:async';

import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/result_documents/presentation/pages/documents_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_history_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_open_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_address.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/result_documents/presentation/pages/documents_scope.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/history/documents_files_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Documents (spec v2) : trois questions, un aperçu, une
/// génération suivie sur le serveur, et l'historique de l'année.
class ResultDocumentsHomePage extends StatelessWidget {
  const ResultDocumentsHomePage({super.key});

  @override
  Widget build(BuildContext context) => DocumentsScope(
    child: BlocSelector<DocumentsFriseCubit, DocumentsFriseState, bool>(
      selector: (state) => ResultsFrise.allStages(state.frises ?? const []),
      builder: (context, stages) =>
          ResultsUnitScope(stages: stages, child: const DocumentsView()),
    ),
  );
}

/// La vue, sous des blocs fournis par l'appelant (la page, ou un test).
class DocumentsView extends StatefulWidget {
  const DocumentsView({super.key});

  @override
  State<DocumentsView> createState() => _DocumentsViewState();
}

class _DocumentsViewState extends State<DocumentsView> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    final router = LocationQuery.ownedBy(context);
    if (router != null) {
      _follow({
        for (final key in DocumentsAddress.keys)
          key: LocationQuery.read(router, key),
      });
    }
    _onYear(context, context.read<AcademicYearContextBloc>().state);
  }

  void _follow(Map<String, String?> values) {
    final view = context.read<DocumentsViewCubit>();
    view.apply(DocumentsAddress.fromParams(values, current: view.state.choice));
  }

  void _onYear(BuildContext context, AcademicYearContextState state) {
    final year = state.context?.academicYear.id;
    if (year == null) return;
    context.read<ClassroomOfflineBloc>().add(
      OfflineClassroomsRequested(academicYearId: year),
    );
    unawaited(context.read<DocumentsFriseCubit>().load(year));
    unawaited(context.read<DocumentHistoryCubit>().load(year));
  }

  Future<void> _refresh() async {
    final year = context.read<DocumentsFriseCubit>().state.academicYearId;
    if (year == null) return;
    // Une issue déjà lue ne masque pas ce qui a changé depuis.
    context.read<DocumentGenerationCubit>().dismiss();
    await Future.wait([
      context.read<DocumentsFriseCubit>().load(year),
      context.read<DocumentHistoryCubit>().refresh(),
      context.read<DocumentPreviewCubit>().reload(),
    ]);
  }

  /// Une génération trouvée en cours (retour sur la page, autre poste).
  void _onHistory(BuildContext context, DocumentHistoryState state) {
    final id = state.page?.runningId;
    final generation = context.read<DocumentGenerationCubit>();
    if (id != null) unawaited(generation.follow(id));
    generation.settled([for (final d in state.items) d.id]);
  }

  Future<void> _onOpened(BuildContext context, DocumentOpenState state) async {
    final l10n = AppLocalizations.of(context)!;
    final document = state.document;
    if (state.failure != null || document == null) {
      AppSnackBar.showError(
        context,
        DocumentsLook.failure(
          l10n,
          state.failure,
          ResultsUnitScope.of(context),
        ),
      );
      return;
    }
    final printable = state.printable;
    if (printable != null) {
      await showEteeloDocumentViewer(
        context,
        title: DocumentsLook.title(l10n, document),
        document: printable,
      );
      return;
    }
    final file = await DocumentsFilesDialog.show(context, document);
    if (file == null || !context.mounted) return;
    unawaited(context.read<DocumentOpenCubit>().openFile(document, file));
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (p, c) =>
            p.context?.academicYear.id != c.context?.academicYear.id,
        listener: _onYear,
      ),
      BlocListener<DocumentHistoryCubit, DocumentHistoryState>(
        listenWhen: (p, c) => p.page != c.page,
        listener: _onHistory,
      ),
      BlocListener<DocumentOpenCubit, DocumentOpenState>(
        listenWhen: (p, c) => p.ticket != c.ticket,
        listener: (context, s) => unawaited(_onOpened(context, s)),
      ),
    ],
    child: BlocBuilder<DocumentsViewCubit, DocumentsAddress>(
      builder: (context, address) => LocationParamsSync(
        current: address.toParams(),
        onLocation: _follow,
        child: PageRefreshScope(
          onRefresh: _refresh,
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DocumentsBody(
                  onRetry: _refresh,
                  onContactAdmin: () => launchUrl(
                    Uri(scheme: 'mailto', path: AppConstants.supportEmail),
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXL),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
