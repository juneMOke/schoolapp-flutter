import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/documents/domain/printing/ticket_copies.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_option_card.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_controller.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_desk.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les réglages en feuille, sur téléphone.
Future<void> showTicketPreviewOptions(
  BuildContext context,
  TicketPreviewController controller,
) => etShowPopin<void>(
  context,
  (context) => Align(
    alignment: Alignment.bottomCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.sizeOf(context).height * AppDimensions.finReceiptMaxPart,
      ),
      child: Material(
        color: AppColors.surfaceRaised,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: AppRadius.card),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) =>
                  TicketPreviewOptions(controller: controller),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// Format, exemplaires, contenu, et ce que dira le haut du papier.
class TicketPreviewOptions extends StatelessWidget {
  final TicketPreviewController controller;

  const TicketPreviewOptions({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = controller;
    const gap = SizedBox(height: AppSpacing.sm);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.finReceiptHeadH,
        AppSpacing.lg,
        AppDimensions.finReceiptHeadH,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(l10n.finReceiptFormat),
          TicketFormatCard(
            icon: Icons.print_outlined,
            title: l10n.finReceiptTicket,
            hint: l10n.finReceiptTicketHint,
            selected: c.format == TicketPaperFormat.roll,
            onTap: () => c.format = TicketPaperFormat.roll,
          ),
          gap,
          TicketFormatCard(
            icon: Icons.description_outlined,
            title: l10n.finReceiptSheet,
            hint: l10n.finReceiptSheetHint,
            selected: c.format == TicketPaperFormat.sheet,
            onTap: () => c.format = TicketPaperFormat.sheet,
          ),
          const SizedBox(height: AppSpacing.lg),
          _Title(l10n.ticketCopiesLabel),
          _Copies(controller: c),
          if (c.hasBalance || c.hasHistory) ...[
            const SizedBox(height: AppSpacing.lg),
            _Title(l10n.finReceiptContent),
          ],
          if (c.hasBalance)
            TicketSwitchCard(
              title: l10n.finReceiptBalance,
              hint: l10n.finReceiptBalanceHint,
              value: c.balance,
              onChanged: (v) => c.balance = v,
            ),
          if (c.hasBalance && c.hasHistory) gap,
          if (c.hasHistory)
            TicketSwitchCard(
              title: l10n.finReceiptHistory,
              hint: l10n.finReceiptHistoryHint,
              value: c.history,
              onChanged: (v) => c.history = v,
            ),
          if (c.request.model.printMention case final mention?) ...[
            const SizedBox(height: AppSpacing.lg),
            _Note(mention: mention),
          ],
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final String text;

  const _Title(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.tight),
    child: Text(
      text,
      style: AppTypography.labelSmall.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    ),
  );
}

class _Copies extends StatelessWidget {
  final TicketPreviewController controller;

  const _Copies({required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final copies = controller.copies;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.finReceiptBorder),
      ),
      child: Row(
        children: [
          TicketSquareButton(
            icon: Icons.remove_rounded,
            tooltip: l10n.ticketCopiesDecrease,
            onPressed: copies > TicketCopies.min
                ? () => controller.copies = copies - 1
                : null,
          ),
          Text(
            '$copies',
            key: const ValueKey('ticketCopiesValue'),
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.financeInk,
            ),
          ),
          TicketSquareButton(
            icon: Icons.add_rounded,
            tooltip: l10n.ticketCopiesIncrease,
            onPressed: copies < TicketCopies.max
                ? () => controller.copies = copies + 1
                : null,
          ),
          Expanded(
            child: Text(
              copies == 1
                  ? l10n.finReceiptCopiesParent
                  : l10n.finReceiptCopiesSame,
              style: AppTypography.labelSmall.copyWith(
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// « Jamais imprimé : cette impression sera l'**original**… »
class _Note extends StatelessWidget {
  final TicketPrintMention mention;

  const _Note({required this.mention});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final original = mention == TicketPrintMention.original;
    final parts =
        (original ? l10n.finReceiptNoteOriginal : l10n.finReceiptNoteDuplicate)
            .split('**');
    return Container(
      padding: const EdgeInsets.all(AppDimensions.finReceiptGap),
      decoration: BoxDecoration(
        color: original
            ? AppColors.finReceiptNote
            : AppColors.finDashFeePartialFill,
        borderRadius: AppRadius.brMd,
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: AppDimensions.finReceiptButtonIcon,
            color: original
                ? AppColors.finReceiptSwitchOn
                : AppColors.finDashFeePartialInk,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  for (final (i, part) in parts.indexed)
                    TextSpan(
                      text: part,
                      style: i.isOdd
                          ? const TextStyle(fontWeight: FontWeight.w700)
                          : null,
                    ),
                ],
              ),
              style: AppTypography.labelSmall.copyWith(
                fontWeight: FontWeight.w400,
                height: 1.45,
                color: AppColors.financeBodyInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
