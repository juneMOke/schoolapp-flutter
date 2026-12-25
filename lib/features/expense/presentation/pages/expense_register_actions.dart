import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_host.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_seed.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_declaration_actions.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_attachment_capture.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_payment_request.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_pay_flow.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_money_text.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_dialog.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_thread_composer.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/form/expense_form_dialog.dart';
import 'package:school_app_flutter/features/expense/presentation/bridge/expense_staff_advance_bridge.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_sheet_support_factory.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_v2_dialog.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes du registre, orchestrés : modale, écriture, accusé (spec §9).
///
/// Toute écriture produit un accusé — c'est la contrepartie de l'absence de
/// confirmations. Supprimer offre un « Annuler » dans le toast (D4), qui ne
/// ralentit pas le cas nominal comme le ferait une boîte de dialogue.
class ExpenseRegisterActions {
  final BuildContext context;

  /// L'écran qui pose les gestes ; `null` : le registre v1.
  final ExpenseRegisterHost? host;

  /// Une dépense vient de bouger ici : l'écran l'éclaire.
  final ValueChanged<String>? onMoved;

  /// Le poste joint-il le serveur, au moment où on le demande : décider
  /// l'exige, imprimer le bon aussi.
  final bool Function() online;

  const ExpenseRegisterActions(
    this.context, {
    this.host,
    this.onMoved,
    this.online = _always,
  });

  static bool _always() => true;

  ExpenseRegisterHost get _cubit =>
      host ?? context.read<ExpenseRegisterCubit>();

  Future<void> create() {
    final snapshot = _cubit.snapshot;
    return _openForm(
      ExpenseFormSeed.blank(
        types: [
          for (final type in snapshot.activeTypes)
            if (type.code != ExpenseStaffAdvance.typeCode) type,
        ],
        today: DateTime.now(),
      ),
    );
  }

  Future<void> edit(Expense expense) =>
      _openForm(ExpenseFormSeed.edit(expense));

  /// Une avance au personnel ne se duplique pas (B5) : la copie n'aurait pas
  /// de bloc R.H. et se paierait sans retenue. Caviardée, elle se reconnaît
  /// à son type.
  Future<void> duplicate(Expense expense) async {
    final type = _cubit.snapshot.typesById[expense.typeId];
    if (expense.staffAdvance != null ||
        type?.code == ExpenseStaffAdvance.typeCode) {
      return;
    }
    await _openForm(ExpenseFormSeed.duplicate(expense, today: DateTime.now()));
  }

  /// Rend la dépense enregistrée, ou `null` si la saisie a été abandonnée ou
  /// refusée. [announce] se tait quand un second geste suit — « corriger et
  /// renvoyer » n'a qu'un accusé, celui du renvoi.
  Future<Expense?> _openForm(
    ExpenseFormSeed seed, {
    bool announce = true,
  }) async {
    final cubit = _cubit;
    final l10n = AppLocalizations.of(context)!;
    // Une nouvelle demande peut être une avance au personnel : la Paie en
    // saisit le bloc R.H. (spec « PaieDepBridge »).
    final bridge = seed.isEdit
        ? null
        : ExpenseStaffAdvanceBridge.offeredIn(context);
    final advanceType = bridge == null
        ? null
        : ExpenseStaffAdvanceBridge.typeOf(cubit.snapshot.activeTypes);
    var bridged = false;
    final declaration = ExpenseDeclarationActions(context, host: host);
    final form = host == null
        ? showExpenseFormDialog(
            context,
            seed: seed,
            types: [..._formTypes(seed.typeId), ?advanceType],
            rate: cubit.snapshot.usdToCdf,
            today: DateTime.now(),
            recordedByName: _agentName(),
            staffAdvanceTypeId: advanceType?.id,
            onStaffAdvance: () => bridged = true,
            captureVoucher: seed.isEdit ? null : declaration.voucherCapture,
            visaOnDeclare: declaration.visaOnDeclare,
          )
        : ExpenseFormV2Dialog.show(
            context,
            ExpenseFormV2Dialog(
              seed: seed,
              types: [..._formTypes(seed.typeId), ?advanceType],
              rate: cubit.snapshot.usdToCdf,
              today: DateTime.now(),
              recordedByName: _agentName(),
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
              cashBalance: (currency) =>
                  ExpensePayFlow.balanceOf(context, currency),
            ),
          );
    final outcome = await form;
    if (!context.mounted) return null;
    if (bridged) {
      final written = await bridge?.request(context) ?? false;
      if (!written) return null;
      // La demande est écrite par la Paie : le registre la relit.
      await cubit.refresh();
      if (context.mounted) _notifyLocalWrite();
      return null;
    }
    final draft = switch (outcome) {
      null => null,
      ExpenseFormRequest(:final draft) => draft,
      ExpenseFormDeclaration(:final draft) =>
        await declaration.declare(draft).then((_) => null),
    };
    if (draft == null || !context.mounted) return null;
    final result = await cubit.save(draft);
    if (!context.mounted) return null;
    // La pièce suit la demande, et ne la retient pas : son échec se dit seul.
    final supporting = outcome is ExpenseFormRequest
        ? outcome.supporting
        : null;
    final written = result.fold((_) => null, (saved) => saved);
    var attached = true;
    if (supporting != null && written != null) {
      attached = await ExpenseAttachments.attach(
        context,
        expenseId: written.id,
        kind: ExpenseAttachmentKind.supporting,
        document: supporting,
      );
      if (!context.mounted) return written;
    }
    return result.fold(
      (_) {
        AppSnackBar.showError(context, l10n.expenseWriteFailed);
        return null;
      },
      (saved) {
        _notifyLocalWrite();
        onMoved?.call(saved.id);
        if (announce && attached) {
          AppSnackBar.showSuccess(
            context,
            seed.isEdit
                ? l10n.expenseToastUpdated(_name(saved))
                : l10n.expenseToastCreated(ExpenseMoneyText.of(saved)),
          );
        }
        return saved;
      },
    );
  }

  Future<void> open(Expense expense, {bool startRefusing = false}) async {
    final cubit = _cubit;
    // Le fil se lit avant d'ouvrir : une lecture locale est immédiate, et la
    // fiche n'a donc ni squelette ni erreur à porter. `null` = illisible.
    final thread = (await cubit.thread(expense.id)).fold((_) => null, (m) => m);
    if (!context.mounted) return;
    final snapshot = cubit.snapshot;
    final declaration = expense.isDeclaration
        ? ExpenseDeclarationActions(context, host: host).support
        : null;
    // Commenter est le seul geste qui ne ferme pas la fiche : on commente en
    // lisant. Il écrit puis relit le fil, et la fiche le réaffiche.
    Future<ExpenseCommentResult> onComment(String body) =>
        _comment(expense, body);
    final sheet = host == null
        ? showExpenseDetailDialog(
            context,
            expense: expense,
            type: snapshot.typesById[expense.typeId],
            reader: snapshot.usdReader,
            thread: thread,
            startRefusing: startRefusing,
            accountId: _agentId(),
            onComment: onComment,
            declaration: declaration,
          )
        : ExpenseSheet.show(
            context,
            ExpenseSheet(
              expense: expense,
              type: snapshot.typesById[expense.typeId],
              reader: snapshot.usdReader,
              thread: thread,
              startRefusing: startRefusing,
              accountId: _agentId(),
              onComment: onComment,
              declaration: declaration,
              support: ExpenseSheetSupportFactory.of(
                context,
                online: online(),
                onAttached: _notifyLocalWrite,
              ),
            ),
          );
    final outcome = await sheet;
    if (outcome == null || !context.mounted) return;
    // Un pull a pu redescendre la ligne pendant que la fiche était ouverte :
    // on repart de ce que le registre porte maintenant.
    final latest = cubit.snapshot.expenses.firstWhere(
      (e) => e.id == expense.id,
      orElse: () => expense,
    );
    switch (outcome) {
      case ExpenseDetailShortcut(:final choice):
        switch (choice) {
          case ExpenseDetailChoice.withdraw:
            await withdraw(latest);
          case ExpenseDetailChoice.duplicate:
            await duplicate(latest);
          case ExpenseDetailChoice.edit:
            await edit(latest);
          case ExpenseDetailChoice.redeclare:
            await ExpenseDeclarationActions(context, host: host).redeclare(
              latest,
              types: _formTypes(latest.typeId),
              rate: snapshot.usdToCdf,
              recordedByName: _agentName(),
            );
        }
      // « Corriger et renvoyer » est DEUX gestes dans l'ordre (F32) : le
      // contenu, puis le renvoi. La poussée de contenu ne transitionne
      // jamais — c'est le renvoi qui réengage la demande.
      case ExpenseDetailGesture(gesture: ExpenseGesture.resubmit):
        await correctAndResend(latest);
      case ExpenseDetailGesture(:final gesture, :final note):
        await applyGesture(latest, gesture, note: note);
    }
  }

  /// Écrit un commentaire au fil, puis le relit.
  ///
  /// L'échec ne passe **pas** par un toast : une `SnackBar` levée sous une
  /// modale est inatteignable, et l'agent croirait son message parti. Le
  /// champ le dit lui-même.
  Future<ExpenseCommentResult> _comment(Expense expense, String body) async {
    final cubit = _cubit;
    final written = await cubit.applyGesture(
      expense,
      ExpenseGesture.comment,
      note: body,
      actorName: _agentName(),
    );
    if (written.isLeft()) return (sent: false, thread: null);
    if (context.mounted) _notifyLocalWrite();
    // Le message est écrit : une relecture manquée ne le défait pas, et
    // annoncer « non envoyé » ferait retaper un message que le fil porte déjà.
    final thread = (await cubit.thread(expense.id)).fold((_) => null, (m) => m);
    return (sent: true, thread: thread);
  }

  Future<void> correctAndResend(Expense expense) async {
    final saved = await _openForm(
      ExpenseFormSeed.edit(expense),
      announce: false,
    );
    // Saisie abandonnée : la demande reste refusée ou retirée, telle qu'elle
    // était. Renvoyer un contenu que l'agent n'a pas validé serait pire que
    // ne rien faire.
    if (saved == null || !context.mounted) return;
    await applyGesture(saved, ExpenseGesture.resubmit);
  }

  /// Pose un geste du circuit et l'annonce.
  ///
  /// Deux échecs, deux phrases : un **conflit** dit que l'état a bougé sous
  /// l'écran — « Réessayez » n'y aiderait pas —, tout le reste est une panne
  /// d'écriture locale.
  Future<void> applyGesture(
    Expense expense,
    ExpenseGesture gesture, {
    String note = '',
  }) async {
    final cubit = _cubit;
    final l10n = AppLocalizations.of(context)!;
    final decides = host != null && gesture.decides;
    if (decides && !online()) {
      AppSnackBar.showError(context, l10n.depRegNeedsNetwork);
      return;
    }
    if (gesture == ExpenseGesture.reopen &&
        expense.isDeclaration &&
        !await ExpenseDeclarationActions(
          context,
          host: host,
        ).confirmCancellable(expense)) {
      return;
    }
    if (!context.mounted) return;
    ExpensePaymentRequest? payment;
    if (gesture == ExpenseGesture.pay) {
      payment = await ExpensePayFlow.run(
        context,
        expense,
        type: _cubit.snapshot.typesById[expense.typeId],
        captureInvoice: ExpenseAttachments.captureFor(
          context,
          (l10n) => l10n.depPayInvoice,
        ),
      );
      if (payment == null || !context.mounted) return;
    }
    final result = await cubit.applyGesture(
      expense,
      gesture,
      note: note,
      actorName: _agentName(),
      advancePayment: payment?.advance,
      payment: payment?.choice,
    );
    if (!context.mounted) return;
    if (decides && result.isRight()) {
      return _announceDecision(expense, gesture);
    }
    // La facture suit le paiement, jamais l'inverse : elle ne le retient pas.
    final invoice = payment?.invoice;
    var attached = true;
    if (invoice != null && result.isRight()) {
      attached = await ExpenseAttachments.attach(
        context,
        expenseId: expense.id,
        kind: ExpenseAttachmentKind.invoice,
        document: invoice,
      );
      if (!context.mounted) return;
    }
    result.fold(
      (failure) => AppSnackBar.showError(
        context,
        failure is ConflictFailure
            ? l10n.expenseGestureRefused
            : l10n.expenseWriteFailed,
      ),
      (_) {
        _notifyLocalWrite();
        onMoved?.call(expense.id);
        // L'échec de la pièce est déjà affiché : l'accusé du geste
        // l'effacerait.
        if (!attached) return;
        AppSnackBar.showSuccess(
          context,
          expenseGestureToast(
            l10n,
            gesture,
            _name(expense),
            declaration: expense.isDeclaration,
          ),
        );
      },
    );
  }

  /// Une décision s'annonce sur la réponse du serveur, pas sur l'écriture
  /// locale. Sans réponse à temps, elle est « en cours d'envoi » — jamais
  /// « refusée ».
  Future<void> _announceDecision(
    Expense expense,
    ExpenseGesture gesture,
  ) async {
    final cubit = _cubit;
    final l10n = AppLocalizations.of(context)!;
    _notifyLocalWrite();
    onMoved?.call(expense.id);
    final di = GetIt.instance;
    final receipt = di.isRegistered<ExpenseGestureReceipts>()
        ? await di<ExpenseGestureReceipts>().ofLatest(expense.id)
        : ExpenseReceipt.accepted;
    if (receipt == ExpenseReceipt.refused) await cubit.refresh();
    if (!context.mounted) return;
    switch (receipt) {
      case ExpenseReceipt.accepted:
        AppSnackBar.showSuccess(
          context,
          expenseGestureToast(
            l10n,
            gesture,
            _name(expense),
            declaration: expense.isDeclaration,
          ),
        );
      case ExpenseReceipt.sending:
        AppSnackBar.showInfo(context, l10n.depAckSending(_name(expense)));
      case ExpenseReceipt.refused:
        AppSnackBar.showError(context, l10n.depAckRefused(_name(expense)));
    }
  }

  Future<void> withdraw(Expense expense) async {
    final cubit = _cubit;
    final l10n = AppLocalizations.of(context)!;
    final result = await cubit.withdraw(expense);
    if (!context.mounted) return;
    result.fold(
      (failure) => AppSnackBar.showError(
        context,
        failure is ConflictFailure
            ? l10n.depRegPaidLocked
            : l10n.expenseWriteFailed,
      ),
      (_) {
        _notifyLocalWrite();
        onMoved?.call(expense.id);
        AppSnackBar.showSuccess(
          context,
          l10n.expenseToastWithdrawn(_name(expense)),
          actionLabel: l10n.expenseToastUndo,
          duration: AppSnackBar.undoDuration,
          onAction: () => _restore(cubit, expense, l10n),
        );
      },
    );
  }

  Future<void> _restore(
    ExpenseRegisterHost cubit,
    Expense expense,
    AppLocalizations l10n,
  ) async {
    final result = await cubit.restore(expense);
    if (!context.mounted) return;
    result.fold(
      (_) => AppSnackBar.showError(context, l10n.expenseWriteFailed),
      (_) {
        _notifyLocalWrite();
        onMoved?.call(expense.id);
        AppSnackBar.showSuccess(
          context,
          l10n.expenseToastRestored(_name(expense)),
        );
      },
    );
  }

  /// Les types offerts : actifs, plus celui de la dépense modifiée s'il a été
  /// masqué depuis — il la nomme encore.
  /// Les types que le formulaire propose. Une avance au personnel ne se
  /// dépose que depuis la Paie, avec son bloc R.H. (B5) ; corrigée ici, elle
  /// garde son type — en changer laisserait le bloc sur une dépense ordinaire.
  List<ExpenseType> _formTypes(String currentTypeId) {
    final types = _cubit.snapshot.types;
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

  static String _name(Expense expense) => expense.number ?? expense.title;

  /// L'identifiant du compte, pour reconnaître ses propres messages dans le
  /// fil (F24) — jamais le nom : deux homonymes dans une école suffiraient à
  /// s'attribuer les messages l'un de l'autre. Vide sur une session héritée,
  /// et il vaut alors `null` : mieux vaut ne reconnaître personne que tout le
  /// monde.
  String? _agentId() {
    final id = PermissionGate.maybeBlocOf(context)?.state.user?.id;
    return id == null || id.isEmpty ? null : id;
  }

  /// L'agent est pris de la session, jamais saisi.
  String? _agentName() {
    final user = PermissionGate.maybeBlocOf(context)?.state.user;
    if (user == null) return null;
    final name = '${user.lastName} ${user.firstName}'.trim();
    return name.isEmpty ? null : name;
  }

  /// Pousse sans attendre le prochain battement ; un harnais sans pastille de
  /// synchro n'a rien à pousser.
  void _notifyLocalWrite() {
    try {
      context.read<SyncStatusCubit>().notifyLocalWrite();
    } on ProviderNotFoundException {
      // Aucune pastille montée : le battement poussera.
    }
  }
}
