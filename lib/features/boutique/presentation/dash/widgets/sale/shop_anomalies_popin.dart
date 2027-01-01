import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_anomaly.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_anomalies_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/states/shop_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les anomalies de la période. Celle d'une vente rend l'identifiant de cette
/// vente en se fermant : la page ouvre sa fiche.
class ShopAnomaliesPopin extends StatelessWidget {
  final VoidCallback onRetry;

  const ShopAnomaliesPopin({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: l10n.shopDashTitle,
      title: l10n.shopAnomalyTitle,
      width: AppDimensions.shopSalePopin,
      body: BlocBuilder<ShopAnomaliesCubit, ShopAnomaliesState>(
        builder: (context, state) {
          final list = state.anomalies;
          if (list == null) {
            final failure = state.failure;
            return failure == null
                ? EteeloListSkeleton(
                    rowCount: 3,
                    semanticsLabel: l10n.shopAnomalyTitle,
                  )
                : ShopResultsErrorState(failure: failure, onRetry: onRetry);
          }
          if (list.isEmpty) {
            return EteeloEmptyResult(
              label: l10n.shopAnomalyNone,
              medallionIcon: Icons.check_rounded,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [for (final a in list) _tile(context, a, l10n)],
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, ShopAnomaly a, AppLocalizations l10n) {
    final sale = a.saleId;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Material(
      color: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: sale == null ? null : () => Navigator.of(context).pop(sale),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.shopAnomalyType(a.type),
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      [
                        l10n.shopAnomalySource(a.source),
                        formatSchoolDateTime(a.detectedAt),
                      ].join(' · '),
                      style: muted,
                    ),
                    if ((a.appliedInCents, a.expectedInCents, a.currency) case (
                      final applied?,
                      final expected?,
                      final currency?,
                    ))
                      Text(
                        l10n.shopAnomalyPrices(
                          MoneyFormat.compact(Money(applied, currency)),
                          MoneyFormat.compact(Money(expected, currency)),
                        ),
                        style: muted,
                      ),
                    if (a.detail case final detail? when detail.isNotEmpty)
                      Text(detail, style: muted),
                  ],
                ),
              ),
              if (sale != null)
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: AppDimensions.finFeesEditIcon,
                  color: AppColors.bleuArdoise,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
