import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_documents.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_v1_wire.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_wire.dart';
import 'package:school_app_flutter/features/palmares/data/resultats_editions_api.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

class PalmaresRepositoryImpl implements PalmaresRepository {
  final ResultatsEditionsApi _api;
  final ConnectivityService _connectivity;

  const PalmaresRepositoryImpl({
    required ResultatsEditionsApi api,
    required ConnectivityService connectivity,
  }) : _api = api,
       _connectivity = connectivity;

  static const _offline = NetworkFailure('Aucune connexion.');

  @override
  Future<Either<Failure, PalmaresProclamation>> proclamation(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(
    () async => PalmaresV1Wire.proclamation(
      await _api.proclamation(question.toQuery(academicYearId)),
    ),
  );

  @override
  Future<Either<Failure, Palmares>> grid(PalmaresQuery query) => _online(
    () async => PalmaresWire.parse(await _api.palmares(query.toQuery())),
  );

  @override
  Future<Either<Failure, PalmaresBranches>> branches(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(
    () async => PalmaresV1Wire.branches(
      await _api.branches(question.toQuery(academicYearId)),
    ),
  );

  @override
  Future<Either<Failure, PalmaresLeaders>> leaders(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(
    () async => PalmaresV1Wire.leaders(
      await _api.leaders(question.toQuery(academicYearId)),
    ),
  );

  @override
  Future<Either<Failure, PrintableDocument>> proclamationPdf(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(() => _api.proclamationPdf(question.toQuery(academicYearId)));

  @override
  Future<Either<Failure, PrintableDocument>> gridPdf(
    PalmaresQuery query,
    PalmaresGridDisplay affichage,
  ) => _online(() => _api.palmaresPdf(query.toPdfQuery(affichage)));

  @override
  Future<Either<Failure, PrintableDocument>> leadersPdf(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(() => _api.leadersPdf(question.toQuery(academicYearId)));

  @override
  Future<Either<Failure, PrintableDocument>> branchesPdf(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(() => _api.branchesPdf(question.toQuery(academicYearId)));

  @override
  Future<Either<Failure, ClassResultsSpreadsheet>> proclamationXlsx(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(() => _api.proclamationXlsx(question.toQuery(academicYearId)));

  /// Sans réseau, on ne tente rien : la tablette attendrait le délai HTTP.
  Future<Either<Failure, T>> _online<T>(Future<T> Function() call) async {
    if (!await _connectivity.isOnline()) return const Left(_offline);
    return guardOnline(call);
  }
}
