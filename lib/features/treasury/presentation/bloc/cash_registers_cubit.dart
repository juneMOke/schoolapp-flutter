import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_snapshots.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_adjustment.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/cash_registers_repository.dart';

enum CashRegistersStatus { loading, ready, failure }

class CashRegistersState extends Equatable {
  final CashRegistersStatus status;
  final List<RegisterConfig> registers;
  final Failure? failure;

  /// L'heure de la photo affichée faute de réseau ; `null` en direct.
  final DateTime? snapshotAt;

  /// La caisse qu'on vient de créer ou d'ajuster : sa carte luit, une fois.
  final String? changed;

  const CashRegistersState({
    this.status = CashRegistersStatus.loading,
    this.registers = const [],
    this.failure,
    this.snapshotAt,
    this.changed,
  });

  @override
  List<Object?> get props => [status, registers, failure, snapshotAt, changed];
}

/// Trésorerie ▸ Configuration : les caisses de l'école.
///
/// Chaque écriture rend son échec (ou `null`) : c'est la modale qui le dit,
/// sous le champ concerné. Après un succès, la liste est **relue** au serveur
/// plutôt que recomposée ici : le solde, le compteur d'ajustements et la
/// clôture du jour sont des chiffres serveur, et un chiffre recalculé sur
/// l'appareil pourrait diverger de celui que la caisse affichera demain.
class CashRegistersCubit extends Cubit<CashRegistersState> {
  final CashRegistersRepository _repository;

  final TreasurySnapshots? _snapshots;
  var _generation = 0;

  CashRegistersCubit(this._repository, {TreasurySnapshots? snapshots})
    : _snapshots = snapshots,
      super(const CashRegistersState());

  Map<TreasuryCurrency, List<int>>? _denominations;

  /// Le squelette ne passe qu'au premier chargement : une page relue ne
  /// clignote pas.
  Future<void> load() async {
    if (isClosed) return;
    if (state.registers.isEmpty) emit(const CashRegistersState());
    await _refresh();
  }

  /// Les coupures d'une devise, lues une fois.
  Future<Either<Failure, List<int>>> denominations(
    TreasuryCurrency currency,
  ) async {
    if (_denominations?[currency] case final known?) return Right(known);
    final result = await _repository.denominations();
    return result.map((all) {
      _denominations = all;
      return all[currency] ?? const [];
    });
  }

  /// La caisse créée, ou l'échec. La liste se relit par [showChanged], une
  /// fois la fenêtre fermée : le montant roule et la carte luit sous les yeux.
  Future<Either<Failure, CashRegister>> create({
    required TreasuryCurrency currency,
    required String? name,
    required int openingAmountInCents,
  }) => _repository.create(
    currency: currency,
    name: name,
    openingAmountInCents: openingAmountInCents,
  );

  /// L'ajustement enregistré (son numéro et son écart servent au toast), ou
  /// l'échec.
  Future<Either<Failure, CashAdjustment>> adjust({
    required String registerId,
    required String id,
    required int shownExpectedInCents,
    required int newAmountInCents,
    required String reason,
  }) => _repository.adjust(
    registerId: registerId,
    id: id,
    shownExpectedInCents: shownExpectedInCents,
    newAmountInCents: newAmountInCents,
    reason: reason,
  );

  /// Après un geste réussi : la liste relue, et la caisse à montrer.
  Future<void> showChanged(String registerId) => _refresh(changed: registerId);

  /// Relit sans repasser par le squelette quand des caisses sont déjà
  /// affichées : un rechargement après un geste ne fait pas clignoter la page.
  ///
  /// Sans réseau, la dernière photo du serveur ; tout autre échec se dit :
  /// un droit retiré doit se voir retiré, et après un ajustement l'ancien
  /// montant n'est plus vrai.
  ///
  /// Chaque lecture porte un numéro : partie avant un ajustement et rendue
  /// après, elle ne ramène pas l'ancien montant.
  Future<void> _refresh({String? changed}) async {
    final generation = ++_generation;
    bool stale() => isClosed || generation != _generation;
    final result = await _repository.list();
    if (stale()) return;
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure is NetworkFailure) {
      final photo = await _snapshots?.registers();
      if (stale()) return;
      if (photo != null) {
        emit(
          CashRegistersState(
            status: CashRegistersStatus.ready,
            registers: photo.value,
            snapshotAt: photo.at,
          ),
        );
        return;
      }
    }
    emit(
      result.fold(
        (failure) => CashRegistersState(
          status: CashRegistersStatus.failure,
          failure: failure,
        ),
        (registers) => CashRegistersState(
          status: CashRegistersStatus.ready,
          registers: registers,
          changed: changed,
        ),
      ),
    );
  }
}
