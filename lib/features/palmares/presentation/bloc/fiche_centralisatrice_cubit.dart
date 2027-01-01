import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

/// L'étape d'une fiche : une sous-période, ou l'examen d'une période.
typedef FicheEtape = ({String colonneId, bool examen});

/// Une fiche demandée : une [etape] pour toute la classe, un cours, ou tous
/// ceux de la classe (ni [etape] ni [coursId]).
class FicheRequest extends Equatable {
  final String classroomId;
  final String? coursId;
  final bool vierge;
  final FicheEtape? etape;

  const FicheRequest({
    required this.classroomId,
    required this.vierge,
    this.coursId,
  }) : etape = null;

  const FicheRequest.etape({
    required this.classroomId,
    required FicheEtape this.etape,
  }) : coursId = null,
       vierge = false;

  @override
  List<Object?> get props => [classroomId, coursId, vierge, etape];
}

/// Les refus métier (422) d'une fiche.
enum FicheRefusal {
  noCourse('NO_COURSE'),
  noExam('NO_EXAM'),
  noStudent('STAGE_EMPTY'),
  noGrid('GRID_NOT_ASSIGNED');

  final String code;

  const FicheRefusal(this.code);

  static FicheRefusal? of(Failure failure) => failure is ApiValidationFailure
      ? values.where((r) => r.code == failure.detailCode).firstOrNull
      : null;
}

class FicheCentralisatriceState extends Equatable {
  final FicheRequest? busy;
  final PrintableDocument? document;
  final ResultatsErrorType? error;

  /// Aucune fiche à imprimer, et pourquoi. Réessayer n'y changerait rien.
  final FicheRefusal? refusal;

  const FicheCentralisatriceState({
    this.busy,
    this.document,
    this.error,
    this.refusal,
  });

  @override
  List<Object?> get props => [busy, document, error, refusal];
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
    final etape = request.etape;
    final result = etape != null
        ? await _repository.ficheEtape(
            request.classroomId,
            colonneId: etape.colonneId,
            examen: etape.examen,
          )
        : coursId == null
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
          refusal: FicheRefusal.of(failure),
        ),
        (document) => FicheCentralisatriceState(document: document),
      ),
    );
  }
}
