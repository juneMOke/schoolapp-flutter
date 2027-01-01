import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_local_dashboard.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_settings_dao.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_repository.dart';

/// Prépare le tableau de bord calculé par la tablette : le fichier local, le
/// jour de l'école, le début de l'année scolaire et le droit de voir les
/// pièces.
///
/// Un fichier jamais descendu rend l'erreur réseau : zéro agent serait faux.
class HrLocalDashboardReader {
  final StaffRepository _staff;
  final StaffAttendanceSettingsDao _schoolYears;
  final CurrentUserContext _currentUser;
  final CurrentPermissions _permissions;
  final DateTime Function() _now;

  const HrLocalDashboardReader({
    required StaffRepository staff,
    required StaffAttendanceSettingsDao schoolYears,
    required CurrentUserContext currentUser,
    required CurrentPermissions permissions,
    DateTime Function() now = DateTime.now,
  }) : _staff = staff,
       _schoolYears = schoolYears,
       _currentUser = currentUser,
       _permissions = permissions,
       _now = now;

  Future<Either<Failure, HrLocalDashboard>> read() async {
    final file = await _staff.loadFile();
    return file.fold((failure) async => Left(failure), (snapshot) async {
      if (!snapshot.hasEverSynced) {
        return const Left(NetworkFailure('Aucune connexion.'));
      }
      try {
        final year = await _schoolYears.currentSchoolYear(
          _currentUser.schoolId ?? '',
        );
        return Right(
          HrLocalDashboard.of(
            snapshot,
            today: _dayOf(SchoolTime.today(_now())),
            yearStart: year?.start,
            // Un ensemble de droits inconnu ne vaut pas permission : sans les
            // pièces, tous les dossiers sembleraient incomplets.
            documentsVisible:
                _permissions.permissions?.contains(Perm.hrDocumentRead.wire) ??
                false,
          ),
        );
      } catch (e) {
        return Left(StorageFailure('Tableau de bord local : $e'));
      }
    });
  }

  static String _dayOf(DateTime day) => day.toIso8601String().substring(0, 10);
}
