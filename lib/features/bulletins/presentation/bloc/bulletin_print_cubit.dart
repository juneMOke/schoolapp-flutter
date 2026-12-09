import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

/// Ce qui s'imprime : le bulletin d'un élève, ou toute la classe.
class BulletinPrintRequest extends Equatable {
  final BulletinScelle? bulletin;
  final BulletinCible? cible;

  const BulletinPrintRequest.eleve(BulletinScelle this.bulletin) : cible = null;
  const BulletinPrintRequest.classe(BulletinCible this.cible) : bulletin = null;

  @override
  List<Object?> get props => [bulletin, cible];
}

class BulletinPrintState extends Equatable {
  final BulletinPrintRequest? busy;
  final PrintableDocument? document;

  /// Change à chaque PDF reçu : il s'ouvre une fois.
  final int serial;
  final ResultatsErrorType? error;

  /// 422 `NO_SEALED_BULLETIN` : rien à assembler.
  final bool nothingSealed;

  const BulletinPrintState({
    this.busy,
    this.document,
    this.serial = 0,
    this.error,
    this.nothingSealed = false,
  });

  @override
  List<Object?> get props => [busy, serial, error, nothingSealed];
}

/// Les PDF des bulletins, déjà scellés : les rouvrir ne consomme aucun
/// numéro, et une pièce déjà gardée sur la tablette s'ouvre sans réseau. Une
/// demande à la fois.
class BulletinPrintCubit extends Cubit<BulletinPrintState> {
  final BulletinsRepository _repository;

  BulletinPrintCubit(this._repository) : super(const BulletinPrintState());

  Future<void> request(BulletinPrintRequest request) async {
    if (state.busy != null) return;
    emit(BulletinPrintState(busy: request, serial: state.serial));
    final cible = request.cible;
    final result = cible == null
        ? await _repository.bulletinPdf(request.bulletin!)
        : await _repository.classePdf(cible);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => BulletinPrintState(
          serial: state.serial,
          error: palmaresErrorType(failure),
          nothingSealed:
              failure is ApiValidationFailure &&
              failure.detailCode == 'NO_SEALED_BULLETIN',
        ),
        (document) =>
            BulletinPrintState(document: document, serial: state.serial + 1),
      ),
    );
  }
}
