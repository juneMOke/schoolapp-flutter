import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/domain/usecases/get_periodes_scolaires_usecase.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

/// Les étapes (ou périodes) d'une classe et leur état de scellement, puis les
/// bulletins scellés de la case choisie. Les cases sont relues du serveur ; la
/// liste aussi, ou, hors ligne, sa copie gardée sur la tablette (datée).
class BulletinsCubit extends Cubit<BulletinsState> {
  final GetPeriodesScolairesUseCase _periodes;
  final BulletinsRepository _repository;

  /// L'étape de l'adresse, tant que les étapes ne sont pas lues : un premier
  /// chargement raté ne la perd pas.
  String? _wanted;

  BulletinsCubit(this._periodes, this._repository)
    : super(const BulletinsState());

  /// Ouvre une classe ; [selectedId] vient de l'adresse.
  Future<void> open(String classroomId, {String? selectedId}) async {
    emit(
      BulletinsState(status: BulletinsStatus.loading, classroomId: classroomId),
    );
    _wanted = selectedId;
    await _load(classroomId);
  }

  /// Relit les cases et la liste, en gardant la case choisie.
  Future<void> reload() async {
    final classroomId = state.classroomId;
    if (classroomId == null) return;
    if (state.status != BulletinsStatus.ready) {
      emit(state.copyWith(status: BulletinsStatus.loading));
    }
    await _load(classroomId);
  }

  /// Choisit une case ; une case à venir ne se choisit pas (spec B2).
  Future<void> select(String unitId) async {
    if (state.status != BulletinsStatus.ready || unitId == state.selectedId) {
      return;
    }
    final unite = state.unites.where((u) => u.id == unitId).firstOrNull;
    if (unite == null || !state.unites.choisissable(unite)) return;
    emit(state.copyWith(selectedId: unitId, bulletins: const []));
    await _loadList();
  }

  void reset() => emit(const BulletinsState());

  /// Relit la liste seule (après une remise : `remisLe` a changé).
  Future<void> reloadList() => _loadList();

  Future<void> _load(String classroomId) async {
    final result = await _periodes(classroomId);
    if (isClosed || state.classroomId != classroomId) return;
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: BulletinsStatus.failure,
          errorType: palmaresErrorType(failure),
          incidentCode: failure is ApiErrorDetails ? failure.incidentId : null,
        ),
      ),
      (periodes) async {
        final unites = BulletinUnite.of(periodes);
        // Lue après l'attente : l'étape a pu changer entre-temps.
        final wanted = state.selectedId ?? _wanted;
        final asked = unites.where((u) => u.id == wanted).firstOrNull;
        final selected = asked != null && unites.choisissable(asked)
            ? asked
            : unites.parDefaut;
        emit(
          BulletinsState(
            status: BulletinsStatus.ready,
            classroomId: classroomId,
            unites: unites,
            selectedId: selected?.id,
            listStatus: state.listStatus,
            bulletins: state.selectedId == selected?.id
                ? state.bulletins
                : const [],
          ),
        );
        await _loadList();
      },
    );
  }

  Future<void> _loadList() async {
    final classroomId = state.classroomId;
    final unite = state.selected;
    if (classroomId == null || unite == null) return;
    // Une case sans pièce n'a pas de bulletin scellé à lister : la liste
    // provisoire vient des résultats de la classe.
    if (!unite.scellement.scelle) {
      emit(
        state.copyWith(
          listStatus: BulletinsStatus.ready,
          listErrorType: ResultatsErrorType.none,
          bulletins: const [],
          horsLigne: false,
        ),
      );
      return;
    }
    // Une liste déjà sous les yeux reste affichée pendant qu'on la relit.
    if (state.bulletins.isEmpty) {
      emit(state.copyWith(listStatus: BulletinsStatus.loading));
    }
    final result = await _repository.bulletins(unite.cibleDe(classroomId));
    // Les ids d'étape sont communs aux classes d'un même rythme : la réponse
    // doit répondre à la même classe ET à la même étape.
    if (isClosed ||
        state.classroomId != classroomId ||
        state.selectedId != unite.id) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          listStatus: BulletinsStatus.failure,
          listErrorType: palmaresErrorType(failure),
          bulletins: const [],
        ),
      ),
      (liste) {
        // Le serveur liste aussi les brouillons : seuls les scellés comptent.
        final scelles = liste.bulletins.where((b) => b.scelle).toList()
          ..sort(_byPlace);
        emit(
          state.copyWith(
            listStatus: BulletinsStatus.ready,
            listErrorType: ResultatsErrorType.none,
            bulletins: scelles,
            horsLigne: liste.horsLigne,
            recueLe: liste.recueLe,
          ),
        );
      },
    );
  }

  /// Par place, puis les non classés par nom : l'ordre du PDF de classe.
  static int _byPlace(BulletinScelle a, BulletinScelle b) {
    final ra = a.rang;
    final rb = b.rang;
    if (ra != null && rb != null) return ra.compareTo(rb);
    if (ra != null) return -1;
    if (rb != null) return 1;
    return a.nom.compareTo(b.nom);
  }
}
