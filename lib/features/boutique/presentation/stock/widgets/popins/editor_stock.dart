import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_stepper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le suivi, les tailles et le seuil d'alerte. Les deux premiers se figent
/// après une première réception ou un comptage.
class EditorStock extends StatelessWidget {
  final ArticleEditorCubit cubit;

  const EditorStock({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = cubit.state;
    final frozen = cubit.request.settingsLocked;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopinCardTitle(
            icon: Icons.layers_outlined,
            label: l10n.boutiqueStockStock,
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            enabled: !frozen,
            child: ExcludeFocus(
              excluding: frozen,
              child: IgnorePointer(
                ignoring: frozen,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ResultsSegmented<bool>(
                      value: s.stockTracked,
                      options: [
                        (true, l10n.boutiqueStockTracked),
                        (false, l10n.boutiqueStockUntracked),
                      ],
                      onChanged: cubit.setTracked,
                    ),
                    if (s.stockTracked)
                      ResultsSegmented<SizeScheme>(
                        value: s.sizeScheme,
                        options: [
                          (SizeScheme.none, l10n.boutiqueStockSizesNone),
                          (SizeScheme.age, l10n.boutiqueStockSizesAge),
                          (SizeScheme.letter, l10n.boutiqueStockSizesLetter),
                        ],
                        onChanged: cubit.setSizeScheme,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (frozen) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: AppDimensions.finFeesMarkerIcon,
                  color: AppColors.textMutedAa,
                ),
                const SizedBox(width: AppSpacing.tight),
                Expanded(
                  child: Text(l10n.boutiqueStockSettingsLocked, style: muted),
                ),
              ],
            ),
          ],
          if (s.stockTracked) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.boutiqueStockThreshold,
                        style: AppTypography.finance.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(l10n.boutiqueStockThresholdHint, style: muted),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                BoutiqueStepper(
                  value: s.alertThreshold,
                  semanticLabel: l10n.boutiqueStockThreshold,
                  onChanged: cubit.setThreshold,
                ),
              ],
            ),
          ],
          if (!cubit.isNew) ...[
            const SizedBox(height: AppSpacing.md),
            // Suivi, tailles et seuil appartiennent au produit, pas à l'année.
            StockNote(
              text: [
                if (s.stockTracked) l10n.boutiqueStockQuantitiesElsewhere,
                l10n.boutiqueStockSettingsShared,
              ].join(' '),
            ),
          ],
        ],
      ),
    );
  }
}
