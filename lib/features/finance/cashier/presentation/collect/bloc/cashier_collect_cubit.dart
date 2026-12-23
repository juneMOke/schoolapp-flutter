import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_target.dart';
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

  /// Le versement à corriger, relu sur la tablette.
  final Future<Either<Failure, PaymentCorrectionOrigin>> Function(
    String paymentId,
  )?
  _loadOrigin;

  CashierCollectCubit(
    this._repository,
    this._payers,
    this._recorder, {
    required DateTime Function() schoolToday,
    DateTime Function()? now,
    Future<void> Function(String studentId, String academicYearId)?
    refreshLedger,
    Future<Either<Failure, PaymentCorrectionOrigin>> Function(String paymentId)?
    loadOrigin,
  }) : _loadOrigin = loadOrigin,
       _schoolToday = schoolToday,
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
    final loaded = await _repository.load(studentId, academicYearId);
    var account = loaded.fold((_) => null, (a) => a);
    CollectCorrection? correction;
    if (preset case CollectReplacing() when account != null) {
      correction = await _correctionOf(preset, account);
      // Le versement n'est plus là, ou n'est pas en espèces : rien à ressaisir.
      account = correction?.reopen(account);
    }
    final rates = await _repository.rates();
    final payers = await _knownPayers(studentId);
    if (isClosed || ticket != _ticket) return;
    _studentId = studentId;
    _yearId = academicYearId;
    if (account == null) {
      emit(
        CashierCollectState(
          status: CashierCollectStatus.failure,
          failure: loaded.fold(
            (failure) => failure,
            (_) => const CollectOriginMissingFailure(),
          ),
        ),
      );
      return;
    }
    final rate = ExchangeRates.at(
      rates,
      base: CurrencyCode.usd,
      quote: CurrencyCode.cdf,
      // Une correction se compte au taux du jour où l'argent est entré.
      moment: correction?.paidAt ?? _now(),
    );
    final lines = _linesOf(account);
    emit(
      CashierCollectState(
        status: CashierCollectStatus.ready,
        account: account,
        rateMicros: rate?.rateMicros,
        knownPayers: payers,
        payer: correction == null ? null : CollectPayer.of(correction.origin),
        correction: correction,
        lines: correction != null
            ? correction.prefill(lines, canConvert: rate != null)
            : [for (final l in lines) _preset(l, preset)],
      ),
    );
    _emitLines(state.lines);
  }

  /// Ce que le geste d'ouverture coche (I4).
  static CollectLine _preset(CollectLine l, CollectPreset preset) =>
      switch (preset) {
        CollectLate() => l.copyWith(checked: l.due),
        // « Encaisser ce frais » : tout ce qu'il en reste.
        CollectFee(:final feeKey) when l.key == feeKey => l.copyWith(
          checked: true,
          clearTyped: true,
        ),
        CollectFee() || CollectNothing() || CollectReplacing() => l,
      };

  /// Les frais ouverts, le plus ancien d'abord, comme « Où en est… ».
  List<CollectLine> _linesOf(CashierAccount account) {
    final today = _schoolToday();
    return [for (final fee in account.fees) ?CollectLine.of(fee, today)]..sort(
      (a, b) => CollectLine.compareDue(
        a.installments.first.dueAt,
        b.installments.first.dueAt,
      ),
    );
  }

  Future<List<CollectPayer>> _knownPayers(String studentId) async =>
      (await _payers(studentId)).fold(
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
      );

  Future<CollectCorrection?> _correctionOf(
    CollectReplacing preset,
    CashierAccount account,
  ) async {
    final origin = (await _loadOrigin?.call(
      preset.paymentId,
    ))?.fold((_) => null, (o) => o);
    if (origin == null ||
        !origin.isCash ||
        origin.studentId != account.student.studentId) {
      return null;
    }
    return CollectCorrection(
      origin: origin,
      reason: preset.reason,
      detail: preset.detail,
      student: account.student,
      byFee: CollectCorrection.feesOf(origin, account),
    );
  }

  /// « Mauvais élève » : le versement passe à [target] ; `null` le rend à
  /// l'élève d'origine. Le payeur reste, c'est le même argent.
  Future<void> moveTo(PaymentCorrectionTarget? target) async {
    final correction = state.correction;
    final yearId = _yearId;
    if (correction == null || yearId == null) return;
    if (state.submit == CollectSubmit.writing ||
        state.submit == CollectSubmit.done) {
      return;
    }
    final ticket = ++_ticket;
    final studentId = target?.studentId ?? correction.origin.studentId;
    final loaded = await _repository.load(studentId, yearId);
    final payers = await _knownPayers(studentId);
    if (isClosed || ticket != _ticket) return;
    final account = loaded.fold((_) => null, (a) => a);
    if (account == null) {
      emit(state.copyWith(submit: CollectSubmit.idle));
      emit(
        state.copyWith(
          submit: CollectSubmit.failed,
          submitFailure: const CollectStudentUnreadableFailure(),
        ),
      );
      return;
    }
    final next = correction.withTarget(target);
    final shown = target == null ? next.reopen(account) : account;
    _studentId = studentId;
    _emitPreview(
      state.copyWith(
        account: shown,
        knownPayers: payers,
        correction: next,
        lines: next.prefill(
          _linesOf(shown),
          canConvert: state.rateMicros != null,
        ),
        submit: CollectSubmit.idle,
      ),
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
    final payer = p == null
        ? null
        : CollectPayerInput(
            lastName: p.lastName,
            middleName: p.middleName,
            firstName: p.firstName,
            phone: p.phone,
            relationship: p.relationship,
          );
    final correction = state.correction;
    final result = correction == null
        ? await _recorder.record(
            studentId: studentId,
            academicYearId: yearId,
            plan: state.plan,
            payer: payer,
          )
        : await _recorder.replace(
            correction: correction,
            studentId: studentId,
            academicYearId: yearId,
            plan: state.plan,
            payer: payer,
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
    final read = (await _repository.load(
      studentId,
      yearId,
    )).fold((_) => null, (a) => a);
    // Le compte se compare comme il a été montré : l'origine encore là, ses
    // tranches rouvertes.
    final correction = state.correction;
    final fresh =
        read == null || correction == null || correction.target != null
        ? read
        : correction.reopen(read);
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
