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
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';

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

  /// Relit le journal du dossier juste après l'envoi : reçue par le serveur,
  /// la modification n'est plus « en attente » ici ; sans cette lecture, elle
  /// quitterait l'historique jusqu'à la synchronisation suivante.
  final Future<void> Function()? _pullJournal;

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
    Future<void> Function()? pullJournal,
  }) : _loader = loader,
       _saveDao = saveDao,
       _readDao = readDao,
       _bus = bus,
       _signals = signals,
       _currentUser = currentUser,
       _idGenerator = idGenerator,
       _now = now,
       _flush = flush,
       _pullJournal = pullJournal;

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

  /// L'élève d'abord : la photo s'annonce par élève. Il peut changer en
  /// cours de route (« Rattacher » un doublon remappe `student_id`) : après
  /// chaque signal, l'élève est relu et l'abonnement se relie au nouveau.
  @override
  Stream<void> changes(String enrollmentId) {
    late final StreamController<void> controller;
    StreamSubscription<void>? inner;
    String? bound;
    var closed = false;
    var recheck = Future<void>.value();

    // Une lecture en échec garde l'élève déjà relié.
    Future<String?> studentOf() async {
      try {
        return (await _readDao.getDetail(enrollmentId))?.student.id ?? bound;
      } catch (_) {
        return bound;
      }
    }

    void bind(String? studentId) {
      bound = studentId;
      inner = _signals.of(enrollmentId, studentId: studentId).listen((_) {
        if (closed) return;
        controller.add(null);
        recheck = recheck.then((_) async {
          if (closed) return;
          final now = await studentOf();
          if (closed || now == bound) return;
          final old = inner;
          bind(now);
          await old?.cancel();
        });
      });
    }

    controller = StreamController<void>(
      onListen: () async {
        final studentId = await studentOf();
        if (!closed) bind(studentId);
      },
      onCancel: () async {
        closed = true;
        await inner?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<Either<Failure, Unit>> save(DossierEdit edit) async {
    if (edit.sections.contains(DossierSection.identity) &&
        !edit.identity.hasNames) {
      return const Left(ValidationFailure('Nom et post-nom requis'));
    }
    // Un numéro hérité inchangé reste accepté, comme dans le formulaire (V117).
    final stored = edit.sections.contains(DossierSection.guardians)
        ? (await _readDao.getDetail(edit.enrollmentId))?.parents ??
              const <LocalParent>[]
        : const <LocalParent>[];
    final invalid = DossierEditColumns.guardianPhoneIssue(edit, stored: stored);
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
    unawaited(_sendThenReadJournal());
    return const Right(unit);
  }

  Future<void> _sendThenReadJournal() async {
    await _flush?.call();
    await _pullJournal?.call();
  }
}
