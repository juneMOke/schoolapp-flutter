import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document_type.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/cancellation_ticket_print_flow.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/editique_document_dialog.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_receipt_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_status_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_ticket_print_row.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/show_ticket_preview.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Jamais imprimé depuis cette tablette. » / dernière impression (R12).
class ReceiptPrintStatus extends StatelessWidget {
  const ReceiptPrintStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final at = context.watch<TicketPrintStatusCubit>().state.printedAt;
    return ReceiptSheetCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.finReceiptInset,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.print_outlined,
            size: AppDimensions.finReceiptIcon,
            color: AppColors.finReceiptIcon,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              at == null
                  ? l10n.facturationPaymentTicketNotPrinted
                  : l10n.facturationPaymentTicketPrintedAt(
                      formatLocalDateTime(at),
                    ),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.financeBodyInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Le pied de la fiche : « Reçu A4 » et « Imprimer le ticket » — ou
/// « Ticket (annulé) » une fois le versement annulé. Les flux d'impression
/// sont ceux de la v1 (ticket provisoire, ticket d'annulation, éditique).
class ReceiptSheetFooter extends StatefulWidget {
  final ReceiptSheetModel model;

  const ReceiptSheetFooter({super.key, required this.model});

  @override
  State<ReceiptSheetFooter> createState() => _ReceiptSheetFooterState();
}

class _ReceiptSheetFooterState extends State<ReceiptSheetFooter>
    with TicketPrintGesture {
  Future<void> _printCancellation() async {
    if (printing) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => printing = true);
    try {
      await printCancellationTicket(
        context,
        paymentId: widget.model.paymentId,
        messenger: messenger,
        openPreview: showTicketPreview,
      );
    } finally {
      if (mounted) setState(() => printing = false);
    }
  }

  /// Le reçu A4 : la pièce déjà émise se restitue ; sinon, avec le droit
  /// d'émettre, elle s'émet (règle v1 `facturationReceiptGesture`).
  VoidCallback? _a4(PaymentReceiptState receipt, AppLocalizations l10n) {
    final m = widget.model;
    final documentId = receipt.cached?.documentId ?? receipt.documentId;
    if (documentId != null && documentId.trim().isNotEmpty) {
      return () => showEditiqueRestitutionDialog(
        context,
        type: EditiqueDocumentType.paymentReceipt,
        title: l10n.editiqueViewerReceiptTitle,
        documentId: documentId,
        documentNumber: receipt.cached?.documentNumber ?? m.receiptNumber,
        reader: true,
      );
    }
    final canEmit = PermissionGate.allows(context, const [Perm.editiqueWrite]);
    if (!canEmit || m.isCancelled || (receipt.cached?.isCancelled ?? false)) {
      return null;
    }
    return () => showEditiquePaymentReceiptDialog(
      context,
      paymentId: m.paymentId,
      studentId: m.studentId,
      academicYearId: m.academicYearId,
      reader: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final receipt = context.watch<PaymentReceiptCubit>().state;
    final canPrint = PermissionGate.allowsAccess(context, kTicketPrintAccess);
    final cancelled = widget.model.isCancelled || receipt.paymentCancelled;
    final VoidCallback? ticket = !canPrint || printing
        ? null
        : cancelled
        ? _printCancellation
        : (receipt.cached?.isCancelled ?? false)
        ? null
        : () => printTicket(
            widget.model.paymentId,
            openPreview: showTicketPreview,
          );
    return Padding(
      // 11 dp à l'œil : les boutons portent déjà 4 dp de zone tactile.
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.finReceiptInset,
        vertical: AppSpacing.tight + 1,
      ),
      child: Row(
        children: [
          Expanded(
            child: ReaderButton(
              label: l10n.finDashPrintA4,
              icon: Icons.description_outlined,
              onPressed: _a4(receipt, l10n),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ReaderButton(
              label: cancelled
                  ? l10n.finDashTicketCancelled
                  : l10n.finDashPrintTicket,
              icon: Icons.print_outlined,
              tone: ReaderButtonTone.primary,
              onPressed: ticket,
            ),
          ),
        ],
      ),
    );
  }
}
