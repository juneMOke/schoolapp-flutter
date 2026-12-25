import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_edition.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

enum BulletinDocumentStatus { idle, loading, ready, failure }

/// Le bulletin affiché sur sa page (spec §4.7) : la pièce scellée, ou le
/// provisoire à filigrane ; pour un rectificatif, l'historique des pièces.
class BulletinDocumentState extends Equatable {
  final String? key;

  /// L'étape et la pièce demandées : l'élève seul ne suffit pas, il est le
  /// même d'une étape à l'autre, et un rectificatif remplace la pièce.
  final String? version;
  final BulletinDocumentStatus status;
  final PrintableDocument? document;
  final ResultatsErrorType error;
  final List<BulletinEdition> editions;

  const BulletinDocumentState({
    this.key,
    this.version,
    this.status = BulletinDocumentStatus.idle,
    this.document,
    this.error = ResultatsErrorType.none,
    this.editions = const [],
  });

  @override
  List<Object?> get props => [key, version, status, document, error, editions];
}

class BulletinDocumentCubit extends Cubit<BulletinDocumentState> {
  final BulletinsRepository _repository;
  final ClassResultsRepository _results;

  /// Change à chaque demande : une réponse en retard est jetée.
  int _serial = 0;

  BulletinDocumentCubit(this._repository, this._results)
    : super(const BulletinDocumentState());

  static String _versionOf(BulletinRow row, String cibleKey) =>
      '$cibleKey|${row.bulletin?.editiqueDocumentId ?? ''}';

  /// Ce bulletin, sur cette étape et dans cette version, est déjà demandé.
  bool covers(BulletinRow row, String cibleKey) =>
      state.key == row.key && state.version == _versionOf(row, cibleKey);

  /// Ouvre le bulletin de [row] ; [cibleKey] désigne la même case dans
  /// Résultats par classe, pour un provisoire.
  Future<void> open(
    BulletinRow row, {
    required BulletinCible cible,
    required String cibleKey,
  }) async {
    // Un provisoire se recalcule à chaque ouverture ; une pièce scellée, non.
    if (row.scelle &&
        covers(row, cibleKey) &&
        state.status == BulletinDocumentStatus.ready) {
      return;
    }
    final serial = ++_serial;
    final version = _versionOf(row, cibleKey);
    emit(
      BulletinDocumentState(
        key: row.key,
        version: version,
        status: BulletinDocumentStatus.loading,
      ),
    );
    final bulletin = row.bulletin;
    final studentId = row.studentId;
    final result = bulletin != null
        ? await _repository.bulletinPdf(bulletin)
        : studentId == null
        ? null
        : (await _results.bulletin(
            classroomId: cible.classroomId,
            studentId: studentId,
            cibleKey: cibleKey,
          )).map((b) => b.document);
    if (isClosed || serial != _serial || result == null) return;
    result.fold(
      (failure) => emit(
        BulletinDocumentState(
          key: row.key,
          version: version,
          status: BulletinDocumentStatus.failure,
          error: palmaresErrorType(failure),
        ),
      ),
      (document) => emit(
        BulletinDocumentState(
          key: row.key,
          version: version,
          status: BulletinDocumentStatus.ready,
          document: document,
        ),
      ),
    );
    // L'historique d'un rectificatif : ses pièces remplacées (en ligne).
    if (bulletin?.rectificatif == null) return;
    final editions = await _repository.editions(bulletin!.id);
    if (isClosed || serial != _serial) return;
    editions.fold(
      (_) {},
      (list) => emit(
        BulletinDocumentState(
          key: state.key,
          version: version,
          status: state.status,
          document: state.document,
          error: state.error,
          editions: list,
        ),
      ),
    );
  }

  /// Une pièce remplacée de l'historique, telle qu'elle a été scellée.
  Future<PrintableDocument?> edition(
    String bulletinId,
    BulletinEdition edition,
  ) async {
    final result = await _repository.editionPdf(bulletinId, edition);
    return result.fold((_) => null, (document) => document);
  }

  /// Relit le bulletin affiché (après une remise : le PDF ne change pas,
  /// mais un échec réseau se reprend).
  void forget() {
    _serial++;
    emit(const BulletinDocumentState());
  }
}
