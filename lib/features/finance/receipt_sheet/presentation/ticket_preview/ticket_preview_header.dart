import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_header.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Reçu de paiement ✓ Original » ou « Ticket d'annulation × Annulé », puis
/// le numéro et l'élève.
class TicketPreviewHeader extends StatelessWidget {
  final TicketPreviewRequest request;
  final VoidCallback onClose;

  const TicketPreviewHeader({
    super.key,
    required this.request,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ReaderHeader(
      title: switch (request) {
        PaymentTicketPreview() => l10n.finReceiptPreviewTitle,
        CancellationTicketPreview() => l10n.finReceiptCancelledPreviewTitle,
      },
      subtitle: l10n.finReceiptNumberOf(request.reference, request.studentName),
      badge: _badge(l10n),
      onClose: onClose,
    );
  }

  /// Le premier papier (vert), un nouveau tirage (ocre), une annulation
  /// (rouge).
  Widget? _badge(AppLocalizations l10n) => request is CancellationTicketPreview
      ? ReaderBadge(
          label: l10n.finDashCancelledTag,
          icon: Icons.cancel_outlined,
          ink: AppColors.finDashCancel,
          fill: AppColors.finReceiptErrorWash,
        )
      : switch (request.mention) {
          TicketPrintMention.original => ReaderBadge(
            label: l10n.finReceiptOriginal,
            icon: Icons.check_circle_outline_rounded,
            ink: AppColors.finReceiptSwitchOn,
            fill: AppColors.finReceiptOriginalFill,
          ),
          TicketPrintMention.duplicate => ReaderBadge(
            label: l10n.finReceiptDuplicate,
            icon: Icons.copy_rounded,
            ink: AppColors.finDashFeePartialInk,
            fill: AppColors.finDashFeePartialFill,
          ),
          null => null,
        };
}
