import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte du corps : son icône, son titre, et ce qui se range à droite.
class AgentWindowCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final Widget child;

  const AgentWindowCard({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => KubaPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppSpacing.lg, color: AppColors.financeInk),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    ),
  );
}

/// Une petite pastille teintée (« 1 à justifier », « règle de la Paie »).
class AgentWindowPill extends StatelessWidget {
  final String label;
  final Color fill;
  final Color ink;

  const AgentWindowPill({
    super.key,
    required this.label,
    required this.fill,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm + AppSpacing.xs / 2,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Text(
      label,
      style: AppTypography.labelSmall.copyWith(
        color: ink,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
