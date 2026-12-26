import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_movements_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/movements/movement_line.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/states/boutique_stock_results_error_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Mouvements (R11) : par jour de l'école, les plus récents d'abord.
/// Lu au serveur ; hors ligne, il le dit.
class MovementsView extends StatelessWidget {
  final StockMovementsState state;
  final StockMovementsCubit cubit;
  final Map<String, String> levelNames;
  final String Function(String articleId) currencyOf;
  final VoidCallback onReconnect;

  const MovementsView({
    super.key,
    required this.state,
    required this.cubit,
    required this.levelNames,
    required this.currencyOf,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = state;
    if (s.items.isEmpty) {
      if (s.failure != null) {
        return BoutiqueStockResultsErrorState(
          failure: s.failure,
          onRetry: cubit.refresh,
          onReconnect: onReconnect,
        );
      }
      if (s.total == null) {
        return EteeloListSkeleton(semanticsLabel: l10n.boutiqueStockLoading);
      }
      return EteeloEmptyResult(
        label: l10n.boutiqueStockMovementsEmptyTitle,
        description: l10n.boutiqueStockMovementsEmptyMessage,
        medallionIcon: Icons.history_rounded,
        fullWidthCard: true,
      );
    }
    return ResultsPanel(
      icon: Icons.history_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.boutiqueStockMovementsTitle,
      subtitle: l10n.boutiqueStockMovementsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._days(context, l10n),
          if (s.failure case final f?) ...[
            const SizedBox(height: AppSpacing.sm),
            StockNote.tone(
              EtTone.danger,
              text: BoutiqueStockText.readFailure(f, l10n),
            ),
          ],
          if (s.hasMore) ...[
            const SizedBox(height: AppSpacing.md),
            Center(
              child: EteeloButton.outline(
                label: l10n.boutiqueStockMovementsMore,
                icon: Icons.expand_more_rounded,
                fullWidth: false,
                isLoading: s.loadingMore,
                onPressed: s.loadingMore ? null : cubit.more,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _days(BuildContext context, AppLocalizations l10n) {
    final days = <DateTime, List<StockMovement>>{};
    for (final m in state.items) {
      (days[SchoolTime.today(m.occurredAt)] ??= []).add(m);
    }
    var rank = 0;
    return [
      for (final MapEntry(key: day, value: moves) in days.entries) ...[
        _dayHead(l10n, day, moves.length),
        for (final (i, m) in moves.indexed)
          EtRiseIn(
            key: ValueKey(m.id),
            delay: etCascadeDelay(rank++),
            child: MovementLine(
              movement: m,
              currency: currencyOf(m.articleId),
              levelNames: levelNames,
              first: i == 0,
              last: i == moves.length - 1,
            ),
          ),
      ],
    ];
  }

  /// La part de la ligne que la date peut prendre avant de passer à la ligne.
  static const _dayShare = 0.6;
  static const _countShare = 0.3;

  Widget _dayHead(AppLocalizations l10n, DateTime day, int count) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth * _dayShare),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: const BoxDecoration(
                color: AppColors.terreCuiteSoft,
                borderRadius: AppRadius.brPill,
              ),
              child: Text(
                '${l10n.finDashWeekday('${day.weekday}')} '
                '${formatLongDay(day, l10n)}',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.terreCuiteInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: Divider(
              height: AppDimensions.finFeesPanelRule,
              color: AppColors.border,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth * _countShare),
            child: Text(
              l10n.boutiqueStockMovementsCount(count),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
