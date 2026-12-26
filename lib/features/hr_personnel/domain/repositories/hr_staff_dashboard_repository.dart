import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_list_report.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';

/// Le tableau de bord du personnel : chiffres, liste et PDF du serveur, sur les
/// mêmes critères. Sans réseau, chiffres et liste sont calculés par la
/// tablette sur son fichier du personnel ; le PDF attend le réseau.
abstract class HrStaffDashboardRepository {
  Future<Either<Failure, HrStaffStats>> stats();

  /// [page] à partir de 0.
  Future<Either<Failure, HrStaffMembersPage>> members(
    HrRosterQuery query, {
    required int page,
  });

  /// Les agents de [query], **tous** : ni page ni taille.
  Future<Either<Failure, HrStaffListReport>> report(HrRosterQuery query);
}
