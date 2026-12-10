import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Arriérés des années précédentes » (Recouvrement v3, § 4.2) : le reste dû
/// d'avant, par devise, à part — il n'entre ni dans le taux, ni dans la
/// règle, ni dans les compteurs de l'année. Rien quand il n'y en a pas.
class RecoveryPriorArrearsCard extends StatelessWidget {
  final List<RecoveryPriorArrear> arrears;

  const RecoveryPriorArrearsCard({super.key, required this.arrears});

  @override
  Widget build(BuildContext context) {
    final owed =
        [
          for (final a in arrears)
            if (a.outstandingInCents > 0) a,
        ]..sort(
          (a, b) =>
              (a.currency == 'USD' ? 0 : 1) - (b.currency == 'USD' ? 0 : 1),
        );
    if (owed.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return EteeloStatsCard(
      title: l10n.recoveryPriorArrearsTitle,
      subtitle: l10n.recoveryPriorArrearsSubtitle,
      icon: Icons.history,
      tone: DashboardSense.attente,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.spacingXS,
        children: [
          for (final a in owed)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: MoneyFormat.format(
                      Money.parse(a.outstandingInCents, a.currency),
                    ),
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: DashboardTones.encreLisible(
                        DashboardSense.manquant,
                      ),
                    ),
                  ),
                  TextSpan(
                    text: '  ${l10n.recoveryPriorArrearsStudents(a.students)}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
