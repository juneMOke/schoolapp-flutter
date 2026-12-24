import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/gesture_article_select.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/reception_quantities.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/reception_supplier.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Réception de stock » (R5, M6). Rend l'article reçu, ou `null`.
class ReceptionPopin extends StatelessWidget {
  /// Hors ligne, la confirmation dit que la réception partira plus tard.
  final bool online;

  const ReceptionPopin({super.key, required this.online});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<StockGestureCubit, StockGestureState>(
      builder: (context, s) {
        final cubit = context.read<StockGestureCubit>();
        final article = s.article;
        final locked = s.status != StockGestureStatus.editing;
        return KubaPopin(
          overtitle: l10n.boutiqueStockPopinOvertitle,
          title: l10n.boutiqueStockActionReception,
          head: [PopinIntro(l10n.boutiqueStockReceptionIntro)],
          width: AppDimensions.boutiqueStockGesturePopin,
          locked: locked,
          unsaved: cubit.unsaved,
          onSubmit: cubit.canSave ? cubit.save : null,
          overlay: s.status != StockGestureStatus.saved
              ? null
              : EtConfirmOverlay(
                  label: l10n.boutiqueStockReceptionDone,
                  sub: online
                      ? '${article?.label ?? ''} · +${s.units}'
                      : l10n.boutiqueStockQueuedSub,
                  onDone: () => Navigator.of(context).pop(article?.id),
                ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              GestureArticleSelect(
                cubit: cubit,
                label: l10n.boutiqueStockColArticle,
                enabled: !locked,
              ),
              if (article != null)
                PopinDrop(
                  key: ValueKey(article.id),
                  child: ReceptionQuantities(cubit: cubit, article: article),
                ),
              ReceptionSupplier(cubit: cubit),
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
              label: s.units > 0
                  ? l10n.boutiqueStockReceptionSave(s.units)
                  : l10n.boutiqueStockReceptionSaveEmpty,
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
