import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';
import 'package:school_app_flutter/features/boutique/presentation/bloc/sale_receipt_watch_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_panel.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_paper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Comment la caissière quitte « Vente encaissée ».
enum PosDoneExit { newSale, journal }

/// « Vente encaissée » : la confirmation tenue, puis le ticket (R12). Le
/// numéro arrive avec la synchronisation : l'impression l'attend.
class PosDonePopin extends StatefulWidget {
  final PosDone done;

  /// Les lignes du ticket, numérotées ou en attente ; `null` : illisible.
  final Future<List<TicketLine>?> Function(RecordedSale sale) ticketOf;
  final Future<void> Function(BuildContext context, RecordedSale sale) onPrint;

  const PosDonePopin({
    super.key,
    required this.done,
    required this.ticketOf,
    required this.onPrint,
  });

  @override
  State<PosDonePopin> createState() => _PosDonePopinState();
}

class _PosDonePopinState extends State<PosDonePopin> {
  late RecordedSale _sale = widget.done.sale;
  late Future<List<TicketLine>?> _ticket = widget.ticketOf(_sale);
  bool _confirming = true;
  bool _printing = false;

  void _refresh(RecordedSale sale) => setState(() {
    _sale = sale;
    _ticket = widget.ticketOf(sale);
  });

  Future<void> _print() async {
    if (_printing) return;
    setState(() => _printing = true);
    try {
      await widget.onPrint(context, _sale);
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  void _leave(PosDoneExit exit) => Navigator.of(context).pop(exit);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final number = _sale.sale.receiptNumber?.trim() ?? '';
    return BlocListener<SaleReceiptWatchCubit, SaleReceiptWatchState>(
      listenWhen: (p, c) => p.receiptNumber != c.receiptNumber,
      listener: (_, state) {
        if (state.sale case final sale?) _refresh(sale);
      },
      child: KubaPopin(
        overtitle: l10n.boutiquePosTitle,
        title: l10n.boutiquePosDone,
        width: AppDimensions.boutiquePosAddWidth,
        head: _head(l10n, number),
        overlay: _confirming
            ? EtConfirmOverlay(
                label: l10n.boutiquePosDone,
                sub: MoneyFormat.compact(widget.done.paid),
                onDone: () {
                  if (mounted) setState(() => _confirming = false);
                },
              )
            : null,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.done.laterCount > 0) ...[
              PosLaterNotice(
                strong: l10n.boutiquePosLater(widget.done.laterCount),
                text: l10n.boutiquePosDoneLater,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Center(child: _paper(l10n)),
          ],
        ),
        foot: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            KubaButton(
              icon: Icons.format_list_bulleted,
              label: l10n.boutiquePosJournal,
              tone: KubaButtonTone.outline,
              onPressed: () => _leave(PosDoneExit.journal),
            ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                KubaButton(
                  icon: Icons.print_outlined,
                  label: l10n.boutiquePosPrint,
                  tone: KubaButtonTone.outline,
                  busy: _printing,
                  onPressed: number.isEmpty ? null : _print,
                ),
                KubaButton(
                  icon: Icons.add,
                  label: l10n.boutiquePosNewSale,
                  tone: KubaButtonTone.secondary,
                  onPressed: () => _leave(PosDoneExit.newSale),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _head(AppLocalizations l10n, String number) {
    final done = widget.done;
    final soldAt = SchoolTime.wallClock(
      DateTime.tryParse(_sale.sale.soldAt) ?? DateTime.now(),
    );
    return [
      Text(
        number.isEmpty
            ? l10n.boutiquePosDonePending(soldAt, soldAt)
            : l10n.boutiquePosDoneReceipt(soldAt, number, soldAt),
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.kubaBannerOnMuted,
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text.rich(
        TextSpan(
          text: MoneyFormat.compact(done.paid),
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.kubaBannerOn,
            fontWeight: FontWeight.w700,
          ),
          children: [
            TextSpan(
              text: done.changeCents > 0
                  ? '  ${l10n.boutiquePosDoneChange(PosText.money(done.changeCents, done.paid.currency))}'
                  : '  ${l10n.boutiquePosDoneCash}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _paper(AppLocalizations l10n) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth < AppDimensions.boutiquePosTicketWidth
          ? box.maxWidth
          : AppDimensions.boutiquePosTicketWidth;
      return FutureBuilder<List<TicketLine>?>(
        future: _ticket,
        builder: (context, read) {
          final lines = read.data;
          if (lines != null) {
            return TicketPaperFrame(
              width: width,
              child: TicketPaper(lines: lines, logoBand: null, width: width),
            );
          }
          return read.connectionState == ConnectionState.done
              ? Text(l10n.boutiqueReceiptPrintFailed)
              : EteeloSkeletonBox(width: width, height: width);
        },
      );
    },
  );
}
