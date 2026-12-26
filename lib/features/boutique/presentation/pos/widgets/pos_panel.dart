import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La carte blanche des blocs du panier et des popins.
class PosPanel extends StatelessWidget {
  final Widget child;

  const PosPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
    ),
    child: Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child),
  );
}

/// « À remettre » : ce qui est encaissé maintenant et remis au réassort.
class PosLaterNotice extends StatelessWidget {
  /// Le début en gras, s'il y en a un.
  final String? strong;
  final String text;

  const PosLaterNotice({super.key, this.strong, required this.text});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: EtTone.warn.soft,
      borderRadius: AppRadius.brMd,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.schedule,
            size: AppDimensions.boutiquePosCardIcon,
            color: EtTone.warn.strong,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.warningInk,
                ),
                children: [
                  if (strong case final lead?)
                    TextSpan(
                      text: '$lead ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Le titre d'un bloc de popin : une icône et ses mots.
class PosHeading extends StatelessWidget {
  final IconData icon;
  final String text;

  const PosHeading(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        size: AppDimensions.boutiquePosCardIcon,
        color: AppColors.bleuArdoise,
      ),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: Text(
          text,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}
