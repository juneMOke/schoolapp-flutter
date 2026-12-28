import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';

/// Ce que la page montre sous son bandeau.
sealed class ClassDashView {
  const ClassDashView();

  /// Une seule règle pour les quatre sources : droit, année, lecture commune,
  /// synchronisation.
  factory ClassDashView.of({
    required bool allowed,
    required AcademicYearContextState year,
    required ClassesBoardState board,
    required SyncStatusState? sync,
  }) {
    if (!allowed) return const ClassDashFailed(EteeloErrorType.forbidden);
    if (!year.hasData) return _withoutYear(year, sync);
    switch (board.status) {
      case ClassesBoardStatus.loading:
        return const ClassDashLoading();
      case ClassesBoardStatus.failure:
        return ClassDashFailed(
          EteeloErrorType.fromFailure(board.failure),
          board.failure,
        );
      case ClassesBoardStatus.ready:
        final figures = ClassDashFigures.of(board.board!);
        if (figures.classCount > 0) return ClassDashReady(figures);
        // Une tablette jamais synchronisée n'est pas une école sans classe.
        if (!(board.scope?.isCurrent ?? true) || sync == null) {
          return const ClassDashNothing();
        }
        return _emptyTablet(sync);
    }
  }

  static ClassDashView _withoutYear(
    AcademicYearContextState year,
    SyncStatusState? sync,
  ) {
    if (year.status != AcademicYearContextLoadStatus.failure) {
      return const ClassDashLoading();
    }
    if (year.sessionExpired) {
      return const ClassDashFailed(EteeloErrorType.unauthorized);
    }
    if (year.insufficientPermissions) {
      return const ClassDashFailed(EteeloErrorType.forbidden);
    }
    if (year.schoolNotProvisioned) return const ClassDashNothing();
    return ClassDashFailed(
      sync?.status == SyncStatus.offline
          ? EteeloErrorType.network
          : EteeloErrorType.server,
    );
  }

  static ClassDashView _emptyTablet(SyncStatusState sync) {
    if (sync.lastSyncAtMs != null) return const ClassDashNothing();
    return switch (sync.status) {
      SyncStatus.offline => const ClassDashFailed(EteeloErrorType.network),
      SyncStatus.syncing => const ClassDashLoading(),
      _ => const ClassDashNothing(),
    };
  }
}

class ClassDashLoading extends ClassDashView {
  const ClassDashLoading();
}

class ClassDashNothing extends ClassDashView {
  const ClassDashNothing();
}

class ClassDashFailed extends ClassDashView {
  final EteeloErrorType type;
  final Failure? failure;

  const ClassDashFailed(this.type, [this.failure]);
}

class ClassDashReady extends ClassDashView {
  final ClassDashFigures figures;

  const ClassDashReady(this.figures);
}
