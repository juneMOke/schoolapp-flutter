import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fond sombre du bandeau de la page agent, et son filet.
class StaffAgentBanner extends StatelessWidget {
  final Widget child;

  const StaffAgentBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          AppColors.kubaBannerStart,
          AppColors.kubaBannerMid,
          AppColors.kubaBannerEnd,
        ],
      ),
    ),
    child: Stack(
      children: [
        const KubaPatternLayer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: child,
              ),
            ),
            const _Stripe(),
          ],
        ),
      ],
    ),
  );
}

/// Le nom, dans le bandeau.
class StaffBannerTitle extends StatelessWidget {
  final String text;

  const StaffBannerTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AppTypography.titleLarge.copyWith(color: AppColors.kubaBannerOn),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

class StaffBackTile extends StatelessWidget {
  final VoidCallback onBack;

  const StaffBackTile({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.staffActionBack;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: EteeloActivatable(
        semanticLabel: label,
        onActivate: onBack,
        builder: (context, highlight) => Container(
          width: AppDimensions.minTouchTarget,
          height: AppDimensions.minTouchTarget,
          decoration: BoxDecoration(
            color: highlight.hovered || highlight.focused
                ? AppColors.kubaBannerTileHover
                : AppColors.kubaBannerTile,
            borderRadius: AppRadius.brMd,
            border: highlight.focused
                ? Border.all(color: AppColors.orDoux, width: 2)
                : null,
          ),
          child: const Icon(Icons.arrow_back, color: AppColors.kubaBannerOn),
        ),
      ),
    );
  }
}

/// Le filet terre cuite → or → vert sous le bandeau.
class _Stripe extends StatelessWidget {
  const _Stripe();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 3,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.kubaBannerStripeStart,
            AppColors.kubaBannerStripeMid,
            AppColors.kubaBannerStripeEnd,
          ],
        ),
      ),
    ),
  );
}
