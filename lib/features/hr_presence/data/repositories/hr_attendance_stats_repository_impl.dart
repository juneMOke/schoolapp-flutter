import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_presence.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_overview_model.dart';
import 'package:school_app_flutter/features/hr_presence/data/local/hr_local_presence_reader.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:retrofit/retrofit.dart' show HttpResponse;
import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/documents/data/utils/editique_failure_mapper.dart';
import 'package:school_app_flutter/features/hr_presence/data/hr_attendance_report_mapper.dart';
import 'package:school_app_flutter/features/hr_presence/data/hr_attendance_stats_api.dart';
import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_agent_model.dart';
import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_dashboard_model.dart';
import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_json.dart';
import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_profiles_model.dart';
import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_recap_model.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_report.dart';
import 'package:school_app_flutter/features/hr_presence/domain/repositories/hr_attendance_stats_repository.dart';

/// Les statistiques de présence : le serveur quand tout est envoyé ; hors
/// ligne, ou s'il reste un pointage en file, le calcul de la tablette, annoncé
/// comme tel ([HrPresenceSource.tablet]). Les deux ne se mêlent jamais. Le PDF,
/// lui, reste en ligne.
class HrAttendanceStatsRepositoryImpl implements HrAttendanceStatsRepository {
  final HrAttendanceStatsApi _api;
  final ConnectivityService _connectivity;
  final Map<String, dynamic> _requiredAuth;
  final HrLocalPresenceReader _local;

  const HrAttendanceStatsRepositoryImpl({
    required HrAttendanceStatsApi api,
    required ConnectivityService connectivity,
    required Map<String, dynamic> requiredAuth,
    required HrLocalPresenceReader local,
  }) : _api = api,
       _connectivity = connectivity,
       _requiredAuth = requiredAuth,
       _local = local;

  @override
  Future<Either<Failure, HrAttendanceDashboard>> dashboard(
    DashboardWindow window,
  ) => _read(
    () async => HrAttendanceDashboardModel.fromJson(
      HrAttendanceJson.map(
        await _api.getDashboard(
          _requiredAuth,
          _day(window.from),
          _day(window.to),
        ),
      ),
    ),
    onTablet: (local) =>
        local.dashboard(from: _day(window.from), to: _day(window.to)),
  );

  @override
  Future<Either<Failure, HrAttendanceOverview>> overview() => _read(
    () async => HrAttendanceOverviewModel.fromJson(
      HrAttendanceJson.map(await _api.getOverview(_requiredAuth)),
    ),
    onTablet: (local) => local.overview(),
  );

  @override
  Future<Either<Failure, HrAttendanceAgentMonth>> agentMonth(
    String staffMemberId, {
    required String month,
  }) => _read(
    () async => HrAttendanceAgentModel.monthFromJson(
      HrAttendanceJson.map(
        await _api.getAgentMonth(_requiredAuth, staffMemberId, month),
      ),
    ),
    onTablet: (local) => local.agentMonth(staffMemberId, month),
  );

  @override
  Future<Either<Failure, HrAttendanceAgentYear>> agentYear(
    String staffMemberId,
  ) => _read(
    () async => HrAttendanceAgentModel.yearFromJson(
      HrAttendanceJson.map(
        await _api.getAgentYear(_requiredAuth, staffMemberId),
      ),
    ),
    onTablet: (local) => local.agentYear(staffMemberId),
  );

  @override
  Future<Either<Failure, HrAttendanceProfiles>> profiles(
    HrProfileScope scope,
  ) => _read(
    () async => HrAttendanceProfilesModel.fromJson(
      HrAttendanceJson.map(
        await _api.getProfiles(
          _requiredAuth,
          scope.month,
          scope.isYear ? AppConstants.hrAttendanceProfilesYearScope : null,
        ),
      ),
    ),
    onTablet: (local) => local.profiles(scope),
  );

  @override
  Future<Either<Failure, HrAttendanceRecap>> recap(String month) => _read(
    () async => HrAttendanceRecapModel.fromJson(
      HrAttendanceJson.map(await _api.getRecap(_requiredAuth, month)),
    ),
    onTablet: (local) => local.recap(month),
  );

  @override
  Future<Either<Failure, HrAttendanceReport>> report(
    DashboardWindow window, {
    String search = '',
  }) => _document(
    () => _api.getReport(
      _requiredAuth,
      _day(window.from),
      _day(window.to),
      _search(search),
      // Le délai de guichet expirerait pendant le rendu, et l'appel suivant
      // tomberait sur le 429 d'un rendu qu'on croirait abandonné.
      Options(receiveTimeout: AppConstants.hrAttendanceReportTimeout),
    ),
  );

  @override
  Future<Either<Failure, HrAttendanceReport>> profilesReport(
    HrProfileScope scope, {
    String search = '',
    StaffCategory? category,
    PresenceProfile? profile,
  }) => _document(
    () => _api.getProfilesReport(
      _requiredAuth,
      scope.month,
      scope.isYear ? AppConstants.hrAttendanceProfilesYearScope : null,
      _search(search),
      category?.wire,
      profile?.wire,
      Options(receiveTimeout: AppConstants.hrAttendanceReportTimeout),
    ),
    fallbackFileName: _profilesFileName,
  );

  @override
  Future<Either<Failure, HrAttendanceReport>> agentSheet(
    String staffMemberId, {
    String? month,
  }) => _document(
    () => month == null
        ? _api.getAgentYearSheet(_requiredAuth, staffMemberId)
        : _api.getAgentMonthSheet(_requiredAuth, staffMemberId, month),
    fallbackFileName: _sheetFileName,
  );

  static const _profilesFileName = 'fiche-individuelle-personnel.pdf';
  static const _sheetFileName = 'fiche-presence.pdf';

  /// Une recherche blanche ne part pas : le PDF couvre tout le monde.
  static String? _search(String search) {
    final trimmed = search.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Un PDF de présence : le réseau d'abord, puis la lecture commune.
  Future<Either<Failure, HrAttendanceReport>> _document(
    Future<HttpResponse<Uint8List>> Function() call, {
    String? fallbackFileName,
  }) async {
    if (!await _connectivity.isOnline()) {
      return const Left(NetworkFailure('Aucune connexion.'));
    }
    try {
      final response = await call();
      return fallbackFileName == null
          ? HrAttendanceReportMapper.map(response)
          : HrAttendanceReportMapper.map(
              response,
              fallbackFileName: fallbackFileName,
            );
    } on DioException catch (e) {
      // Le message du serveur porte l'information utile (429, 400, 403) et
      // l'intercepteur l'écrase.
      return Left(EditiqueFailureMapper.fromDioException(e));
    } catch (_) {
      // Rien à réconcilier : une FP scellée se resert à l'identique, une
      // pièce horodatée ou un provisoire se redemande.
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }

  /// `AAAA-MM-JJ` d'une borne : un jour civil, sans heure ni fuseau.
  static String _day(DateTime day) => SchoolDayCalendar.dayOf(day);

  Future<Either<Failure, T>> _read<T>(
    Future<T> Function() call, {
    required Either<Failure, T> Function(HrLocalPresence local) onTablet,
  }) async {
    Future<Either<Failure, T>> tablet() async =>
        (await _local.read()).fold(Left.new, onTablet);
    // Le serveur ne compte pas ce qui attend encore son envoi.
    if (await _local.hasUnsent()) return tablet();
    if (!await _connectivity.isOnline()) return tablet();
    try {
      return Right(await call());
    } on DioException catch (e) {
      final failure = e.error;
      if (failure is NetworkFailure) return tablet();
      if (failure is Failure) return Left(failure);
      return e.response == null
          ? tablet()
          : const Left(ServerFailure('Unexpected response'));
    } catch (_) {
      // Une réponse illisible est une erreur, pas un tableau de bord vide.
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }
}
