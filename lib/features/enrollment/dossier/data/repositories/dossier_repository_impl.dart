import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart' show Clock;
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_bus.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_signals.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_edit_columns.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_save_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/repositories/dossier_view_loader.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';

/// Lecture et enregistrement du dossier v2, 100 % locaux.
class DossierRepositoryImpl implements DossierRepository {
  final DossierViewLoader _loader;
  final DossierSaveDao _saveDao;
  final EnrollmentReadDao _readDao;
  final DossierChangeBus _bus;
  final DossierChangeSignals _signals;
  final CurrentUserContext? _currentUser;
  final IdGenerator _idGenerator;
  final Clock _now;

  /// Envoi opportuniste après un enregistrement (n'attend pas l'accusé).
  final Future<void> Function()? _flush;

  DossierRepositoryImpl({
    required DossierViewLoader loader,
    required DossierSaveDao saveDao,
    required EnrollmentReadDao readDao,
    required DossierChangeBus bus,
    required DossierChangeSignals signals,
    CurrentUserContext? currentUser,
    required IdGenerator idGenerator,
    required Clock now,
    Future<void> Function()? flush,
  }) : _loader = loader,
       _saveDao = saveDao,
       _readDao = readDao,
       _bus = bus,
       _signals = signals,
       _currentUser = currentUser,
       _idGenerator = idGenerator,
       _now = now,
       _flush = flush;

  @override
  Future<Either<Failure, DossierView>> load(String enrollmentId) async {
    try {
      final view = await _loader.load(enrollmentId);
      return view == null
          ? const Left(NotFoundFailure('Dossier introuvable sur la tablette'))
          : Right(view);
    } catch (e) {
      return Left(StorageFailure('Lecture du dossier impossible : $e'));
    }
  }

  @override
  Stream<void> changes(String enrollmentId) async* {
    // L'élève d'abord : la photo s'annonce par élève.
    final detail = await _readDao.getDetail(enrollmentId);
    yield* _signals.of(enrollmentId, studentId: detail?.student.id);
  }

  @override
  Future<Either<Failure, Unit>> save(DossierEdit edit) async {
    if (edit.sections.contains(DossierSection.identity) &&
        !edit.identity.hasNames) {
      return const Left(ValidationFailure('Nom et post-nom requis'));
    }
    final invalid = DossierEditColumns.guardianPhoneIssue(edit);
    if (invalid != null) return Left(ValidationFailure(invalid));
    final now = _now();
    try {
      await _saveDao.save(
        enrollmentId: edit.enrollmentId,
        sections: DossierEditColumns.sectionWires(edit),
        studentColumns: DossierEditColumns.student(edit),
        enrollmentColumns: DossierEditColumns.enrollment(edit),
        guardians: DossierEditColumns.guardians(
          edit,
          nowMs: now,
          newId: _idGenerator.newId,
        ),
        nowMs: now,
        authorId: _currentUser?.uid,
      );
    } on DossierNotEditableException {
      return const Left(
        ValidationFailure('Dossier non modifiable : brouillon ou annulé'),
      );
    } on ParentPhoneConflictException catch (e) {
      return Left(
        DuplicateParentPhoneFailure(
          e.phoneNumber,
          existingParentId: e.existingParentId,
        ),
      );
    } on AmbiguousEmergencyContactException {
      return const Left(AmbiguousEmergencyContactFailure());
    } on GuardianInputContradictionException catch (e) {
      return Left(GuardianInputContradictionFailure(e.code, phone: e.phone));
    } catch (e) {
      return Left(StorageFailure('Enregistrement du dossier impossible : $e'));
    }
    _bus.emit({edit.enrollmentId});
    final flush = _flush;
    if (flush != null) unawaited(flush());
    return const Right(unit);
  }
}
