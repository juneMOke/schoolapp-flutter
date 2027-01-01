import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une étape scellée en partie (clôture coupée, élève arrivé après) : combien
/// d'élèves n'ont pas leur bulletin, et la reprise du scellement.
class BulletinsResumeNote extends StatelessWidget {
  /// `null` : le nombre n'est pas connu.
  final int? missing;
  final bool sealing;

  /// `null` : sans le droit de sceller.
  final VoidCallback? onResume;

  const BulletinsResumeNote({
    super.key,
    required this.missing,
    required this.sealing,
    required this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = missing;
    final text = Text(
      count == null ? l10n.bulletinsPartial : l10n.bulletinsPartialCount(count),
      style: AppTypography.resultsBannerText.copyWith(
        color: AppColors.rdAlmostInk,
      ),
    );
    const icon = Icon(
      Icons.warning_amber_rounded,
      size: AppSpacing.lg,
      color: AppColors.rdAlmostInk,
    );
    final resume = onResume;
    final button = resume == null
        ? null
        : ResultsBoardButton(
            primary: true,
            icon: Icons.lock_outline_rounded,
            label: sealing
                ? l10n.bulletinsRunningStarting
                : l10n.bulletinsPartialResume,
            onPressed: sealing ? null : resume,
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.rdWarnSurface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.rdWarnLine),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth < AppBreakpoints.dialogCompactMax
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [icon, text, ?button],
                )
              : Row(
                  spacing: AppDimensions.rdFriseGap,
                  children: [
                    icon,
                    Expanded(child: text),
                    ?button,
                  ],
                ),
        ),
      ),
    );
  }
}
