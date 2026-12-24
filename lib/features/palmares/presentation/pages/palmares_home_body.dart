import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_no_classroom.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_documents.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_first_classroom.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_content.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/class_results_content.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_sheet_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_view_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/banner/palmares_hero.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_dashboard_address.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_plain.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le corps de la page : le bandeau, puis l'onglet ouvert. Tient les gestes
/// qui changent la question (classe, temps, élève).
class PalmaresHomeBody extends StatefulWidget {
  /// « Contacter l'administrateur » (accès refusé).
  final VoidCallback onContactAdmin;

  const PalmaresHomeBody({super.key, required this.onContactAdmin});

  @override
  State<PalmaresHomeBody> createState() => _PalmaresHomeBodyState();
}

class _PalmaresHomeBodyState extends State<PalmaresHomeBody> {
  bool _choosing = false;

  static bool _allowed(BuildContext context, Perm perm) =>
      PermissionGate.allowsAccess(context, ModuleAccess([perm]));

  void _ask(String? classroomId, String? cible) {
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year == null || classroomId == null) return;
    context.read<PalmaresSheetCubit>().clear();
    unawaited(
      context.read<PalmaresProclamationCubit>().load(
        year,
        ResultsQuestion(
          cibleKey: cible,
          scope: ResultsScope.classroom,
          scopeId: classroomId,
        ),
      ),
    );
  }

  void _classroom(String id) =>
      _ask(id, context.read<PalmaresProclamationCubit>().state.shownCible);

  void _cible(String key) =>
      _ask(context.read<PalmaresProclamationCubit>().state.classroomId, key);

  void _student(String classroomId, String studentId) => unawaited(
    context.read<PalmaresSheetCubit>().open((
      classroomId: classroomId,
      studentId: studentId,
      cibleKey: context.read<PalmaresProclamationCubit>().state.shownCible,
    )),
  );

  /// Un lien sans classe (tableau de bord, menu) ouvre la première de son
  /// périmètre, sur le temps qu'il nomme.
  void _chooseClassroom(ResultsScopeCatalog catalog) {
    if (_choosing || catalog.classrooms.isEmpty) return;
    final page = context.read<PalmaresProclamationCubit>().state;
    if (page.classroomId != null &&
        context.read<PalmaresViewCubit>().state.origin == null) {
      return;
    }
    _choosing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _choosing = false;
      if (!mounted) return;
      final views = context.read<PalmaresViewCubit>();
      final view = views.state;
      final current = context
          .read<PalmaresProclamationCubit>()
          .state
          .classroomId;
      if (current != null && view.origin == null) return;
      views.settle();
      _ask(palmaresFirstClassroom(catalog, view.origin), view.cibleKey);
    });
  }

  void _print(PalmaresProclamationState state, CashReportFormat format) {
    final year = state.academicYearId;
    final header = state.proclamation?.entete.base;
    if (year == null || header == null) return;
    unawaited(
      openPalmaresProclamation(
        context,
        academicYearId: year,
        question: header.question,
        title: AppLocalizations.of(
          context,
        )!.rplHeaderTitle(header.scopeLibelle, header.cibleLibelle),
        format: format,
      ),
    );
  }

  void _openEntry() => context.go(
    AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsSaisieId),
  );

  void _openClosing() => context.go(
    Uri(
      path: AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsTableauId),
      queryParameters: {
        ResultsDashboardAddress.viewParam: ResultsTab.closing.word,
      },
    ).toString(),
  );

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ClassroomOfflineBloc, ClassroomOfflineState>(
        buildWhen: (p, c) =>
            p.classrooms != c.classrooms ||
            p.classroomsStatus != c.classroomsStatus,
        builder: (context, rooms) {
          final year = context.watch<AcademicYearContextBloc>().state.context;
          final catalog = ResultsScopeCatalog.of(year, rooms.classrooms);
          return BlocBuilder<PalmaresViewCubit, PalmaresViewState>(
            builder: (context, view) {
              _chooseClassroom(catalog);
              return BlocBuilder<
                PalmaresProclamationCubit,
                PalmaresProclamationState
              >(
                builder: (context, state) => state.classroomId == null
                    ? PalmaresNoClassroom(
                        rooms: rooms,
                        catalog: catalog,
                        academicYearId: year?.academicYear.id,
                      )
                    : _page(state, view, catalog),
              );
            },
          );
        },
      );

  Widget _page(
    PalmaresProclamationState state,
    PalmaresViewState view,
    ResultsScopeCatalog catalog,
  ) {
    final p = state.proclamation;
    final failure = p == null ? state.failure : null;
    const gap = SizedBox(height: AppDimensions.rdHeroGap);
    // Un droit manquant ou une panne : le titre seul. Partout ailleurs, le
    // bandeau reste, et avec lui le choix d'une autre classe.
    final plain = switch (failure) {
      UnauthorizedFailure() ||
      InvalidCredentialsFailure() ||
      ServerFailure() => true,
      _ => false,
    };
    if (failure != null && plain) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsHeroPlain(title: AppLocalizations.of(context)!.palmaresTitle),
          gap,
          _error(failure),
        ],
      );
    }
    final room = state.classroomId!;
    final block = p?.block(room);
    final prizes = _allowed(context, Perm.academicsStatsRead);
    final tab = view.tab == PalmaresTab.prizes && !prizes
        ? PalmaresTab.proclamation
        : view.tab;
    final entry = _allowed(context, Perm.academicsGradeEnter)
        ? _openEntry
        : null;
    final proclaim =
        p != null &&
        block != null &&
        block.classes.isNotEmpty &&
        !p.entete.provisoire;
    return ResultsBoardText(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PalmaresHero(
            proclamation: p,
            catalog: catalog,
            classroomId: room,
            tab: tab,
            showPrizes: prizes,
            onTab: context.read<PalmaresViewCubit>().open,
            onClassroom: _classroom,
            onCible: _cible,
            onCeremony: proclaim
                ? () => openPalmaresCeremony(context, p, block)
                : null,
            onPrint: () => _print(state, CashReportFormat.pdf),
            onExport: () => _print(state, CashReportFormat.xlsx),
            onEntry: entry,
            onClosing: prizes ? _openClosing : null,
          ),
          gap,
          if (failure != null)
            _error(failure)
          else if (p == null || block == null)
            const ClassResultsLoading()
          else
            PalmaresContent(
              academicYearId: state.academicYearId ?? '',
              proclamation: p,
              block: block,
              tab: tab,
              prizes: view.prizes,
              generation: state.generation,
              onPrizes: context.read<PalmaresViewCubit>().award,
              onStudent: _student,
              onEntry: entry,
            ),
        ],
      ),
    );
  }

  Widget _error(Failure failure) => ClassResultsErrorState(
    failure: failure,
    onRetry: () => unawaited(context.read<PalmaresProclamationCubit>().retry()),
    onReconnect: () =>
        context.read<AuthBloc>().add(const AuthLogoutRequested()),
    onContactAdmin: widget.onContactAdmin,
  );
}
