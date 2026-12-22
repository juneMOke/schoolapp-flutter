import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_schedule_read_dao.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_documents_api.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_item_wire.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_items_api.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/repositories/fee_schedule_repository.dart';

class FeeScheduleRepositoryImpl implements FeeScheduleRepository {
  final FeeScheduleReadDao _dao;
  final FeeItemsApi _api;
  final FeeDocumentsApi _documents;
  final Map<String, dynamic> _extras;

  /// L'école de la session, lue à l'appel (la DI précède la connexion).
  final String? Function() _schoolId;

  /// Retire le référentiel après une écriture : la lecture locale reflète
  /// alors le changement. Rend `false` quand la relecture a échoué : l'ancien
  /// barème reste affiché, et l'écran le dit.
  final Future<bool> Function() _refreshReferential;

  const FeeScheduleRepositoryImpl({
    required FeeScheduleReadDao dao,
    required FeeItemsApi api,
    required FeeDocumentsApi documents,
    required Map<String, dynamic> extras,
    required String? Function() schoolId,
    required Future<bool> Function() refreshReferential,
  }) : _dao = dao,
       _api = api,
       _documents = documents,
       _extras = extras,
       _schoolId = schoolId,
       _refreshReferential = refreshReferential;

  @override
  Future<Either<Failure, FeeScheduleData>> load(
    AcademicYearContext context,
  ) async {
    try {
      final items = await _dao.itemsOf(context.academicYear.id);
      final school = _schoolId() ?? '';
      final natures = school.isEmpty
          ? const <Never>[]
          : await _dao.naturesOf(school);
      final cycles = [
        for (final c in context.schoolLevelGroups)
          SchoolLevelGroupBundle(
            group: c.group,
            levels: [...c.levels]
              ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder)),
          ),
      ]..sort((a, b) => a.group.displayOrder.compareTo(b.group.displayOrder));
      return Right(
        FeeScheduleData(
          year: context.academicYear,
          cycles: cycles,
          items: items,
          natures: natures,
        ),
      );
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, FeeWriteOutcome>> create(FeeItemWrite fee) async {
    final result = await _create(fee);
    // L'id est choisi par la fenêtre : s'il existe déjà, c'est notre propre
    // envoi dont la réponse s'est perdue. La saisie a pu changer depuis : on
    // l'enregistre sur le frais créé, jamais un second.
    return result.fold(
      (f) => f is ConflictFailure ? update(fee) : result,
      (_) => result,
    );
  }

  Future<Either<Failure, FeeWriteOutcome>> _create(FeeItemWrite fee) =>
      _write(() async {
        final result = await _api.create(
          _extras,
          FeeItemWriteModel.of(fee, creating: true),
        );
        return result.toEntity();
      });

  @override
  Future<Either<Failure, FeeWriteOutcome>> update(FeeItemWrite fee) =>
      _write(() async {
        final result = await _api.update(
          _extras,
          fee.id,
          FeeItemWriteModel.of(fee, creating: false),
        );
        return result.toEntity();
      });

  @override
  Future<Either<Failure, FeeWriteOutcome>> delete(
    String feeItemId, {
    String? levelId,
  }) async {
    final result = await _write(() async {
      final deleted = await _api.delete(_extras, feeItemId, levelId);
      return deleted.toEntity();
    });
    // Déjà retiré (réponse perdue, ou un autre poste) : le but est atteint.
    return result.fold(
      (f) => f is NotFoundFailure
          ? _write(() async => const FeeWriteOutcome())
          : result,
      (_) => result,
    );
  }

  Future<Either<Failure, FeeWriteOutcome>> _write(
    Future<FeeWriteOutcome> Function() call,
  ) async {
    final result = await guardOnline(call);
    return result.fold((failure) async => Left(failure), (outcome) async {
      var fresh = false;
      try {
        fresh = await _refreshReferential();
      } catch (_) {
        // Au mieux : le geste a abouti, la relecture suivra au prochain tirage.
      }
      return Right(fresh ? outcome : outcome.notReread());
    });
  }

  @override
  Future<Either<Failure, PrintableDocument>> classSheet({
    required String academicYearId,
    required String levelId,
  }) => guardOnline(
    () =>
        _documents.classSheet(academicYearId: academicYearId, levelId: levelId),
  );

  @override
  Future<Either<Failure, PrintableDocument>> schoolGrid(
    String academicYearId,
  ) => guardOnline(() => _documents.schoolGrid(academicYearId));
}
