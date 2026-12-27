import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_snapshots.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_pending_probe.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_dashboard_repository.dart';

enum TreasuryOverviewStatus { loading, ready, failure }

class TreasuryOverviewState extends Equatable {
  final TreasuryOverviewStatus status;
  final TreasuryOverview? overview;
  final Failure? failure;

  /// L'heure de la photo affichée faute de réseau ; `null` en direct.
  final DateTime? snapshotAt;

  /// L'heure de la dernière lecture réussie, en direct ou de la photo.
  final DateTime? readAt;

  /// Les mouvements d'espèces encore sur la tablette, toutes devises : ils se
  /// disent à part et ne s'ajoutent jamais aux soldes affichés.
  final int pending;

  const TreasuryOverviewState({
    this.status = TreasuryOverviewStatus.loading,
    this.overview,
    this.failure,
    this.snapshotAt,
    this.readAt,
    this.pending = 0,
  });

  @override
  List<Object?> get props => [
    status,
    overview,
    failure,
    snapshotAt,
    readAt,
    pending,
  ];
}

/// Le bandeau des écrans de la trésorerie : ce que chaque caisse détient
/// aujourd'hui, l'année, les journées restées provisoires. Les chiffres sont
/// ceux du serveur ; la tablette ne recompose aucun solde.
///
/// Sans réseau, la dernière photo du serveur, datée. Un 401, un 403 ou un 500
/// ne se replient jamais sur elle : un droit retiré doit se voir retiré, et
/// une panne n'est pas une coupure.
class TreasuryOverviewCubit extends Cubit<TreasuryOverviewState> {
  final TreasuryDashboardRepository _repository;
  final TreasurySnapshots? _snapshots;
  final CashPendingProbe? _pending;
  final DateTime Function() _now;
  var _generation = 0;

  TreasuryOverviewCubit(
    this._repository, {
    TreasurySnapshots? snapshots,
    CashPendingProbe? pending,
    DateTime Function() now = DateTime.now,
  }) : _snapshots = snapshots,
       _pending = pending,
       _now = now,
       super(const TreasuryOverviewState());

  /// Le squelette ne passe qu'au premier chargement : une page relue garde
  /// ses chiffres jusqu'aux nouveaux.
  Future<void> load() async {
    // Un geste terminé après la page quittée demande encore cette relecture.
    if (isClosed) return;
    final generation = ++_generation;
    bool stale() => isClosed || generation != _generation;
    if (state.overview == null) emit(const TreasuryOverviewState());
    final result = await _repository.overview();
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    final photo = failure is NetworkFailure
        ? await _snapshots?.overview()
        : null;
    final overview = result.fold((_) => photo?.value, (value) => value);
    if (overview == null) {
      if (stale()) return;
      emit(
        TreasuryOverviewState(
          status: TreasuryOverviewStatus.failure,
          failure: failure,
        ),
      );
      return;
    }
    final readAt = photo?.at ?? _now();
    final pending = await _pendingOf(overview);
    if (stale()) return;
    emit(
      TreasuryOverviewState(
        status: TreasuryOverviewStatus.ready,
        overview: overview,
        snapshotAt: photo?.at,
        readAt: readAt,
        pending: pending,
      ),
    );
  }

  Future<int> _pendingOf(TreasuryOverview overview) async {
    final probe = _pending;
    if (probe == null) return 0;
    var total = 0;
    for (final register in overview.registers) {
      total += await probe.pendingFor(register.register.currency);
    }
    return total;
  }
}
