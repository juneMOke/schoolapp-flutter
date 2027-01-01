import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_sheet_support.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_files.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_image.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_slip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le papier d'une dépense : son bon de sortie et ses pièces facultatives.
/// Tient ce qui se charge ; la fiche n'a pas à le savoir.
class ExpenseSheetAttachments extends StatefulWidget {
  final Expense expense;
  final ExpenseSheetSupport support;

  const ExpenseSheetAttachments({
    super.key,
    required this.expense,
    required this.support,
  });

  @override
  State<ExpenseSheetAttachments> createState() =>
      _ExpenseSheetAttachmentsState();
}

class _ExpenseSheetAttachmentsState extends State<ExpenseSheetAttachments> {
  late List<ExpenseAttachment> _files = widget.expense.attachments;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final files = await widget.support.attachments(widget.expense);
    if (mounted) setState(() => _files = files);
  }

  Future<void> _print() async {
    final slip = widget.support.slip;
    if (slip == null || _busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final result = await slip(widget.expense);
    if (!mounted) return;
    setState(() => _busy = false);
    await result.fold(
      (_) async => AppSnackBar.showError(context, l10n.depSheetSlipFailed),
      (document) => showDocumentReader(
        context,
        title: l10n.depSheetSlipTitle,
        subtitle: widget.expense.slipNumber,
        document: document,
      ),
    );
  }

  Future<void> _open(ExpenseAttachment attachment) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final result = await widget.support.openAttachment(
      widget.expense,
      attachment,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    final file = result.fold((_) => null, (value) => value);
    if (file == null) {
      AppSnackBar.showError(context, l10n.depSheetFileFailed);
      return;
    }
    final title = attachment.kind == ExpenseAttachmentKind.invoice
        ? l10n.depSheetFileInvoice
        : l10n.depSheetFileSupporting;
    if (file.isPdf) {
      await showDocumentReader(
        context,
        title: title,
        subtitle: widget.expense.title,
        document: PrintableDocument(
          bytes: file.bytes,
          fileName: '${attachment.id}.pdf',
        ),
      );
      return;
    }
    await ExpenseSheetImage.show(
      context,
      eyebrow: widget.expense.title,
      title: title,
      bytes: file.bytes,
    );
  }

  Future<void> _attach(ExpenseAttachmentKind kind) async {
    if (await widget.support.attach!(context, widget.expense, kind)) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExpenseSheetSlip(
        expense: widget.expense,
        printing: _busy,
        onPrint: widget.support.slip == null ? null : _print,
      ),
      ExpenseSheetFiles(
        expense: widget.expense,
        attachments: _files,
        onOpen: _open,
        onAttach: widget.support.attach == null ? null : _attach,
      ),
    ],
  );
}
