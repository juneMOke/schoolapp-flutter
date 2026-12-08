import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';

enum BulletinsDownloadIssue {
  /// Le réseau a manqué : ce qui est déjà gardé le reste.
  offline,

  /// Le serveur imprime déjà beaucoup (429) : réessayer dans une minute.
  busy,

  /// Une pièce n'a pas pu être obtenue.
  failed,
}

class BulletinsDownloadState extends Equatable {
  /// Les bulletins de la liste, et combien sont déjà sur la tablette.
  final int total;
  final int held;
  final bool running;
  final BulletinsDownloadIssue? issue;

  const BulletinsDownloadState({
    this.total = 0,
    this.held = 0,
    this.running = false,
    this.issue,
  });

  bool get complete => total > 0 && held >= total;

  @override
  List<Object?> get props => [total, held, running, issue];
}

/// « Télécharger la classe » : garde d'avance sur la tablette les bulletins
/// d'une étape qui n'y sont pas encore, un par un, pour une distribution sans
/// réseau. S'arrête au premier refus ; ce qui est gardé le reste.
class BulletinsDownloadCubit extends Cubit<BulletinsDownloadState> {
  final BulletinsRepository _repository;

  /// La liste regardée : une nouvelle liste arrête le compte de l'ancienne.
  List<BulletinScelle> _bulletins = const [];

  BulletinsDownloadCubit(this._repository)
    : super(const BulletinsDownloadState());

  /// Compte ce qui est déjà gardé, pour la liste affichée.
  Future<void> inspect(List<BulletinScelle> bulletins) async {
    if (state.running) return;
    _bulletins = bulletins;
    var held = 0;
    for (final b in bulletins) {
      if (await _repository.detientPdf(b)) held++;
    }
    if (isClosed || !identical(_bulletins, bulletins)) return;
    emit(BulletinsDownloadState(total: bulletins.length, held: held));
  }

  Future<void> download() async {
    if (state.running || _bulletins.isEmpty) return;
    final bulletins = _bulletins;
    emit(
      BulletinsDownloadState(
        total: bulletins.length,
        held: state.held,
        running: true,
      ),
    );
    var held = 0;
    for (final b in bulletins) {
      if (isClosed) return;
      if (await _repository.detientPdf(b)) {
        held++;
        continue;
      }
      final result = await _repository.bulletinPdf(b);
      if (isClosed) return;
      final issue = result.fold(_issue, (_) => null);
      if (issue != null) {
        emit(
          BulletinsDownloadState(
            total: bulletins.length,
            held: held,
            issue: issue,
          ),
        );
        // Recompte au repos : les pièces d'après ont pu être gardées
        // ailleurs.
        await inspect(bulletins);
        if (!isClosed) {
          emit(
            BulletinsDownloadState(
              total: state.total,
              held: state.held,
              issue: issue,
            ),
          );
        }
        return;
      }
      held++;
      emit(
        BulletinsDownloadState(
          total: bulletins.length,
          held: held,
          running: true,
        ),
      );
    }
    emit(BulletinsDownloadState(total: bulletins.length, held: held));
  }

  static BulletinsDownloadIssue _issue(Failure failure) => switch (failure) {
    NetworkFailure() => BulletinsDownloadIssue.offline,
    TooManyRequestsFailure() => BulletinsDownloadIssue.busy,
    _ => BulletinsDownloadIssue.failed,
  };
}
