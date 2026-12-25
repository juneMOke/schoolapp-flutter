import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_two_up.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Trois blocs fantômes, à la place des panneaux.
class ExpenseOverviewLoading extends StatelessWidget {
  final double width;

  const ExpenseOverviewLoading({super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    const box = EteeloSkeletonBox(
      height: AppDimensions.depTdbSkeletonPanel,
      borderRadius: AppRadius.brCard,
    );
    return Semantics(
      label: AppLocalizations.of(context)!.depTdbLoading,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          box,
          const SizedBox(height: AppSpacing.sectionGap),
          FinDashTwoUp(width: width, children: const [box, box]),
        ],
      ),
    );
  }
}

/// L'école n'a encore rien dépensé.
class ExpenseOverviewEmpty extends StatelessWidget {
  /// `null` : le compte ne dépose pas de demande.
  final VoidCallback? onNew;

  const ExpenseOverviewEmpty({super.key, required this.onNew});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      medallionIcon: Icons.receipt_long_outlined,
      label: l10n.depTdbEmpty,
      description: l10n.depTdbEmptyHint,
      fullWidthCard: true,
      accentColor: AppColors.terreCuite,
      primaryAction: onNew == null
          ? null
          : EteeloButton.primary(
              label: l10n.depTdbNewRequest,
              icon: Icons.add_rounded,
              onPressed: onNew,
              fullWidth: false,
            ),
    );
  }
}
