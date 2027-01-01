import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_money_format.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Vérifier les nouveaux prix » : ancien → nouveau, puis tout part ensemble.
/// Rend `true` une fois les prix enregistrés.
class PriceReviewPopin extends StatefulWidget {
  final StockShelf shelf;
  final Map<String, String> levelNames;
  final String academicYearId;

  const PriceReviewPopin({
    super.key,
    required this.shelf,
    required this.levelNames,
    required this.academicYearId,
  });

  @override
  State<PriceReviewPopin> createState() => _PriceReviewPopinState();
}

class _PriceReviewPopinState extends State<PriceReviewPopin> {
  bool _saved = false;

  Future<void> _save(PriceGridCubit cubit) async {
    final saved = await cubit.save(widget.academicYearId);
    if (mounted && saved) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<PriceGridCubit, PriceGridState>(
      builder: (context, grid) {
        final cubit = context.read<PriceGridCubit>();
        final changes = grid.changes;
        final locked = grid.saving || _saved;
        final failure = grid.failure;
        return KubaPopin(
          overtitle: l10n.boutiqueStockTabPrices,
          title: l10n.boutiqueStockReviewTitle,
          head: [PopinIntro(l10n.boutiqueStockReviewIntro)],
          width: AppDimensions.boutiqueStockGesturePopin,
          locked: locked,
          onSubmit: changes.isEmpty ? null : () => _save(cubit),
          overlay: !_saved
              ? null
              : EtConfirmOverlay(
                  label: l10n.boutiqueStockPricesSaved(changes.length),
                  onDone: () => Navigator.of(context).pop(true),
                ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (failure is PricesChangedFailure)
                Semantics(
                  liveRegion: true,
                  child: StockNote.tone(
                    EtTone.warn,
                    text: l10n.boutiqueStockReviewStale,
                  ),
                )
              else if (failure != null)
                PopinFailure(failure),
              KubaPopinCard(
                child: changes.isEmpty
                    ? Text(l10n.boutiqueStockChanges(0))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, change) in changes.indexed) ...[
                            if (i > 0)
                              const Divider(
                                height: AppSpacing.lg,
                                color: AppColors.finBillLine,
                              ),
                            _line(l10n, change),
                          ],
                        ],
                      ),
              ),
            ],
          ),
          actions: [
            KubaButton(
              label: l10n.boutiqueStockBack,
              tone: KubaButtonTone.outline,
              onPressed: locked ? null : () => Navigator.of(context).pop(),
            ),
            KubaButton(
              label: l10n.boutiqueStockSavePrices(changes.length),
              icon: Icons.check_rounded,
              tone: KubaButtonTone.secondary,
              busy: grid.saving,
              onPressed: changes.isEmpty || _saved ? null : () => _save(cubit),
            ),
          ],
        );
      },
    );
  }

  Widget _line(AppLocalizations l10n, PriceChange change) {
    final (articleId, levelId) = change.cell;
    final article = widget.shelf.find(articleId);
    final currency = article?.currency ?? '';
    final old = change.expectedInCents;
    final style = AppTypography.finance.copyWith(color: AppColors.financeInk);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                article?.label ?? '',
                style: style.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                levelId == null
                    ? l10n.boutiqueStockReviewAll
                    : widget.levelNames[levelId] ?? '',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          old == null ? '—' : BoutiqueMoneyFormat.compact(old, currency),
          style: style.copyWith(
            color: AppColors.textMutedAa,
            decoration: old == null ? null : TextDecoration.lineThrough,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: AppDimensions.finFeesMarkerArrow,
            color: AppColors.textMutedAa,
          ),
        ),
        Text(
          BoutiqueMoneyFormat.compact(change.priceInCents, currency),
          style: style.copyWith(
            color: AppColors.gestureOk,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
