import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

/// Une fiche demandée : un cours, ou tous ceux de la classe ([coursId] nul).
class FicheRequest extends Equatable {
  final String classroomId;
  final String? coursId;
  final bool vierge;

  const FicheRequest({
    required this.classroomId,
    required this.vierge,
    this.coursId,
  });

  @override
  List<Object?> get props => [classroomId, coursId, vierge];
}

class FicheCentralisatriceState extends Equatable {
  final FicheRequest? busy;
  final PrintableDocument? document;
  final ResultatsErrorType? error;

  /// 422 `NO_COURSE` : aucune fiche à imprimer. Réessayer n'y changerait rien.
  final bool noCourse;

  const FicheCentralisatriceState({
    this.busy,
    this.document,
    this.error,
    this.noCourse = false,
  });

  @override
  List<Object?> get props => [busy, document, error, noCourse];
}

/// La fiche centralisatrice, composée par le serveur. Une demande à la fois :
/// une fiche remplie consomme un numéro de pièce.
class FicheCentralisatriceCubit extends Cubit<FicheCentralisatriceState> {
  final ResultatsEditionsRepository _repository;

  FicheCentralisatriceCubit(this._repository)
    : super(const FicheCentralisatriceState());

  Future<void> request(FicheRequest request) async {
    if (state.busy != null) return;
    emit(FicheCentralisatriceState(busy: request));
    final coursId = request.coursId;
    final result = coursId == null
        ? await _repository.fichesClasse(
            request.classroomId,
            vierge: request.vierge,
          )
        : await _repository.ficheCours(coursId, vierge: request.vierge);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => FicheCentralisatriceState(
          error: palmaresErrorType(failure),
          noCourse:
              failure is ApiValidationFailure &&
              failure.detailCode == 'NO_COURSE',
        ),
        (document) => FicheCentralisatriceState(document: document),
      ),
    );
  }
}
