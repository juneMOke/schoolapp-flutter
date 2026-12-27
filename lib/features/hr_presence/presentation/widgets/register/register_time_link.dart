import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/tap_target_height.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une heure sous le nom : petite à lire, 48 dp à toucher.
class RegisterTimeLink extends StatelessWidget {
  final IconData icon;
  final ClockTime? time;
  final String empty;
  final String action;
  final VoidCallback onTap;

  const RegisterTimeLink({
    super.key,
    required this.icon,
    required this.time,
    required this.empty,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final known = time != null;
    final color = known ? AppColors.textSecondary : AppColors.textMutedAa;
    return Tooltip(
      message: action,
      child: Semantics(
        button: true,
        label: '$action ${time?.wire ?? ''}',
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brSm,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.minTouchTarget,
            ),
            child: TapZoneFoot(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: AppSpacing.md, color: color),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    time?.wire ?? empty,
                    style: AppTypography.bodySmall.copyWith(
                      color: color,
                      fontWeight: known ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une petite ligne posée au pied d'une zone d'appui de pleine hauteur, à
/// [AppSpacing.sm] du bas : le reste de la zone passe sur le nom, au-dessus.
class TapZoneFoot extends StatelessWidget {
  final Widget child;

  const TapZoneFoot({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: TapTargetHeight.of(context)),
    child: Align(
      alignment: AlignmentDirectional.bottomStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: child,
      ),
    ),
  );
}
