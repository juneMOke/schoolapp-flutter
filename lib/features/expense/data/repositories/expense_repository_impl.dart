import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_calendar.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_error_codes.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_recurrence_row.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_payment_choice.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_gesture_columns.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_local_model.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_local_model.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_type_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/data/mappers/expense_mappers.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_gesture_payload.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_models.dart';
import 'package:school_app_flutter/features/expense/data/repositories/expense_advance_rules.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_advance_payment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_message.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_advance_guard.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_repository.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_policy.dart';

/// Le registre du poste : lecture locale, écriture locale **et** mise en file.
///
/// Toute écriture exige un agent connecté : le serveur compare `authorId` au
/// compte du jeton, et une entrée sans auteur serait refusée — terminal, donc
/// perdue. Mieux vaut refuser la saisie tout de suite.
class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseReadDao _reader;
  final ExpenseWriteDao _writer;
  final ExpenseTypeDao _types;
  final ExpenseMessageDao _messages;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final ExchangeRateReader _rates;

  /// Pousse après chaque écriture, sans attendre le battement ; `null` dans
  /// un harnais sans moteur.
  final SyncEngine? _syncEngine;

  /// La Paie, qui sait si une avance a déjà une retenue ; absente (tests),
  /// aucune réouverture n'est retenue.
  final ExpenseAdvanceGuard? _advanceGuard;

  /// Jour de rentrée de l'année courante (référentiel), ou `null`.
  final Future<DateTime?> Function() _schoolYearStart;
  final DateTime Function() _now;

  const ExpenseRepositoryImpl({
    required ExpenseReadDao reader,
    required ExpenseWriteDao writer,
    required ExpenseTypeDao types,
    required ExpenseMessageDao messages,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    required ExchangeRateReader rates,
    required Future<DateTime?> Function() schoolYearStart,
    SyncEngine? syncEngine,
    ExpenseAdvanceGuard? advanceGuard,
    DateTime Function() now = DateTime.now,
  }) : _reader = reader,
       _advanceGuard = advanceGuard,
       _writer = writer,
       _types = types,
       _messages = messages,
       _currentUser = currentUser,
       _ids = ids,
       _rates = rates,
       _syncEngine = syncEngine,
       _schoolYearStart = schoolYearStart,
       _now = now;

  @override
  Future<Either<Failure, ExpenseRegisterSnapshot>> loadRegister() async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    try {
      final types = await _types.typesForSchool(schoolId);
      final rows = await _reader.expensesForSchool(schoolId);
      // Le taux ne fait jamais échouer la lecture : sans lui, l'écran montre
      // la paire brute (A5). Vérité stricte, pas de repli sur le plus ancien —
      // c'est un écran de direction, pas un guichet.
      final rate = ExchangeRates.at(
        await _rates.forCurrentSchool(),
        base: CurrencyCode.usd,
        quote: CurrencyCode.cdf,
        moment: _now(),
      );
      final yearStart = await _yearStart();
      return Right(
        ExpenseRegisterSnapshot(
          types: [for (final t in types) t.toEntity()],
          expenses: [for (final r in rows) ?r.toEntity()],
          usdToCdf: rate,
          anchor: SchoolYearAnchor.fromStartDate(yearStart),
          yearStart: yearStart,
          messageCounts: await _messages.countsForSchool(schoolId),
          declarationNotes: await _messages.declarationNotesForSchool(schoolId),
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Registre local illisible : $e'));
    }
  }

  @override
  Future<Either<Failure, Expense?>> find(String expenseId) async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    try {
      final row = await _reader.find(expenseId);
      return Right(row?.schoolId == schoolId ? row?.toEntity() : null);
    } catch (e) {
      return Left(StorageFailure('Dépense illisible : $e'));
    }
  }

  @override
  Future<Either<Failure, List<ExpenseMessage>>> thread(String expenseId) async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    try {
      final rows = await _messages.threadFor(expenseId, schoolId: schoolId);
      // Un message dont l'horloge est illisible est écarté plutôt que placé au
      // hasard : le fil se lit dans l'ordre ou ne se lit pas.
      return Right([for (final row in rows) ?row.toEntity()]);
    } catch (e) {
      return Left(StorageFailure('Fil local illisible : $e'));
    }
  }

  Future<bool> _hasType(String schoolId, Expense expense, String code) async {
    final types = await _types.typesForSchool(schoolId);
    return types.any((t) => t.id == expense.typeId && t.code == code);
  }

  @override
  Future<Either<Failure, Unit>> applyGesture(
    Expense expense,
    ExpenseGesture gesture, {
    String note = '',
    String? actorName,
    ExpenseAdvancePayment? advancePayment,
    ExpensePaymentChoice? payment,
  }) async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    final actorId = _currentUser.uid;
    if (actorId == null) return const Left(_noAgent);
    // Le motif de « Payer quand même » s'écrit aussi au fil (contrat §2.3).
    final paid = gesture == ExpenseGesture.pay ? payment : null;
    final shortfall = paid?.insufficientFundsReason?.trim();
    if (shortfall != null && !ExpensePaymentChoice.acceptsReason(shortfall)) {
      return const Left(_noReason);
    }
    final body = shortfall ?? note.trim();
    // Le miroir local des deux refus que le serveur oppose (`REASON_REQUIRED`,
    // et un commentaire vide qui n'est pas un commentaire). Les attraper ici
    // évite de fabriquer un geste qui mourrait terminal à l'accusé.
    if (body.isEmpty &&
        (gesture.requiresNote || gesture == ExpenseGesture.comment)) {
      return const Left(_noReason);
    }
    try {
      // La demande passée peut dater : un pull ou une décision prise sur ce
      // poste a pu la déplacer depuis que l'écran l'a lue. C'est la ligne
      // relue qui juge, jamais la copie de l'appelant.
      final row = await _reader.find(expense.id);
      final current = row?.toEntity();
      if (row == null || current == null) {
        return const Left(NotFoundFailure('Dépense inconnue'));
      }
      if (!ExpenseGesturePolicy.allows(gesture, current, accountId: actorId)) {
        return const Left(_staleGesture);
      }
      final staffAdvance = current.staffAdvance;
      // Une avance caviardée (sans `hr.pay.read`) arrive sans son bloc : c'est
      // son type qui la nomme, et sa caisse doit tout de même porter le mois
      // et la preuve.
      final isAdvance =
          staffAdvance != null ||
          await _hasType(schoolId, current, ExpenseStaffAdvance.typeCode);
      final advance = gesture == ExpenseGesture.pay && isAdvance
          ? advancePayment
          : null;
      if (gesture == ExpenseGesture.pay && isAdvance) {
        if (advance == null ||
            !ExpenseAdvanceRules.proves(
              advance,
              paid?.source ?? current.fundingSource,
            )) {
          return const Left(ExpenseAdvanceRules.proofRequired);
        }
        // La paie choisie a pu se fermer depuis l'ouverture de la modale
        // (un autre poste a soumis) : la retenue tomberait sur un mois figé.
        if (!(await _advanceGuard?.acceptsFirstMonth(advance.firstMonth) ??
            true)) {
          return const Left(ExpenseAdvanceRules.monthClosed);
        }
      }
      // Le miroir de `BANK_DEPOSIT_REQUIRES_CASH` : l'argent déposé sort du
      // tiroir, d'où qu'on dise le payer.
      if (gesture == ExpenseGesture.pay &&
          (paid?.source ?? current.fundingSource) !=
              ExpenseFundingSource.cash &&
          await _hasType(schoolId, current, ExpenseTiles.bankDepositCode)) {
        return const Left(_depositNeedsCash);
      }
      // Le serveur ne consulte la Paie qu'à la réouverture d'une avance
      // payée : avant, aucune avance n'est née.
      if (gesture == ExpenseGesture.reopen &&
          isAdvance &&
          current.status == ExpenseStatus.paid) {
        if (await _advanceGuard?.isDeducted(current.id) ?? false) {
          return const Left(ExpenseAdvanceRules.deducted);
        }
        if (await _advanceGuard?.isMonthLocked(
              current.id,
              firstMonth: staffAdvance?.firstMonth,
            ) ??
            false) {
          return const Left(ExpenseAdvanceRules.monthLocked);
        }
      }
      // Le fil ordonne les gestes sur son horloge (F31) : un geste daté avant
      // le dernier message — une horloge de tablette corrigée vers l'arrière
      // — doublerait ce qui le précède, déclaration comprise. Il prend donc
      // au moins la milliseconde qui suit.
      final last = current.lastMessageAt?.toUtc();
      final clock = _now();
      final now = last != null && !clock.toUtc().isAfter(last)
          ? last.add(const Duration(milliseconds: 1))
          : clock;
      final messageId = _ids.newId();
      final before = row.toMap();
      final columns = <String, Object?>{
        ...ExpenseGestureColumns.of(
          gesture,
          actorId: actorId,
          actorName: actorName,
          at: now,
          reason: body,
          mode: current.mode,
        ),
        // La caisse suit la source du paiement, pas celle de la demande.
        if (paid != null) ...{
          'funding_source': paid.source.wireValue,
          'insufficient_funds_reason': shortfall,
        },
        // La première retenue est connue de la tablette dès le paiement :
        // la Paie projette l'avance sans attendre l'accusé.
        if (advance != null && staffAdvance != null)
          'staff_advance': staffAdvance
              .withFirstMonth(advance.firstMonth)
              .encode(),
      };
      await _messages.appendGesture(
        ExpenseMessageLocalModel.at(
          now,
          id: messageId,
          schoolId: schoolId,
          expenseId: current.id,
          body: body,
          act: gesture.act,
          authorId: actorId,
          authorName: actorName,
        ),
        columns: columns,
        bumpsReminder: gesture == ExpenseGesture.remind,
        entry: OutboxEntry(
          id: ExpenseWriteDao.gestureEntryId(messageId),
          aggregateType: ExpenseWriteDao.gestureAggregateType,
          aggregateId: current.id,
          operation: OutboxOperation.create,
          payload: jsonEncode(
            ExpenseGesturePayload(
              expenseId: current.id,
              gesture: gesture,
              messageId: messageId,
              body: body,
              decidedAt: now.toUtc().toIso8601String(),
              // F32 — seul le renvoi porte l'horloge du contenu qu'il croit en
              // place : le serveur refuse tant que sa copie est plus ancienne,
              // et le validateur ne relit jamais le texte qui l'avait fait
              // refuser.
              expectedClientUpdatedAt: gesture == ExpenseGesture.resubmit
                  ? current.clientUpdatedAt.toUtc().toIso8601String()
                  : null,
              authorId: actorId,
              advance: advance,
              fundingSource: paid?.source.wireValue,
              insufficientFundsReason: shortfall,
              undo: {for (final key in columns.keys) key: before[key]},
              basedOn: row.serverUpdatedAt,
            ).toJson(),
          ),
          // Sans école, l'entrée deviendrait inéligible au flush scopé.
          schoolId: schoolId,
          createdAt: now.millisecondsSinceEpoch,
        ),
      );
      _flush();
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Geste non enregistré : $e'));
    }
  }

  @override
  Future<Either<Failure, Expense>> save(ExpenseDraft draft) async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    final authorId = _currentUser.uid;
    if (authorId == null) return const Left(_noAgent);
    try {
      final now = _now();
      final id = draft.id ?? _ids.newId();
      final previous = await _reader.find(id);
      final expense = Expense(
        id: id,
        typeId: draft.typeId,
        title: draft.title.trim(),
        description: _blankToNull(draft.description),
        amountInCents: draft.amountInCents,
        currency: CurrencyCode.normalize(draft.currency),
        // Le circuit n'est pas une saisie : une demande neuve naît en attente,
        // une modification garde l'état que le serveur a arrêté (D8, F20).
        status: previous == null
            ? ExpenseStatus.pending
            : ExpenseStatus.fromWire(previous.status),
        paidOn: ExpenseDay.tryParse(previous?.paidOn),
        expenseDate: ExpenseDay.of(draft.expenseDate),
        supplier: _blankToNull(draft.supplier),
        // Le formulaire des Dépenses ne porte pas le bloc R.H. : corrigée ici,
        // une avance le garde — sans lui, elle se paierait sans retenue.
        staffAdvance:
            draft.staffAdvance ??
            ExpenseStaffAdvance.tryParse(previous?.staffAdvance),
        fundingSource: draft.fundingSource,
        recordedById: authorId,
        recordedByName: draft.recordedByName,
        clientUpdatedAt: now.toUtc(),
      );
      final row = ExpenseLocalModel.forLocalWrite(
        expense,
        schoolId: schoolId,
        nowMs: now.millisecondsSinceEpoch,
        previous: previous,
        recurrence: previous == null
            ? ExpenseRecurrenceRow.forCreation(
                frequency: draft.recurrenceFrequency,
                id: draft.recurrenceId,
                dueDate: draft.recurrenceDueDate,
              )
            : previous.recurrence.edited(
                wanted: draft.recurrenceFrequency?.wireValue,
                refused: await _leavesSeries(previous, schoolId),
              ),
      );
      await _writer.saveExpense(
        row: row,
        request: ExpenseSyncRequestDto(
          expense: row.toInput(),
          authorId: authorId,
        ),
        nowMs: now.millisecondsSinceEpoch,
      );
      _flush();
      return Right(row.toEntity()!);
    } catch (e) {
      return Left(StorageFailure('Dépense non enregistrée : $e'));
    }
  }

  /// Corrigée après un refus de sa série, la dépense en sort — sauf si
  /// l'échéance déjà prise s'est libérée depuis : hors série, elle resterait
  /// à préparer, et quelqu'un la préparerait deux fois.
  Future<bool> _leavesSeries(ExpenseLocalModel row, String schoolId) async {
    final code = row.syncErrorCode;
    if (!ExpenseErrorCodes.recurrenceRefusals.contains(code)) return false;
    if (code != ExpenseErrorCodes.recurrenceAlreadyPrepared) return true;
    for (final other in await _reader.expensesForSchool(schoolId)) {
      if (other.id != row.id &&
          // Refusée sans jamais y entrer, elle ne tient rien au serveur.
          (other.expenseNumber != null ||
              other.syncStatus != ExpenseSyncState.rejected.dbValue) &&
          other.recurrence.id == row.recurrence.id &&
          other.recurrence.dueDate == row.recurrence.dueDate &&
          ExpenseRecurrenceCalendar.handles((
            dueDate: row.recurrence.dueDay ?? DateTime(0),
            status: ExpenseStatus.fromWire(other.status),
            deleted: other.deletedAt != null,
          ))) {
        return true;
      }
    }
    return false;
  }

  @override
  Future<Either<Failure, Unit>> withdraw(Expense expense) =>
      _setWithdrawn(expense.id, deleted: true);

  @override
  Future<Either<Failure, Unit>> restore(Expense expense) =>
      _setWithdrawn(expense.id, deleted: false);

  Future<Either<Failure, Unit>> _setWithdrawn(
    String expenseId, {
    required bool deleted,
  }) async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    final authorId = _currentUser.uid;
    if (authorId == null) return const Left(_noAgent);
    try {
      final row = await _reader.find(expenseId);
      if (row == null) return const Left(NotFoundFailure('Dépense inconnue'));
      // L'argent est sorti : elle ne s'efface plus, quelle que soit la source
      // (le serveur répondrait `EXPENSE_PAID_LOCKED`). Relu en base, pas sur
      // l'écran : elle a pu être payée depuis.
      if (deleted && row.status == ExpenseStatus.paid.wireValue) {
        return const Left(ConflictFailure('Dépense payée'));
      }
      final now = _now();
      final changedAt = now.toUtc().toIso8601String();
      final nowMs = now.millisecondsSinceEpoch;
      // Jamais acceptée par le serveur : il n'y a rien à retirer chez lui, et
      // un retrait mis en file y attendrait un numéro qui ne viendra pas. Le
      // DAO revérifie l'état dans sa transaction : accusée entre-temps, la
      // dépense repasse par la file.
      final neverAccepted =
          row.expenseNumber == null &&
          row.syncStatus == ExpenseSyncState.rejected.dbValue;
      if (neverAccepted &&
          await _writer.setLocalOnlyWithdrawal(
            expenseId: expenseId,
            deletedAt: deleted ? changedAt : null,
            nowMs: nowMs,
          )) {
        return const Right(unit);
      }
      await _writer.setWithdrawal(
        payload: ExpenseWithdrawalPayload(
          expenseId: expenseId,
          deleted: deleted,
          changedAt: changedAt,
          authorId: authorId,
        ),
        schoolId: schoolId,
        nowMs: nowMs,
      );
      _flush();
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Retrait non enregistré : $e'));
    }
  }

  static const _noAgent = ValidationFailure(
    'Aucun utilisateur courant : dépense non enregistrée.',
  );

  static const _depositNeedsCash = ValidationFailure(
    'Un dépôt en banque sort toujours de la caisse',
  );
  static const _noReason = ValidationFailure(
    'Ce geste demande un motif : dépense inchangée.',
  );

  /// L'état a bougé sous l'écran — le geste n'est plus celui qu'on croyait
  /// faire. Refuser est la seule conduite sûre : l'appliquer quand même
  /// écrirait une transition absente de la table.
  ///
  /// **Un conflit, pas une saisie invalide** : rien n'est à corriger dans ce
  /// que l'agent a tapé, et « Réessayez » ne l'aiderait pas. L'écran doit le
  /// dire autrement, et c'est le type qui le lui permet.
  static const _staleGesture = ConflictFailure(
    'La demande a changé d\'état : geste abandonné.',
  );

  /// Le moteur ne lève jamais, et se tait hors ligne.
  void _flush() {
    final engine = _syncEngine;
    if (engine != null) unawaited(engine.flush());
  }

  Future<DateTime?> _yearStart() async {
    try {
      return await _schoolYearStart();
    } catch (_) {
      return null;
    }
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
