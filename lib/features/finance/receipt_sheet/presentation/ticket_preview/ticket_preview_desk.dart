import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_bar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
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
      ReaderBar(
        lead: _lead(context),
        zoom: controller.zoom,
        onZoom: (v) => controller.zoom = v,
      ),
      const Divider(height: 1, color: AppColors.finReceiptBorder),
      Expanded(
        child: CustomPaint(
          painter: const ReaderDeskPainter(),
          child: LayoutBuilder(builder: _paper),
        ),
      ),
    ],
  );

  Widget _lead(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onOptions = this.onOptions;
    if (onOptions == null) {
      return Text(
        controller.format == TicketPaperFormat.sheet
            ? l10n.finReceiptSheet
            : l10n.finReceiptTicket,
        style: ReaderBar.label,
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onOptions,
        icon: const Icon(
          Icons.tune_rounded,
          size: AppDimensions.finReceiptButtonIcon,
        ),
        label: Text(l10n.finReceiptOptions),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
          visualDensity: VisualDensity.standard,
          textStyle: ReaderBar.label,
        ),
      ),
    );
  }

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
    final width = fit * c.zoom / ReaderZoom.fit;
    return Semantics(
      label: AppLocalizations.of(
        context,
      )!.finReceiptPaperA11y(c.request.reference),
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
