import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/new_school.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';

abstract interface class MySchoolsRepository {
  /// Les écoles du compte ; sans réseau, la dernière liste lue ici.
  Future<Either<Failure, Dated<MySchools>>> schools();

  /// La copie de l'appareil seule, sans attendre le serveur.
  Future<Dated<MySchools>?> savedSchools();

  Future<Either<Failure, Dated<SchoolsDashboard>>> dashboard(
    CollectionPeriod period, {
    String? province,
  });

  Future<Dated<SchoolsDashboard>?> savedDashboard(
    CollectionPeriod period, {
    String? province,
  });

  Future<Either<Failure, Dated<SchoolFigures>>> school(
    String id,
    CollectionPeriod period,
  );

  /// Crée une école et sa direction ; rend son identifiant.
  Future<Either<Failure, String>> createSchool(NewSchool school);
}
