import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_host.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_seed.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_declaration_actions.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_attachment_capture.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_pay_flow.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_money_text.dart';
import 'package:school_app_flutter/features/expense/presentation/bridge/expense_staff_advance_bridge.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_v2_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_moved.dart';

/// Déposer, corriger, dupliquer : le formulaire, son écriture et sa pièce.
class ExpenseFormActions {
  final BuildContext context;
  final ExpenseRegisterHost host;
  final ExpenseMoved? onMoved;
  final String? agentName;

  /// La pastille de synchro se réveille.
  final VoidCallback onWritten;

  const ExpenseFormActions(
    this.context, {
    required this.host,
    required this.onMoved,
    required this.agentName,
    required this.onWritten,
  });

  Future<void> create() {
    final snapshot = host.snapshot;
    return open(
      ExpenseFormSeed.blank(
        types: [
          for (final type in snapshot.activeTypes)
            if (type.code != ExpenseStaffAdvance.typeCode) type,
        ],
        today: DateTime.now(),
      ),
    );
  }

  Future<void> edit(Expense expense) => open(ExpenseFormSeed.edit(expense));

  /// L'échéance d'une série : un dépôt ordinaire, prérempli.
  Future<void> prepare(ExpenseRecurrenceSeries series) =>
      open(ExpenseFormSeed.prepare(series, today: DateTime.now()));

  /// Une avance au personnel ne se duplique pas (B5) : la copie n'aurait pas
  /// de bloc R.H. et se paierait sans retenue. Caviardée, elle se reconnaît
  /// à son type.
  Future<void> duplicate(Expense expense) async {
    final type = host.snapshot.typesById[expense.typeId];
    if (expense.staffAdvance != null ||
        type?.code == ExpenseStaffAdvance.typeCode) {
      return;
    }
    await open(ExpenseFormSeed.duplicate(expense, today: DateTime.now()));
  }

  /// Rend la dépense enregistrée, ou `null` si la saisie a été abandonnée ou
  /// refusée. [announce] se tait quand un second geste suit — « corriger et
  /// renvoyer » n'a qu'un accusé, celui du renvoi.
  Future<Expense?> open(ExpenseFormSeed seed, {bool announce = true}) async {
    final cubit = host;
    final l10n = AppLocalizations.of(context)!;
    // Une nouvelle demande peut être une avance au personnel : la Paie en
    // saisit le bloc R.H. (spec « PaieDepBridge »).
    final bridge = seed.isEdit || seed.isPreparing
        ? null
        : ExpenseStaffAdvanceBridge.offeredIn(context);
    final advanceType = bridge == null
        ? null
        : ExpenseStaffAdvanceBridge.typeOf(cubit.snapshot.activeTypes);
    var bridged = false;
    final declaration = ExpenseDeclarationActions(context, host: host);
    Expense? written;
    final form = ExpenseFormV2Dialog.show(
      context,
      ExpenseFormV2Dialog(
        seed: seed,
        types: [
          for (final type in typesFor(seed.typeId))
            // Une échéance ne devient pas un dépôt en banque.
            if (!seed.isPreparing || type.code != ExpenseTiles.bankDepositCode)
              type,
          ?advanceType,
        ],
        rate: cubit.snapshot.usdToCdf,
        today: DateTime.now(),
        recordedByName: agentName,
        staffAdvanceTypeId: advanceType?.id,
        onStaffAdvance: () => bridged = true,
        captureVoucher: seed.isEdit ? null : declaration.voucherCapture,
        captureSupporting: ExpenseAttachments.captureFor(
          context,
          (l10n) => l10n.depFormSupporting,
        ),
        visaOnDeclare: declaration.visaOnDeclare,
        // « Corriger et renvoyer » tait l'accusé de la correction.
        resending: seed.isEdit && !announce,
        cashBalance: (currency) => ExpensePayFlow.balanceOf(context, currency),
        // Un échec garde le formulaire, et la saisie avec lui.
        onConfirm: (outcome) async {
          final result = await switch (outcome) {
            ExpenseFormRequest(:final draft) => cubit.save(draft),
            ExpenseFormDeclaration(:final draft) => cubit.declare(draft),
          };
          written = result.fold((_) => null, (saved) => saved);
          return written != null;
        },
      ),
    );
    final outcome = await form;
    if (!context.mounted) return null;
    if (bridged) {
      final written = await bridge?.request(context) ?? false;
      if (!written) return null;
      // La demande est écrite par la Paie : le registre la relit.
      await cubit.refresh();
      if (context.mounted) onWritten();
      return null;
    }
    final saved = written;
    if (outcome == null || saved == null) return null;
    onWritten();
    onMoved?.call(saved.id);
    if (outcome is ExpenseFormDeclaration) {
      declaration.announce(saved);
      return null;
    }
    // La pièce suit la demande, et ne la retient pas : son échec se dit seul.
    if (outcome case ExpenseFormRequest(:final supporting?)) {
      final attached = await ExpenseAttachments.attach(
        context,
        expenseId: saved.id,
        kind: ExpenseAttachmentKind.supporting,
        document: supporting,
      );
      if (!attached || !context.mounted) return saved;
    }
    if (seed.isEdit && seed.canRecur && _opened(outcome, saved)) {
      AppSnackBar.showError(context, l10n.depRecAlreadyOpened);
      return saved;
    }
    if (announce) {
      AppSnackBar.showSuccess(
        context,
        seed.isEdit
            ? l10n.expenseToastUpdated(saved.number ?? saved.title)
            : l10n.expenseToastCreated(ExpenseMoneyText.of(saved)),
      );
    }
    return saved;
  }

  /// La série s'est ouverte pendant la saisie : la case changée ici n'a plus
  /// d'effet, et il faut le dire.
  bool _opened(ExpenseFormOutcome outcome, Expense saved) {
    final latest = host.snapshot.expenses
        .where((e) => e.id == saved.id)
        .firstOrNull;
    final opened = latest?.recurrence;
    return opened != null &&
        outcome is ExpenseFormRequest &&
        outcome.draft.recurrenceFrequency != opened.frequency;
  }

  /// Les types offerts : actifs, plus celui de la dépense modifiée s'il a été
  /// masqué depuis — il la nomme encore.
  /// Les types que le formulaire propose. Une avance au personnel ne se
  /// dépose que depuis la Paie, avec son bloc R.H. (B5) ; corrigée ici, elle
  /// garde son type — en changer laisserait le bloc sur une dépense ordinaire.
  List<ExpenseType> typesFor(String currentTypeId) {
    final types = host.snapshot.types;
    for (final type in types) {
      if (type.id == currentTypeId &&
          type.code == ExpenseStaffAdvance.typeCode) {
        return [type];
      }
    }
    return [
      for (final type in types)
        if ((type.active || type.id == currentTypeId) &&
            type.code != ExpenseStaffAdvance.typeCode)
          type,
    ];
  }
}
