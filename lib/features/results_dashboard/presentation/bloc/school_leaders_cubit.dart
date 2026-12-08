import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';

enum SchoolLeadersStatus { idle, loading, ready, notClosed, failure }

class SchoolLeadersState extends Equatable {
  final SchoolLeadersStatus status;
  final String? cibleKey;
  final SchoolLeaders? leaders;
  final Failure? failure;
  final bool documentBusy;
  final PrintableDocument? document;

  /// Change à chaque PDF reçu : il s'ouvre une fois.
  final int documentSerial;
  final Failure? documentFailure;

  const SchoolLeadersState({
    this.status = SchoolLeadersStatus.idle,
    this.cibleKey,
    this.leaders,
    this.failure,
    this.documentBusy = false,
    this.document,
    this.documentSerial = 0,
    this.documentFailure,
  });

  SchoolLeadersState copyWith({
    bool? documentBusy,
    PrintableDocument? document,
    int? documentSerial,
    Failure? documentFailure,
  }) => SchoolLeadersState(
    status: status,
    cibleKey: cibleKey,
    leaders: leaders,
    failure: failure,
    documentBusy: documentBusy ?? this.documentBusy,
    document: document ?? this.document,
    documentSerial: documentSerial ?? this.documentSerial,
    documentFailure: documentFailure,
  );

  @override
  List<Object?> get props => [
    status,
    cibleKey,
    leaders,
    failure,
    documentBusy,
    documentSerial,
    documentFailure,
  ];
}

/// « Meilleurs élèves de l'école » (§5) et son PDF (pièce PE). Chaque PDF
/// consomme un numéro : un second clic pendant l'attente est ignoré.
class SchoolLeadersCubit extends Cubit<SchoolLeadersState> {
  final ResultsDashboardRepository _repository;
  String? _year;
  int _ticket = 0;

  SchoolLeadersCubit(this._repository) : super(const SchoolLeadersState());

  Future<void> load(String academicYearId, String cibleKey) async {
    final ticket = ++_ticket;
    _year = academicYearId;
    emit(
      SchoolLeadersState(
        status: SchoolLeadersStatus.loading,
        cibleKey: cibleKey,
      ),
    );
    final result = await _repository.leaders(academicYearId, cibleKey);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(
        SchoolLeadersState(
          status:
              failure is ApiValidationFailure &&
                  failure.detailCode == 'TARGET_NOT_CLOSED'
              ? SchoolLeadersStatus.notClosed
              : SchoolLeadersStatus.failure,
          cibleKey: cibleKey,
          failure: failure,
        ),
      ),
      (leaders) => emit(
        SchoolLeadersState(
          status: SchoolLeadersStatus.ready,
          cibleKey: cibleKey,
          leaders: leaders,
        ),
      ),
    );
  }

  Future<void> retry() async {
    final year = _year;
    final key = state.cibleKey;
    if (year != null && key != null) await load(year, key);
  }

  Future<void> requestPdf() async {
    final year = _year;
    final key = state.cibleKey;
    final shown =
        state.status == SchoolLeadersStatus.ready &&
        !(state.leaders?.isEmpty ?? true);
    if (year == null || key == null || !shown || state.documentBusy) return;
    emit(state.copyWith(documentBusy: true));
    final result = await _repository.leadersPdf(year, key);
    if (isClosed) return;
    // Une autre cible entre-temps : ce PDF ne répond plus à rien.
    if (state.cibleKey != key) {
      emit(state.copyWith(documentBusy: false));
      return;
    }
    result.fold(
      (failure) =>
          emit(state.copyWith(documentBusy: false, documentFailure: failure)),
      (document) => emit(
        state.copyWith(
          documentBusy: false,
          document: document,
          documentSerial: state.documentSerial + 1,
        ),
      ),
    );
  }
}
