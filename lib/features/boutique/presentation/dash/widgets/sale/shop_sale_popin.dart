import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_sale_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_bits.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_body.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_foot.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/states/shop_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la fiche a changé, pour la liste derrière elle.
typedef ShopSaleOutcome = ({bool touched, bool cancelled});

/// La fiche d'une vente (D9) : remettre un article, réimprimer, et pour la
/// Direction annuler le jour même (R11, R12).
class ShopSalePopin extends StatefulWidget {
  final bool canDeliver;
  final bool canCancel;
  final Future<void> Function(BuildContext context) onTicket;
  final Future<void> Function(BuildContext context, ShopSaleSheet sheet)
  onReceipt;

  const ShopSalePopin({
    super.key,
    required this.canDeliver,
    required this.canCancel,
    required this.onTicket,
    required this.onReceipt,
  });

  @override
  State<ShopSalePopin> createState() => _ShopSalePopinState();
}

class _ShopSalePopinState extends State<ShopSalePopin> {
  final _note = TextEditingController();
  bool _cancelOpen = false;
  SaleCancelReason? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _confirmed(ShopSaleDone done) {
    if (!mounted) return;
    if (done == ShopSaleDone.cancelled) {
      Navigator.of(
        context,
      ).pop<ShopSaleOutcome>((touched: true, cancelled: true));
      return;
    }
    context.read<ShopSaleCubit>().closeDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ShopSaleCubit, ShopSaleState>(
      builder: (context, state) {
        final sheet = state.sheet;
        return PopScope<ShopSaleOutcome>(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            // ×, Échap et l'appui dehors disent aussi ce qui a changé.
            if (popped || state.busy) return;
            Navigator.of(
              context,
            ).pop<ShopSaleOutcome>((touched: state.touched, cancelled: false));
          },
          child: KubaPopin(
            overtitle: l10n.shopSaleOvertitle,
            title: sheet == null
                ? l10n.shopDashJournal
                : sheet.receiptNumber == null
                ? l10n.shopSaleTitlePending
                : l10n.shopSaleTitle(sheet.receiptNumber!),
            width: AppDimensions.shopSalePopin,
            locked: state.busy,
            head: sheet == null ? const [] : [_when(l10n, sheet)],
            headFoot: sheet == null ? null : _amount(l10n, sheet),
            overlay: _overlay(l10n, state),
            body: sheet == null
                ? state.failure == null
                      ? EteeloListSkeleton(
                          rowCount: 3,
                          semanticsLabel: l10n.shopJournalLoading,
                        )
                      : ShopResultsErrorState(
                          failure: state.failure!,
                          onRetry: context.read<ShopSaleCubit>().load,
                        )
                : ShopSaleBody(
                    state: state,
                    sheet: sheet,
                    canDeliver: widget.canDeliver,
                    canCancel: widget.canCancel,
                    cancelOpen: _cancelOpen,
                    reason: _reason,
                    note: _note,
                    onReason: (r) => setState(() => _reason = r),
                    onDeliver: context.read<ShopSaleCubit>().deliver,
                  ),
            foot: sheet == null ? null : _foot(sheet, state),
          ),
        );
      },
    );
  }

  Widget _foot(ShopSaleSheet sheet, ShopSaleState state) => ShopSaleFoot(
    sheet: sheet,
    canCancel: widget.canCancel && sheet.cancellable && !sheet.fromDevice,
    cancelOpen: _cancelOpen,
    cancelling: state.cancelling,
    onTicket: widget.onTicket,
    onReceipt: widget.onReceipt,
    onCancelOpen: (open) => setState(() {
      _cancelOpen = open;
      if (!open) _reason = null;
    }),
    onConfirm: _reason == null
        ? null
        : () => context.read<ShopSaleCubit>().cancel(_reason!, _note.text),
  );

  Widget? _overlay(AppLocalizations l10n, ShopSaleState state) =>
      switch (state.done) {
        null => null,
        ShopSaleDone.delivered => EtConfirmOverlay(
          label: l10n.shopSaleDeliverDone,
          sub: l10n.shopSaleDeliverDoneSub(state.deliveredLabel ?? ''),
          onDone: () => _confirmed(ShopSaleDone.delivered),
        ),
        ShopSaleDone.cancelled => EtConfirmOverlay(
          label: l10n.shopSaleCancelDone,
          tone: EtTone.danger,
          cross: true,
          onDone: () => _confirmed(ShopSaleDone.cancelled),
        ),
      };

  static final _muted = AppTypography.bodySmall.copyWith(
    color: AppColors.kubaBannerOnMuted,
  );

  Widget _when(AppLocalizations l10n, ShopSaleSheet sheet) => Text(
    [
      l10n.shopSaleAt(
        DashLabels.weekdayLong(sheet.soldAt, l10n),
        DashLabels.time(sheet.soldAt),
      ),
      ?sheet.cashierName,
    ].join(' · '),
    style: _muted,
  );

  Widget _amount(AppLocalizations l10n, ShopSaleSheet sheet) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: AppSpacing.md,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.shopSaleCollected, style: _muted),
            Text(
              ShopDashLabels.collected(sheet.collected),
              style: AppTypography.headlineMedium.copyWith(
                color: AppColors.kubaBannerOn,
                fontWeight: FontWeight.w700,
                decoration: sheet.isCancelled
                    ? TextDecoration.lineThrough
                    : null,
                decorationColor: AppColors.kubaBannerOn,
              ),
            ),
          ],
        ),
      ),
      ShopStatusPill(status: sheet.status, remaining: sheet.remaining),
    ],
  );
}
