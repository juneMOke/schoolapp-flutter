import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_payer_suggestions_use_case.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_account_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

/// Encaissement v2 ▸ encaisser (R5-R9) : les tranches ouvertes de l'élève,
/// cochées selon le geste qui a ouvert la page, et ce qu'elles donnent.
class CashierCollectCubit extends Cubit<CashierCollectState> {
  final CashierAccountRepository _repository;
  final GetPayerSuggestionsUseCase _payers;
  final CollectRecorder _recorder;
  final DateTime Function() _schoolToday;
  final DateTime Function() _now;

  CashierCollectCubit(
    this._repository,
    this._payers,
    this._recorder, {
    required DateTime Function() schoolToday,
    DateTime Function()? now,
  }) : _schoolToday = schoolToday,
       _now = now ?? DateTime.now,
       super(const CashierCollectState());

  String? _studentId;
  String? _yearId;

  DateTime get today => _schoolToday();

  Future<void> load(
    String studentId,
    String academicYearId,
    CollectPreset preset,
  ) async {
    emit(const CashierCollectState());
    final result = await _repository.load(studentId, academicYearId);
    final rates = await _repository.rates();
    final payers = await _payers(studentId);
    if (isClosed) return;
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
          for (final fee in account.fees)
            for (final i in fee.installments)
              if (i.remainingCents > 0)
                CollectLine(
                  fee: fee,
                  installment: i,
                  due: InstallmentStanding.isDue(i.facts, today),
                  payIn: i.currency,
                ),
        ];
        // La plus ancienne d'abord, comme « Où en est… ».
        lines.sort(
          (a, b) => (a.installment.dueAt ?? '￿').compareTo(
            b.installment.dueAt ?? '￿',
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
                l.copyWith(
                  checked: switch (preset) {
                    CollectLate() => l.due,
                    CollectNothing() => false,
                    CollectFee(:final feeKey) => l.fee.key == feeKey,
                  },
                ),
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
      emit(next.copyWith(clearCash: true));
      return;
    }
    emit(
      _recorder
          .preview(
            studentId: s,
            academicYearId: y,
            plan: next.plan,
            mobileMoney: next.method == CollectMethod.mobileMoney,
          )
          .fold(
            (f) => next.copyWith(clearCash: true, cashFailure: f),
            (cash) => next.copyWith(clearCash: true, cash: cash),
          ),
    );
  }

  void _update(String chargeId, CollectLine Function(CollectLine) change) =>
      _emitLines([
        for (final l in state.lines)
          l.installment.chargeId == chargeId ? change(l) : l,
      ]);

  void toggle(String chargeId) =>
      _update(chargeId, (l) => l.copyWith(checked: !l.checked));

  /// « Tout cocher » / « Tout décocher » d'un groupe (échues ou à venir).
  void setGroup({required bool due, required bool checked}) => _emitLines([
    for (final l in state.lines)
      l.due == due ? l.copyWith(checked: checked) : l,
  ]);

  /// $ / FC : la saisie repart de « Tout » dans la nouvelle devise (M9).
  void payIn(String chargeId, String currency) => _update(
    chargeId,
    (l) => l.copyWith(
      payIn: currency,
      clearTyped: true,
      driver: CollectDriver.value,
    ),
  );

  /// Un montant tapé : la valeur à régler (devise du frais) ou ce que le
  /// parent donne (devise payée). `null` = « Tout ».
  void type(String chargeId, int? cents, {CollectDriver? driver}) => _update(
    chargeId,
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
    final p = state.payer;
    final result = await _recorder.record(
      studentId: studentId,
      academicYearId: yearId,
      plan: state.plan,
      mobileMoney: state.method == CollectMethod.mobileMoney
          ? CollectMobileMoney(
              operator: state.operator,
              reference: state.reference.trim(),
            )
          : null,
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

  /// Espèces ou mobile money. En mobile money, chaque frais repart dans sa
  /// devise : pas de conversion (§2.5).
  void setMethod(CollectMethod method) => _emitPreview(
    state.copyWith(
      method: method,
      given: const {},
      lines: [
        for (final l in state.lines)
          method == CollectMethod.mobileMoney && l.converted
              ? l.copyWith(
                  payIn: l.feeCurrency,
                  clearTyped: true,
                  driver: CollectDriver.value,
                )
              : l,
      ],
    ),
  );

  void setOperator(MobileMoneyOperator operator) =>
      emit(state.copyWith(operator: operator));

  void setReference(String reference) =>
      emit(state.copyWith(reference: reference));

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
