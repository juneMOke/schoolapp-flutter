import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_states.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_verdicts.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/class_lists_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/pages/lists_body.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/pages/lists_location.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/bootstrap_context_error.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Classes ▸ Listes d'élèves. Se lit sur la tablette, même hors ligne ; seuls
/// les documents et le titulaire demandent le serveur.
class ClassListsPage extends StatelessWidget {
  /// Le jour des âges, remplaçable dans un test.
  final DateTime Function() now;
  final Widget Function(CashReportFile file)? pdfPreviewBuilder;

  const ClassListsPage({
    super.key,
    this.now = DateTime.now,
    this.pdfPreviewBuilder,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ClassListsCubit>(),
    child: PermissionAware(
      builder: (_) =>
          _ClassListsScreen(now: now, pdfPreviewBuilder: pdfPreviewBuilder),
    ),
  );
}

class _ClassListsScreen extends StatefulWidget {
  final DateTime Function() now;
  final Widget Function(CashReportFile file)? pdfPreviewBuilder;

  const _ClassListsScreen({required this.now, required this.pdfPreviewBuilder});

  @override
  State<_ClassListsScreen> createState() => _ClassListsScreenState();
}

class _ClassListsScreenState extends State<_ClassListsScreen> {
  bool _synced = false;

  AcademicYear? get _year =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<AcademicYearContextBloc>();
      if (bloc.state.context == null) {
        bloc.add(const AcademicYearContextRequested());
      } else {
        _open();
      }
    });
  }

  /// Les droits ont changé : l'enseignant, lui, ne voit que ses classes. Sans
  /// effet si la portée est la même.
  @override
  void didUpdateWidget(covariant _ClassListsScreen old) {
    super.didUpdateWidget(old);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open();
    });
  }

  /// Lit la tablette, et demande une descente une seule fois par montage.
  void _open() {
    final year = _year;
    if (year == null) return;
    context.read<ClassesBoardCubit>().open(
      ClassesBoardScope(
        academicYearId: year.id,
        ownClassesOnly: ListsEnv.rightsOf(context).ownClassesOnly,
      ),
    );
    if (_synced) return;
    _synced = true;
    _sync();
  }

  void _sync() =>
      context.read<ClassroomOfflineBloc>().add(const ClassroomsSyncRequested());

  Future<void> _refresh() async {
    if (_year == null) {
      context.read<AcademicYearContextBloc>().add(
        const AcademicYearContextRequested(),
      );
      return;
    }
    _sync();
    await context.read<ClassesBoardCubit>().refresh();
  }

  void _logout() => context.read<AuthBloc>().add(const AuthLogoutRequested());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TightTextTheme(
      child: BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (p, c) =>
            c.context != null &&
            p.context?.academicYear.id != c.context?.academicYear.id,
        listener: (_, _) => _open(),
        child: ListsVerdicts(
          child: PageRefreshScope(
            refreshOnSynced: true,
            onRefresh: _refresh,
            child: DashboardMotionScope(
              motion: DashboardMotion.v21,
              child: AppPageBackground(
                width: PageContentWidth.wide,
                scrollable: true,
                appBar: ShellChrome.wraps(context)
                    ? null
                    : ModuleTopBar(
                        eyebrow: l10n.clsListEyebrow,
                        title: l10n.clsListTitle,
                      ),
                child: BlocBuilder<ClassListsCubit, ClassListsState>(
                  builder: (context, view) =>
                      ListsLocation(state: view, child: _content(view)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ClassListsState view) {
    final context = this.context;
    final years = context.watch<AcademicYearContextBloc>().state;
    final year = years.context?.academicYear;
    if (year == null) {
      return years.status == AcademicYearContextLoadStatus.failure
          ? BootstrapContextError(onLogout: _logout)
          : const ListsSkeleton();
    }
    final read = context.watch<ClassesBoardCubit>().state;
    final board = read.board;
    if (read.status == ClassesBoardStatus.failure) {
      return ListsErrorState(
        failure: read.failure,
        onRetry: _refresh,
        onReconnect: _logout,
      );
    }
    if (board == null) return const ListsSkeleton();
    final rights = ListsEnv.rightsOf(context);
    if (board.classes.isEmpty) return _nothing(rights.ownClassesOnly);
    return ListsBody(
      board: board,
      view: view,
      env: ListsEnv(
        academicYearId: year.id,
        yearName: year.name,
        today: widget.now(),
        personal: rights.personal,
        ownClassesOnly: rights.ownClassesOnly,
        canSetTeacher: rights.canSetTeacher,
        pdfPreviewBuilder: widget.pdfPreviewBuilder,
      ),
    );
  }

  /// Vide parce que l'école n'a pas de classe, ou parce que la tablette n'a
  /// encore rien reçu : ce n'est pas la même phrase.
  Widget _nothing(bool ownClassesOnly) {
    if (ListsEnv.watchOffline(context)) {
      return ListsErrorState(
        failure: const NetworkFailure(),
        onRetry: _refresh,
        onReconnect: _logout,
      );
    }
    return switch (context.watch<ClassroomOfflineBloc>().state.syncStatus) {
      ClassroomStatus.initial ||
      ClassroomStatus.loading => const ListsSkeleton(),
      ClassroomStatus.failure => ListsErrorState(
        failure: const ServerFailure('Descente des classes en échec'),
        onRetry: _refresh,
        onReconnect: _logout,
      ),
      _ => ListsEmpty(ownClassesOnly: ownClassesOnly),
    };
  }
}
