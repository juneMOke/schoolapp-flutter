import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';

/// Le brouillon de création du compte connecté — un seul par compte et par
/// école, jamais montré à un autre : il peut porter un salaire.
abstract class StaffCreationDraftRepository {
  /// `null` : aucun brouillon, ou un brouillon devenu illisible.
  Future<Either<Failure, StaffCreationDraft?>> load();

  Future<Either<Failure, Unit>> save(StaffCreationDraft draft);

  Future<Either<Failure, Unit>> clear();
}
