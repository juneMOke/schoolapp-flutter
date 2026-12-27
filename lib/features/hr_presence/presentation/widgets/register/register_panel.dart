import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte de la file d'arrivée : icône, titre, nombre, geste de tête, puis
/// ses lignes et, s'il y a lieu, un pied.
class RegisterPanel extends StatelessWidget {
  final IconData icon;
  final String title;

  /// `null` pendant le chargement : la pastille est un fantôme.
  final int? count;

  /// La teinte de l'icône et de la pastille.
  final Color color;
  final Color soft;
  final Widget? action;
  final Widget child;
  final String? footer;

  /// Le pied s'annonce au lecteur d'écran quand il change.
  final bool footerLive;

  const RegisterPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.count,
    required this.color,
    required this.soft,
    required this.child,
    this.action,
    this.footer,
    this.footerLive = false,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
      boxShadow: AppElevation.shadowCard,
    ),
    child: ClipRRect(
      borderRadius: AppRadius.brCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(),
          const Divider(height: 1, color: AppColors.border),
          child,
          if (footer case final note?) ...[
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Semantics(
                liveRegion: footerLive,
                child: Text(
                  note,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _head() => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.hrPresRegAvatarSmall,
            height: AppDimensions.hrPresRegAvatarSmall,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(icon, size: AppSpacing.lg, color: color),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          _count(),
          if (action case final gesture?) ...[
            const SizedBox(width: AppSpacing.sm),
            gesture,
          ],
        ],
      ),
    ),
  );

  Widget _count() {
    final count = this.count;
    if (count == null) {
      return const EteeloSkeletonBox(
        width: AppSpacing.xxl,
        height: AppSpacing.xl,
        borderRadius: AppRadius.brPill,
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.brPill),
      child: Text(
        '$count',
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
