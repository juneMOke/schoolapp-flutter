import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

enum RemiseGeste { remettre, annuler }

/// L'issue du dernier geste de remise, pour le message de la page.
class BulletinsRemiseState extends Equatable {
  final RemiseGeste? busy;

  /// Change à chaque issue : le message s'affiche une fois.
  final int serial;
  final RemiseGeste? geste;

  /// Les bulletins du geste : son issue ne parle que d'eux.
  final List<String> ids;
  final RemiseResultat? resultat;
  final ResultatsErrorType? error;

  const BulletinsRemiseState({
    this.busy,
    this.serial = 0,
    this.geste,
    this.ids = const [],
    this.resultat,
    this.error,
  });

  /// La ligne d'un bulletin que le serveur a refusée, s'il y en a une.
  RemiseLigneStatut? refusDe(String bulletinId) => resultat?.lignes
      .where((l) => l.bulletinId == bulletinId)
      .map((l) => l.statut)
      .where(
        (s) =>
            s == RemiseLigneStatut.rejected || s == RemiseLigneStatut.notToday,
      )
      .firstOrNull;

  @override
  List<Object?> get props => [busy, serial, geste, ids, resultat, error];
}

/// « Marquer comme remis » et son annulation le jour même (spec B14,
/// contrat §1.2 et §1.2 bis) : en ligne, par lots de 100 au plus, une issue
/// par ligne. Un geste à la fois.
class BulletinsRemiseCubit extends Cubit<BulletinsRemiseState> {
  final BulletinsRepository _repository;

  BulletinsRemiseCubit(this._repository) : super(const BulletinsRemiseState());

  Future<void> remettre(List<String> bulletinIds) =>
      _run(RemiseGeste.remettre, bulletinIds);

  Future<void> annuler(List<String> bulletinIds) =>
      _run(RemiseGeste.annuler, bulletinIds);

  Future<void> _run(RemiseGeste geste, List<String> ids) async {
    if (state.busy != null || ids.isEmpty) return;
    emit(BulletinsRemiseState(busy: geste, serial: state.serial, ids: ids));
    final lignes = <RemiseLigne>[];
    // Le serveur refuse un lot de plus de 100 : on découpe.
    for (var i = 0; i < ids.length; i += AppConstants.bulletinsBatchMax) {
      final end = (i + AppConstants.bulletinsBatchMax).clamp(0, ids.length);
      final batch = ids.sublist(i, end);
      final result = geste == RemiseGeste.remettre
          ? await _repository.remettre(batch)
          : await _repository.annulerRemises(batch);
      if (isClosed) return;
      final failure = result.fold((f) => f, (r) {
        lignes.addAll(r.lignes);
        return null;
      });
      if (failure != null) {
        emit(
          BulletinsRemiseState(
            serial: state.serial + 1,
            geste: geste,
            ids: ids,
            // Les lots déjà passés restent acquis : on les dit aussi.
            resultat: lignes.isEmpty ? null : RemiseResultat(lignes),
            error: palmaresErrorType(failure),
          ),
        );
        return;
      }
    }
    emit(
      BulletinsRemiseState(
        serial: state.serial + 1,
        geste: geste,
        ids: ids,
        resultat: RemiseResultat(lignes),
      ),
    );
  }
}
