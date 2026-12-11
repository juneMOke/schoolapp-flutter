import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La génération qui tourne sur le serveur : « n / total » et une barre.
/// L'écran reste utilisable : la génération continue même s'il se ferme.
class BulletinsClotureProgress extends StatelessWidget {
  final ClotureState state;

  const BulletinsClotureProgress({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final task = state.task;
    final total = task?.total ?? 0;
    final done = task?.faits ?? 0;
    final line = task == null
        ? l10n.bulletinsRunningStarting
        : l10n.bulletinsRunningLine(done, total);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.bulletinNextSoft,
          borderRadius: AppRadius.brLg,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                line,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.bulletinNextInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: AppRadius.brPill,
                child: LinearProgressIndicator(
                  // Total inconnu (lancement) : barre indéterminée.
                  value: total > 0 ? (done / total).clamp(0.0, 1.0) : null,
                  minHeight: AppDimensions.bulletinsProgressBar,
                  color: AppColors.bulletinNextInk,
                  backgroundColor: AppColors.surfaceAlt,
                ),
              ),
              if (state.suiviPerdu) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.bulletinsRunningLost,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
