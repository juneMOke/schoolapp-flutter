import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_payer_suggestions_use_case.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_account_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';

/// Encaissement v2 ▸ encaisser (R5-R9) : les frais ouverts de l'élève,
/// cochés selon le geste qui a ouvert la page, et ce qu'ils donnent.
class CashierCollectCubit extends Cubit<CashierCollectState> {
  final CashierAccountRepository _repository;
  final GetPayerSuggestionsUseCase _payers;
  final CollectRecorder _recorder;
  final DateTime Function() _schoolToday;
  final DateTime Function() _now;

  /// La revalidation bornée du grand-livre devant l'encaissement (celle de la
  /// v1) : un versement du poste voisin doit être descendu avant d'afficher
  /// un reste.
  final Future<void> Function(String studentId, String academicYearId)?
  _refreshLedger;

  CashierCollectCubit(
    this._repository,
    this._payers,
    this._recorder, {
    required DateTime Function() schoolToday,
    DateTime Function()? now,
    Future<void> Function(String studentId, String academicYearId)?
    refreshLedger,
  }) : _schoolToday = schoolToday,
       _refreshLedger = refreshLedger,
       _now = now ?? DateTime.now,
       super(const CashierCollectState());

  String? _studentId;
  String? _yearId;
  int _ticket = 0;

  DateTime get today => _schoolToday();

  Future<void> load(
    String studentId,
    String academicYearId,
    CollectPreset preset,
  ) async {
    final ticket = ++_ticket;
    emit(const CashierCollectState());
    try {
      await _refreshLedger?.call(studentId, academicYearId);
    } catch (_) {
      // Hors ligne ou serveur muet : on encaisse sur le compte local.
    }
    if (isClosed || ticket != _ticket) return;
    final result = await _repository.load(studentId, academicYearId);
    final rates = await _repository.rates();
    final payers = await _payers(studentId);
    if (isClosed || ticket != _ticket) return;
    _studentId = studentId;
    _yearId = academicYearId;
    result.fold(
      (failure) => emit(
        CashierCollectState(
          status: CashierCollectStatus.failure,
          failure: failure,
        ),
      ),
      (account) {
        final today = _schoolToday();
        final lines = <CollectLine>[
          for (final fee in account.fees) ?CollectLine.of(fee, today),
        ];
        // Le plus ancien d'abord, comme « Où en est… ».
        lines.sort(
          (a, b) => CollectLine.compareDue(
            a.installments.first.dueAt,
            b.installments.first.dueAt,
          ),
        );
        final rate = ExchangeRates.at(
          rates,
          base: CurrencyCode.usd,
          quote: CurrencyCode.cdf,
          moment: _now(),
        );
        emit(
          CashierCollectState(
            status: CashierCollectStatus.ready,
            account: account,
            rateMicros: rate?.rateMicros,
            knownPayers: payers.fold(
              (_) => const [],
              (list) => [
                for (final p in list)
                  CollectPayer(
                    lastName: p.lastName,
                    middleName: p.middleName,
                    firstName: p.firstName,
                    phone: p.phoneNumber,
                  ),
              ],
            ),
            lines: [
              for (final l in lines)
                switch (preset) {
                  CollectLate() => l.copyWith(checked: l.due),
                  CollectNothing() => l,
                  // « Encaisser ce frais » : tout ce qu'il en reste.
                  CollectFee(:final feeKey) when l.key == feeKey => l.copyWith(
                    checked: true,
                    clearTyped: true,
                  ),
                  CollectFee() => l,
                },
            ],
          ),
        );
        _emitLines(state.lines);
      },
    );
  }

  /// Chaque changement de coche ou de montant relit l'aperçu du guichet :
  /// le récapitulatif montre ce que le tiroir verra vraiment (R7).
  void _emitLines(List<CollectLine> lines) {
    _emitPreview(state.copyWith(lines: lines));
  }

  void _emitPreview(CashierCollectState next) {
    final s = _studentId;
    final y = _yearId;
    if (s == null || y == null || next.plan.isEmpty) {
      emit(next.copyWith(clearCash: true, submitFailure: next.submitFailure));
      return;
    }
    emit(
      _recorder
          .preview(studentId: s, academicYearId: y, plan: next.plan)
          .fold(
            (f) => next.copyWith(
              clearCash: true,
              cashFailure: f,
              submitFailure: next.submitFailure,
            ),
            (cash) => next.copyWith(
              clearCash: true,
              cash: cash,
              submitFailure: next.submitFailure,
            ),
          ),
    );
  }

  void _update(String feeKey, CollectLine Function(CollectLine) change) =>
      _emitLines([
        for (final l in state.lines) l.key == feeKey ? change(l) : l,
      ]);

  void toggle(String feeKey) =>
      _update(feeKey, (l) => l.copyWith(checked: !l.checked));

  /// « Tout cocher » / « Tout décocher » d'un groupe (échues ou à venir).
  void setGroup({required bool due, required bool checked}) => _emitLines([
    for (final l in state.lines)
      l.due == due ? l.copyWith(checked: checked) : l,
  ]);

  /// $ / FC : la saisie repart de « Tout » dans la nouvelle devise (M9) —
  /// sauf un montant à répartir, qui se garde : il est dans la devise du
  /// frais, et changer de billets ne change pas ce que le parent règle.
  void payIn(String feeKey, String currency) => _update(
    feeKey,
    (l) => l.copyWith(
      payIn: currency,
      clearTyped: true,
      typedCents: !l.splits
          ? null
          : l.driver == CollectDriver.value
          ? l.typedCents
          : l.proposedCents,
      driver: CollectDriver.value,
    ),
  );

  /// Un montant tapé : la valeur à régler (devise du frais) ou ce que le
  /// parent donne (devise payée). `null` = « Tout ».
  void type(String feeKey, int? cents, {CollectDriver? driver}) => _update(
    feeKey,
    (l) => l.copyWith(
      typedCents: cents,
      clearTyped: cents == null,
      driver: driver ?? CollectDriver.value,
    ),
  );

  void setPayer(CollectPayer? payer) => emit(
    payer == null
        ? state.copyWith(clearPayer: true)
        : state.copyWith(payer: payer),
  );

  /// Écrit le versement (R9) ; une seule écriture en vol, jamais rejouée
  /// d'ici (un refus se corrige, il ne se retente pas en boucle).
  Future<void> submit() async {
    final studentId = _studentId;
    final yearId = _yearId;
    if (studentId == null || yearId == null) return;
    if (state.submit == CollectSubmit.writing ||
        state.submit == CollectSubmit.done ||
        state.block != null) {
      return;
    }
    emit(state.copyWith(submit: CollectSubmit.writing));
    if (await _balanceChanged(studentId, yearId) || isClosed) return;
    final p = state.payer;
    final result = await _recorder.record(
      studentId: studentId,
      academicYearId: yearId,
      plan: state.plan,
      payer: p == null
          ? null
          : CollectPayerInput(
              lastName: p.lastName,
              middleName: p.middleName,
              firstName: p.firstName,
              phone: p.phone,
              relationship: p.relationship,
            ),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(submit: CollectSubmit.failed, submitFailure: failure),
      ),
      (id) => emit(state.copyWith(submit: CollectSubmit.done, paymentId: id)),
    );
  }

  /// Relit le compte juste avant d'écrire : si le reste d'un frais coché
  /// a bougé (un versement du poste voisin vient de descendre), rien n'est
  /// écrit et l'écran montre les nouveaux restes.
  Future<bool> _balanceChanged(String studentId, String yearId) async {
    final fresh = (await _repository.load(
      studentId,
      yearId,
    )).fold((_) => null, (a) => a);
    if (fresh == null || isClosed) return false;
    final now = <String, (AccountFee, AccountInstallment)>{};
    for (final fee in fresh.fees) {
      for (final i in fee.installments) {
        now[i.chargeId] = (fee, i);
        // Une créance provisoire change d'id à la synchro, pas de tarif.
        if (i.feeTariffId case final tariff?) now[tariff] ??= (fee, i);
      }
    }
    (AccountFee, AccountInstallment)? match(AccountInstallment i) =>
        now[i.chargeId] ?? now[i.feeTariffId];
    // Tranche par tranche : un même total réparti autrement changerait ce que
    // la cascade impute.
    bool moved(CollectLine l) => l.installments.any(
      (i) => match(i)?.$2.remainingCents != i.remainingCents,
    );
    if (!state.lines.any((l) => l.checked && moved(l))) return false;
    final today = _schoolToday();
    CollectLine? reread(CollectLine l) {
      if (!moved(l)) return l;
      for (final i in l.installments) {
        if (match(i) case (final fee, _)?) {
          return CollectLine.of(
            fee,
            today,
          )?.copyWith(checked: l.checked, payIn: l.payIn);
        }
      }
      return null;
    }

    final lines = [for (final l in state.lines) ?reread(l)];
    _emitPreview(
      state.copyWith(
        account: fresh,
        lines: lines,
        submit: CollectSubmit.failed,
        submitFailure: const CollectBalanceChangedFailure(),
      ),
    );
    return true;
  }

  /// L'argent posé sur le comptoir dans [currency] ; `null` l'efface.
  void setGiven(String currency, int? cents) => emit(
    state.copyWith(
      given: {
        for (final e in state.given.entries)
          if (e.key != currency) e.key: e.value,
        if (cents != null && cents > 0) currency: cents,
      },
    ),
  );
}
