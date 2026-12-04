import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_guard.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_range_dao.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_enrollment_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_key_store.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';

class TabletEnrollmentRepositoryImpl implements TabletEnrollmentRepository {
  final TabletKeyStore _keys;
  final TabletEnrollmentApi _api;
  final DeviceIdentityService _identity;
  final CurrentUserContext _currentUser;

  /// Le carnet local : une tablette révoquée, ou qui change d'id, ferme ses
  /// plages ici même — sinon un encaissement en tirerait encore un numéro
  /// que le serveur a déclaré non utilisé.
  final ReceiptRangeDao? _ranges;

  const TabletEnrollmentRepositoryImpl({
    required TabletKeyStore keys,
    required TabletEnrollmentApi api,
    required DeviceIdentityService identity,
    required CurrentUserContext currentUser,
    ReceiptRangeDao? ranges,
  }) : _keys = keys,
       _api = api,
       _identity = identity,
       _currentUser = currentUser,
       _ranges = ranges;

  String? get _school {
    final id = _currentUser.schoolId;
    return id == null || id.isEmpty ? null : id;
  }

  @override
  Future<TabletEnrollment?> current() async {
    final school = _school;
    if (school == null) return null;
    try {
      return await _keys.enrollment(school);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Either<Failure, TabletEnrollment>> enroll(String label) async {
    final school = _school;
    if (school == null) {
      return const Left(StorageFailure('École courante inconnue'));
    }
    try {
      final gen = await _keys.generation(school);
      final install = await _identity.getOrCreateDeviceId();
      final deviceId = DeviceIdentityService.schoolDeviceId(
        install,
        school,
        generation: gen,
      );
      final pair = await _keys.keyPair(school, gen);
      final publicKey = await TabletKeyStore.publicKeyWire(pair);
      final result = await guardReceiptBook(
        () => _api.enroll(
          deviceId: deviceId,
          label: label.trim(),
          publicKey: publicKey,
          generation: gen,
        ),
      );
      return await result.fold((failure) async => Left(failure), (
        enrollment,
      ) async {
        await _keys.saveEnrollment(school, enrollment);
        return Right(enrollment);
      });
    } catch (e) {
      return Left(StorageFailure('Clé de la tablette illisible : $e'));
    }
  }

  @override
  Future<Either<Failure, TabletEnrollment>> reenroll(String label) async {
    final school = _school;
    if (school == null) {
      return const Left(StorageFailure('École courante inconnue'));
    }
    try {
      final previous = await _keys.enrollment(school);
      if (previous != null) {
        await _ranges?.closeAllOpen(previous.deviceId, DateTime.now().toUtc());
      }
      // L'ancien id n'est jamais repris : la génération avance AVANT l'appel.
      // Un échec réseau laisse la tablette non enregistrée, et le simple
      // « Enregistrer » repart sous cette nouvelle génération.
      await _keys.nextGeneration(school);
    } catch (e) {
      return Left(StorageFailure('Clé de la tablette illisible : $e'));
    }
    return enroll(label);
  }

  @override
  Future<void> markRevoked(DateTime at) async {
    final school = _school;
    if (school == null) return;
    try {
      final enrolled = await _keys.enrollment(school);
      if (enrolled == null) return;
      // Même déjà marquée : des plages ont pu rester ouvertes.
      await _ranges?.closeAllOpen(enrolled.deviceId, at.toUtc());
      if (enrolled.isRevoked) return;
      await _keys.saveEnrollment(school, enrolled.revoked(at.toUtc()));
    } catch (_) {
      // Stockage illisible : la passe suivante du carnet y reviendra.
    }
  }

  @override
  Future<List<int>?> sign(List<int> message) async {
    final school = _school;
    if (school == null) return null;
    try {
      final enrolled = await _keys.enrollment(school);
      if (enrolled == null || enrolled.isRevoked) return null;
      final pair = await _keys.existingKeyPair(school, enrolled.generation);
      if (pair == null) return null;
      return await _keys.sign(pair, message);
    } catch (_) {
      return null;
    }
  }
}
