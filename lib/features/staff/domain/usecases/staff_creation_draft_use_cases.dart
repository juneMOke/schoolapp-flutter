import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_creation_draft_repository.dart';

/// Relit la création interrompue du compte connecté.
class LoadStaffCreationDraftUseCase {
  final StaffCreationDraftRepository _repository;

  const LoadStaffCreationDraftUseCase(this._repository);

  Future<Either<Failure, StaffCreationDraft?>> call() => _repository.load();
}

/// Garde la création en cours sur la tablette.
class SaveStaffCreationDraftUseCase {
  final StaffCreationDraftRepository _repository;

  const SaveStaffCreationDraftUseCase(this._repository);

  Future<Either<Failure, Unit>> call(StaffCreationDraft draft) =>
      _repository.save(draft);
}

/// Oublie la création : enregistrée, ou abandonnée.
class ClearStaffCreationDraftUseCase {
  final StaffCreationDraftRepository _repository;

  const ClearStaffCreationDraftUseCase(this._repository);

  Future<Either<Failure, Unit>> call() => _repository.clear();
}
