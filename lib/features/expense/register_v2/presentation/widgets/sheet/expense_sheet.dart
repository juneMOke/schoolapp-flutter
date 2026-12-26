import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_voucher_image.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_stamped_body.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_message.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_money.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_declaration_support.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_actions.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_rejection.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_situation_note.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_thread_composer.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_thread_panel.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_voucher_panel.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_sheet_support.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_attachments.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_chain.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_details.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_header.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_reason.dart';

/// La fiche d'une dépense (Registre et Validations). Tout geste la ferme et
/// rend ce qu'il demande ; commenter et joindre une pièce la laissent ouverte.
class ExpenseSheet extends StatefulWidget {
  final Expense expense;
  final ExpenseType? type;
  final ExpenseUsdReader reader;

  /// Lu avant l'ouverture ; `null` : illisible.
  final List<ExpenseMessage>? thread;
  final String? accountId;
  final Future<ExpenseCommentResult> Function(String body)? onComment;

  /// Pose une décision, fiche ouverte : `true` ⇒ tampon, puis fermeture.
  /// `null` : la fiche se ferme et rend le geste.
  final Future<bool> Function(ExpenseGesture gesture, String note)? onDecide;

  /// Le motif du refus est ouvert dès l'arrivée (« Refuser » d'une ligne).
  final bool startRefusing;

  /// Supprimer, dupliquer, modifier : seulement là où un formulaire existe.
  final bool allowShortcuts;
  final ExpenseDeclarationSupport? declaration;
  final ExpenseSheetSupport support;

  /// La série de cette dépense, et le droit de l'arrêter d'ici.
  final ExpenseRecurrenceSeries? series;
  final bool canStopSeries;

  const ExpenseSheet({
    super.key,
    required this.expense,
    required this.type,
    required this.reader,
    required this.thread,
    required this.support,
    this.accountId,
    this.onComment,
    this.onDecide,
    this.startRefusing = false,
    this.allowShortcuts = true,
    this.declaration,
    this.series,
    this.canStopSeries = false,
  });

  static Future<ExpenseDetailOutcome?> show(
    BuildContext context,
    ExpenseSheet sheet,
  ) => showEteeloAdaptiveDialog<ExpenseDetailOutcome>(
    context: context,
    builder: (_) => sheet,
  );

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  late List<ExpenseMessage>? _thread = widget.thread;
  ExpenseVoucherLoad _voucher = const ExpenseVoucherLoading();
  bool _voucherBroken = false;

  /// Un bon en PDF compte comme vu une fois ouvert.
  bool _pdfRead = false;

  /// Prudent tant que la règle n'a pas répondu : « Annuler » caché.
  bool? _cancelAllowed;

  /// Le motif en cours : refuser ou signaler.
  late ExpenseGesture? _asking = widget.startRefusing
      ? ExpenseGesture.refuse
      : null;
  final GlobalKey _reasonKey = GlobalKey();
  bool _busy = false;
  ExpenseGesture? _stamped;

  Expense get _expense => widget.expense;

  @override
  void initState() {
    super.initState();
    if (_expense.isDeclaration && widget.declaration != null) {
      _loadVoucher();
      _resolveCancel();
    }
  }

  Future<void> _loadVoucher() async {
    setState(() => _voucher = const ExpenseVoucherLoading());
    final result = await widget.declaration!.loadVoucher(_expense);
    if (!mounted) return;
    setState(
      () => _voucher = result.fold(
        ExpenseVoucherFailed.new,
        ExpenseVoucherLoaded.new,
      ),
    );
  }

  Future<void> _resolveCancel() async {
    final allowed = await widget.declaration!.canCancel(_expense);
    if (mounted) setState(() => _cancelAllowed = allowed);
  }

  /// « Viser » attend que la photo se soit montrée : on ne vise pas un bon
  /// qu'on n'a pas vu.
  bool get _voucherSeen => switch (_voucher) {
    ExpenseVoucherLoaded(:final image?) =>
      image.isPdf ? _pdfRead : !_voucherBroken,
    _ => false,
  };

  void _onVoucherBroken() {
    if (_voucherBroken) return;
    // Signalé pendant la construction de l'image : on attend la fin du cadre.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _voucherBroken = true);
    });
  }

  Future<void> _readPdf(ExpenseVoucherImage image) async {
    setState(() => _pdfRead = true);
    await showDocumentReader(
      context,
      title: AppLocalizations.of(context)!.expenseVoucherLabel,
      subtitle: _expense.title,
      document: PrintableDocument(
        bytes: image.bytes,
        fileName: '${_expense.id}.pdf',
      ),
    );
  }

  Future<ExpenseCommentResult> _send(String body) async {
    final result = await widget.onComment!(body);
    if (!mounted) return result;
    final thread = result.thread;
    if (thread != null) setState(() => _thread = thread);
    return result;
  }

  /// Déjà refermée par Échap, son tampon finit sans elle : un second `pop`
  /// fermerait la page du dessous.
  void _close([ExpenseDetailOutcome? outcome]) {
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      Navigator.of(context).pop(outcome);
    }
  }

  Future<void> _gesture(ExpenseGesture gesture, {String note = ''}) async {
    final decide = widget.onDecide;
    if (decide == null || !gesture.decides) {
      return _close(ExpenseDetailGesture(gesture, note: note));
    }
    if (_busy) return;
    setState(() => _busy = true);
    final accepted = await decide(gesture, note);
    if (!mounted) return;
    // Pas acceptée : l'écran dit pourquoi, une fois la fiche refermée.
    if (!accepted) return _close();
    setState(() => _stamped = gesture);
  }

  void _ask(ExpenseGesture gesture) {
    setState(() => _asking = gesture);
    // Le cadre s'ouvre sous la frise : on y remonte si la fiche a défilé.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _reasonKey.currentContext;
      if (target != null) Scrollable.ensureVisible(target);
    });
  }

  @override
  Widget build(BuildContext context) => EteeloAdaptiveDialog(
    maxWidth: AppDimensions.depSheetMaxWidth,
    clipBehavior: Clip.antiAlias,
    insetPadding: const EdgeInsets.all(AppSpacing.lg),
    child: ExpenseStampedBody(
      busy: _busy,
      stamp: _stamp(context),
      child: EteeloDialogBody(
        header: ExpenseSheetHeader(
          expense: _expense,
          type: widget.type,
          reader: widget.reader,
          onClose: _close,
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          child: _body(),
        ),
        footer: [
          SizedBox(
            width: double.infinity,
            child: ExpenseDetailActions(
              expense: _expense,
              isStaffAdvance:
                  _expense.staffAdvance != null ||
                  widget.type?.code == ExpenseStaffAdvance.typeCode,
              accountId: widget.accountId,
              onShortcut: (choice) => _close(ExpenseDetailShortcut(choice)),
              onGesture: _gesture,
              onRefuse: () => _ask(ExpenseGesture.refuse),
              onFlag: () => _ask(ExpenseGesture.flag),
              voucherSeen: _voucherSeen,
              cancelAllowed:
                  !_expense.isDeclaration || (_cancelAllowed ?? false),
              canRedeclare: widget.declaration?.canRedeclare ?? false,
              allowShortcuts: widget.allowShortcuts,
              canDecide: widget.support.online,
            ),
          ),
        ],
      ),
    ),
  );

  Widget? _stamp(BuildContext context) {
    final gesture = _stamped;
    if (gesture == null) return null;
    final l10n = AppLocalizations.of(context)!;
    final (label, tone) = switch (gesture) {
      ExpenseGesture.refuse => (l10n.expenseStatusRefused, EtTone.danger),
      ExpenseGesture.flag => (l10n.depStampFlagged, EtTone.danger),
      ExpenseGesture.visa => (l10n.depStampVisaed, EtTone.ok),
      _ => (l10n.expenseStatusApproved, EtTone.ok),
    };
    return EtConfirmOverlay(
      label: label,
      sub: _expense.number,
      tone: tone,
      cross: tone == EtTone.danger,
      onDone: _close,
    );
  }

  Widget _body() {
    final asking = _asking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseSheetChain(expense: _expense),
        if (_expense.isRejected) ...[
          ExpenseDetailRejection(code: _expense.syncErrorCode),
          const SizedBox(height: AppSpacing.md),
        ],
        if (asking != null)
          ExpenseSheetReason(
            key: _reasonKey,
            gesture: asking,
            onCancel: () => setState(() => _asking = null),
            onConfirm: (reason) => _gesture(asking, note: reason),
          )
        else if (!_expense.isDeclaration &&
            (_expense.status == ExpenseStatus.pending ||
                _expense.status == ExpenseStatus.refused))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ExpenseSituationNote(expense: _expense),
          ),
        ExpenseSheetAttachments(expense: _expense, support: widget.support),
        if (_expense.isDeclaration && widget.declaration != null)
          ExpenseSheetCard(
            child: ExpenseVoucherPanel(
              expense: _expense,
              load: _voucher,
              onRetry: _loadVoucher,
              onImageError: _onVoucherBroken,
              onOpenPdf: _readPdf,
              cancelBlocked:
                  _expense.status == ExpenseStatus.paid &&
                  _cancelAllowed == false,
            ),
          ),
        ExpenseSheetDetails(expense: _expense, type: widget.type),
        ExpenseSheetRecurrence(
          expense: _expense,
          series: widget.series,
          onStop: widget.canStopSeries
              ? () => _close(ExpenseDetailStopSeries(widget.series!))
              : null,
        ),
        ExpenseSheetCard(
          child: ExpenseThreadPanel(
            messages: _thread,
            accountId: widget.accountId,
            onSend: widget.onComment == null ? null : _send,
          ),
        ),
      ],
    );
  }
}
