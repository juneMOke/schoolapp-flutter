import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/gesture_article_select.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/inventory_counts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/inventory_reason.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Inventaire » (R6, M7) : compté face au théorique. Un article jamais
/// compté bascule en stock de départ, sans théorique ni motif, réservé à la
/// Direction. Rend l'article et s'il y avait un écart, ou `null`.
class InventoryPopin extends StatelessWidget {
  final bool online;

  const InventoryPopin({super.key, required this.online});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<StockGestureCubit, StockGestureState>(
      builder: (context, s) {
        final cubit = context.read<StockGestureCubit>();
        final article = s.article;
        final opening = s.kind == StockGestureKind.opening;
        final gap = cubit.hasGap;
        final locked = s.status != StockGestureStatus.editing;
        return KubaPopin(
          overtitle: l10n.boutiqueStockPopinOvertitle,
          title: opening
              ? l10n.boutiqueStockOpeningTitle
              : l10n.boutiqueStockActionInventory,
          head: [
            PopinIntro(
              opening
                  ? l10n.boutiqueStockOpeningIntro
                  : l10n.boutiqueStockInventoryIntro,
            ),
          ],
          width: AppDimensions.boutiqueStockGesturePopin,
          locked: locked,
          unsaved: cubit.unsaved,
          onSubmit: cubit.canSave ? cubit.save : null,
          overlay: s.status != StockGestureStatus.saved
              ? null
              : EtConfirmOverlay(
                  tone: gap ? EtTone.warn : EtTone.ok,
                  label: opening
                      ? l10n.boutiqueStockOpeningDone
                      : gap
                      ? l10n.boutiqueStockInventoryGap
                      : l10n.boutiqueStockInventoryOk,
                  sub: online ? article?.label : l10n.boutiqueStockQueuedSub,
                  onDone: () => Navigator.of(
                    context,
                  ).pop(article == null ? null : (article.id, gap)),
                ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              GestureArticleSelect(
                cubit: cubit,
                label: l10n.boutiqueStockCountedArticle,
                enabled: !locked,
              ),
              if (article != null)
                if (opening && !cubit.request.canAdjust)
                  StockNote(
                    icon: Icons.lock_outline_rounded,
                    text: l10n.boutiqueStockOpeningDirection,
                  )
                else
                  PopinDrop(
                    key: ValueKey(article.id),
                    child: InventoryCounts(cubit: cubit, article: article),
                  ),
              if (gap)
                PopinDrop(
                  child: cubit.needsDirection
                      ? StockNote.tone(
                          EtTone.warn,
                          icon: Icons.lock_outline_rounded,
                          text: l10n.boutiqueStockGapDirection,
                        )
                      : InventoryReason(
                          selected: s.reason,
                          onSelected: locked ? null : cubit.setReason,
                        ),
                ),
              if (s.failure case final f?) PopinFailure(f),
            ],
          ),
          actions: [
            KubaButton(
              label: l10n.boutiqueStockCancel,
              tone: KubaButtonTone.outline,
              onPressed: locked ? null : () => Navigator.of(context).maybePop(),
            ),
            KubaButton(
              label: l10n.boutiqueStockInventorySave,
              icon: Icons.check_rounded,
              tone: KubaButtonTone.secondary,
              busy: s.status == StockGestureStatus.saving,
              onPressed: cubit.canSave ? cubit.save : null,
            ),
          ],
        );
      },
    );
  }
}
