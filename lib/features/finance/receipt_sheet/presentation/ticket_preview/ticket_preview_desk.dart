import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_band_painter.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_paper.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_controller.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le papier posé sur le bureau, sous sa barre de zoom. [onOptions] : le
/// bouton qui ouvre les réglages quand ils ne tiennent pas à côté.
class TicketPreviewDesk extends StatelessWidget {
  final TicketPreviewController controller;
  final VoidCallback? onOptions;

  const TicketPreviewDesk({
    super.key,
    required this.controller,
    this.onOptions,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Bar(controller: controller, onOptions: onOptions),
      const Divider(height: 1, color: AppColors.finReceiptBorder),
      Expanded(
        child: CustomPaint(
          painter: const TicketDeskPainter(),
          child: LayoutBuilder(builder: _paper),
        ),
      ),
    ],
  );

  Widget _paper(BuildContext context, BoxConstraints box) {
    final c = controller;
    final sheet = c.format == TicketPaperFormat.sheet;
    const inset = AppDimensions.finReceiptInset;
    // À 100 %, le papier tient toujours dans la largeur.
    final fit = math.min(
      sheet
          ? AppDimensions.finReceiptSheetPaper
          : AppDimensions.finReceiptPaper,
      box.maxWidth - 2 * inset,
    );
    final width = fit * c.zoom / TicketPreviewController.zoomFit;
    return Semantics(
      label: AppLocalizations.of(
        context,
      )!.finReceiptPaperA11y(c.request.model.reference),
      container: true,
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.symmetric(
              horizontal: inset,
              vertical: AppDimensions.finReceiptPreviewTop,
            ),
            child: TicketPaperFrame(
              width: width,
              child: sheet
                  ? TicketSheetPaper(
                      lines: c.lines,
                      logoBand: c.request.logoBand,
                      cutNotice: c.request.cutNotice,
                      width: width,
                    )
                  : TicketPaper(
                      lines: c.lines,
                      logoBand: c.request.logoBand,
                      width: width,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final TicketPreviewController controller;
  final VoidCallback? onOptions;

  const _Bar({required this.controller, this.onOptions});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = controller;
    final label = AppTypography.labelSmall.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.financeBodyInk,
    );
    final zoom = c.zoom;
    final onOptions = this.onOptions;
    return ColoredBox(
      color: AppColors.finReceiptBar,
      child: Padding(
        padding: const EdgeInsets.only(left: AppDimensions.finReceiptGap),
        child: Row(
          children: [
            Expanded(
              child: onOptions == null
                  ? Text(
                      c.format == TicketPaperFormat.sheet
                          ? l10n.finReceiptSheet
                          : l10n.finReceiptTicket,
                      style: label,
                    )
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: onOptions,
                        icon: const Icon(
                          Icons.tune_rounded,
                          size: AppDimensions.finReceiptButtonIcon,
                        ),
                        label: Text(l10n.finReceiptOptions),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            0,
                            AppDimensions.minTouchTarget,
                          ),
                          visualDensity: VisualDensity.standard,
                          textStyle: label,
                        ),
                      ),
                    ),
            ),
            TicketSquareButton(
              icon: Icons.remove_rounded,
              tooltip: l10n.finReceiptZoomOut,
              onPressed: zoom > TicketPreviewController.zoomMin
                  ? () => c.zoom = zoom - TicketPreviewController.zoomStep
                  : null,
            ),
            Text(
              l10n.finReceiptZoomValue(zoom),
              style: label.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.financeInk,
              ),
            ),
            TicketSquareButton(
              icon: Icons.add_rounded,
              tooltip: l10n.finReceiptZoomIn,
              onPressed: zoom < TicketPreviewController.zoomMax
                  ? () => c.zoom = zoom + TicketPreviewController.zoomStep
                  : null,
            ),
            TextButton(
              onPressed: zoom == TicketPreviewController.zoomFit
                  ? null
                  : () => c.zoom = TicketPreviewController.zoomFit,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.financeInk,
                minimumSize: const Size(0, AppDimensions.finReceiptZoomButton),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                visualDensity: VisualDensity.standard,
                tapTargetSize: MaterialTapTargetSize.padded,
                textStyle: label,
                side: const BorderSide(color: AppColors.finReceiptBorder),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.brSm,
                ),
              ),
              child: Text(l10n.finReceiptZoomFit),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

/// Un petit bouton carré (− / +) : 27 dp à l'œil, 48 dp sous le doigt.
class TicketSquareButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const TicketSquareButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, size: AppDimensions.finReceiptButtonIcon),
    style: IconButton.styleFrom(
      foregroundColor: AppColors.financeInk,
      backgroundColor: AppColors.surfaceRaised,
      padding: EdgeInsets.zero,
      minimumSize: const Size.square(AppDimensions.finReceiptZoomButton),
      fixedSize: const Size.square(AppDimensions.finReceiptZoomButton),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.padded,
      side: const BorderSide(color: AppColors.finReceiptBorder),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
    ),
  );
}
