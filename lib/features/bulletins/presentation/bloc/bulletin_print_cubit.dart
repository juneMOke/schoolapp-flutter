import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

/// Ce qui s'imprime : un bulletin scellé, le bulletin provisoire d'un élève,
/// ou la classe (entière ou une sélection), scellée ou provisoire.
class BulletinPrintRequest extends Equatable {
  final BulletinScelle? bulletin;
  final BulletinCible? cible;

  /// La clé de Résultats par classe, pour un bulletin provisoire d'élève.
  final String? cibleKey;
  final String? studentId;
  final List<String>? studentIds;
  final bool provisoire;

  const BulletinPrintRequest.eleve(BulletinScelle this.bulletin)
    : cible = null,
      cibleKey = null,
      studentId = null,
      studentIds = null,
      provisoire = false;

  const BulletinPrintRequest.provisoire({
    required BulletinCible this.cible,
    required String this.cibleKey,
    required String this.studentId,
  }) : bulletin = null,
       studentIds = null,
       provisoire = true;

  const BulletinPrintRequest.classe(
    BulletinCible this.cible, {
    this.studentIds,
    this.provisoire = false,
  }) : bulletin = null,
       cibleKey = null,
       studentId = null;

  bool get selection => studentIds != null && studentIds!.isNotEmpty;

  @override
  List<Object?> get props => [
    bulletin,
    cible,
    cibleKey,
    studentId,
    studentIds,
    provisoire,
  ];
}

/// Pourquoi rien ne s'imprime, quand le serveur le dit.
enum BulletinPrintRefus {
  /// 422 `NO_SEALED_BULLETIN` : aucun bulletin scellé à assembler.
  rienDeScelle,

  /// 422 `STUDENT_NOT_SEALED` : un bulletin coché n'est plus scellé.
  selectionNonScellee,

  /// 422 `NO_STUDENT` : la classe n'a pas d'élève actif.
  aucunEleve,
}

class BulletinPrintState extends Equatable {
  final BulletinPrintRequest? busy;
  final PrintableDocument? document;

  /// Change à chaque PDF reçu : il s'ouvre une fois.
  final int serial;
  final ResultatsErrorType? error;
  final BulletinPrintRefus? refus;

  const BulletinPrintState({
    this.busy,
    this.document,
    this.serial = 0,
    this.error,
    this.refus,
  });

  @override
  List<Object?> get props => [busy, serial, error, refus];
}

/// Les PDF des bulletins : les pièces scellées (les rouvrir ne consomme aucun
/// numéro ; une pièce gardée s'ouvre sans réseau) et les provisoires,
/// calculés à l'instant par le serveur. Une demande à la fois.
class BulletinPrintCubit extends Cubit<BulletinPrintState> {
  final BulletinsRepository _repository;
  final ClassResultsRepository _results;

  BulletinPrintCubit(this._repository, this._results)
    : super(const BulletinPrintState());

  Future<void> request(BulletinPrintRequest request) async {
    if (state.busy != null) return;
    emit(BulletinPrintState(busy: request, serial: state.serial));
    final result = await _fetch(request);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => BulletinPrintState(
          serial: state.serial,
          error: palmaresErrorType(failure),
          refus: failure is ApiValidationFailure
              ? switch (failure.detailCode) {
                  'NO_SEALED_BULLETIN' => BulletinPrintRefus.rienDeScelle,
                  'STUDENT_NOT_SEALED' =>
                    BulletinPrintRefus.selectionNonScellee,
                  'NO_STUDENT' => BulletinPrintRefus.aucunEleve,
                  _ => null,
                }
              : null,
        ),
        (document) =>
            BulletinPrintState(document: document, serial: state.serial + 1),
      ),
    );
  }

  Future<Either<Failure, PrintableDocument>> _fetch(
    BulletinPrintRequest request,
  ) async {
    final bulletin = request.bulletin;
    if (bulletin != null) return _repository.bulletinPdf(bulletin);
    final cible = request.cible!;
    final studentId = request.studentId;
    if (studentId != null) {
      final result = await _results.bulletin(
        classroomId: cible.classroomId,
        studentId: studentId,
        cibleKey: request.cibleKey!,
      );
      return result.map((b) => b.document);
    }
    return request.provisoire
        ? _repository.classeProvisoirePdf(cible, studentIds: request.studentIds)
        : _repository.classePdf(cible, studentIds: request.studentIds);
  }
}
