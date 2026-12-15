import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_api.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_overview_wire.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_rhythm_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

class EnrollmentDashboardRepositoryImpl
    implements EnrollmentDashboardRepository {
  final EnrollmentDashboardApi _api;
  final EnrollmentDashboardCacheDao _cache;
  final FirstEnrollmentRepository? _firstEnrollment;
  final CurrentUserContext _currentUser;
  final ConnectivityService _connectivity;
  final DateTime Function() _now;

  EnrollmentDashboardRepositoryImpl({
    required EnrollmentDashboardApi api,
    required EnrollmentDashboardCacheDao cache,
    required CurrentUserContext currentUser,
    required ConnectivityService connectivity,
    FirstEnrollmentRepository? firstEnrollment,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _cache = cache,
       _firstEnrollment = firstEnrollment,
       _currentUser = currentUser,
       _connectivity = connectivity,
       _now = now;

  String get _schoolId => _currentUser.schoolId ?? '';

  @override
  Future<Either<Failure, EnrollmentOverview>> overview(
    String academicYearId,
  ) async {
    Future<Either<Failure, EnrollmentOverview>> offline(Failure f) async {
      try {
        final photo = await _cache.read(
          schoolId: _schoolId,
          academicYearId: academicYearId,
        );
        if (photo == null) return Left(f);
        return Right(EnrollmentOverviewWire.fromJson(photo).cached());
      } catch (_) {
        // Une photo illisible ne vaut pas mieux que pas de photo.
        return Left(f);
      }
    }

    // Pré-garde, pas verdict : la radio « up » ne prouve pas la joignabilité.
    if (!await _connectivity.isOnline()) {
      return offline(const NetworkFailure('Aucune connexion.'));
    }

    final Map<String, dynamic> json;
    final EnrollmentOverview value;
    try {
      json = await _api.overview();
      value = EnrollmentOverviewWire.fromJson(json);
    } on DioException catch (e) {
      if (e.error is NetworkFailure) return offline(e.error as NetworkFailure);
      if (e.error is Failure) return Left(e.error as Failure);
      // Sans réponse : une coupure. Avec une réponse non classée, c'est une
      // erreur, qu'une vieille photo masquerait.
      if (e.response == null) {
        return offline(const NetworkFailure('Network error occurred'));
      }
      return guardOnline<EnrollmentOverview>(() => Future.error(e));
    } catch (_) {
      return const Left(ServerFailure('Vue d’ensemble illisible.'));
    }

    try {
      // Rangée sous l'année que le serveur a servie : une photo ne passe
      // jamais pour celle d'une autre année.
      await _cache.write(
        schoolId: _schoolId,
        academicYearId: value.academicYearId,
        payload: json,
        fetchedAt: _now(),
      );
    } catch (_) {
      // La photo est un confort : son échec ne coûte pas l'écran.
    }
    return Right(value);
  }

  /// Les brouillons que Première inscription montre (avenant U8) : son
  /// périmètre R1 compris — en module Réinscription, un brouillon d'ancien
  /// élève n'y est pas. Sans elle (tests), le compte brut de la tablette.
  @override
  Future<int> deviceDrafts(String academicYearId) async {
    final firstEnrollment = _firstEnrollment;
    if (firstEnrollment != null) {
      final loaded = await firstEnrollment.load(academicYearId);
      return loaded.fold(
        (_) => 0,
        (snapshot) => snapshot.rows.where((r) => r.isDraft).length,
      );
    }
    try {
      return await _cache.countDeviceDrafts(academicYearId);
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<Either<Failure, EnrollmentRhythm>> rhythm(RhythmPeriod period) =>
      guardOnline(
        () async => EnrollmentRhythmWire.rhythmFromJson(
          await _api.rhythm(period.toQuery()),
        ),
      );

  @override
  Future<Either<Failure, ReenrollmentOverview?>> reenrollment() async {
    final result = await guardOnline(
      () async =>
          EnrollmentRhythmWire.reenrollmentFromJson(await _api.reenrollment()),
    );
    return result.fold(
      // 404 REENROLLMENT_MODULE_DISABLED ou NO_PREVIOUS_YEAR : rien à suivre.
      (f) => f is NotFoundFailure ? const Right(null) : Left(f),
      Right.new,
    );
  }

  @override
  Future<Either<Failure, PendingReenrollmentPage>> pendingReenrollment(
    PendingReenrollmentQuery query,
  ) => guardOnline(
    () async => EnrollmentRhythmWire.pendingFromJson(
      await _api.pendingReenrollment(query.toQuery()),
    ),
  );

  @override
  Future<Either<Failure, CashReportFile>> classesExport(
    CashReportFormat format,
  ) => guardOnline(() => _api.classesExport(format));
}
