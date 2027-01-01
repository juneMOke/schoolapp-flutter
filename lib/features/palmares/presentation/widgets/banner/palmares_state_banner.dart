import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_readiness.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/banner/palmares_lock.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'état du palmarès (R2) : définitif et son cadenas, ou provisoire avec ce
/// qui bloque et le lien qui y mène.
class PalmaresStateBanner extends StatelessWidget {
  final PalmaresProclamation proclamation;

  /// `null` : sans droit de saisir, ou de voir la clôture.
  final VoidCallback? onEntry;
  final VoidCallback? onClosing;

  const PalmaresStateBanner({
    super.key,
    required this.proclamation,
    this.onEntry,
    this.onClosing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provisional = proclamation.entete.provisoire;
    final readiness = PalmaresReadiness.of(l10n, proclamation);
    final toEntry = readiness.examOnly && onEntry != null;
    final action = !provisional
        ? null
        : toEntry
        ? onEntry
        : onClosing;
    final button = action == null
        ? null
        : ResultsBannerButton(
            icon: Icons.arrow_forward_rounded,
            iconAtEnd: true,
            label: toEntry ? l10n.rpvCompleteExam : l10n.rpvSeeClosing,
            onPressed: action,
          );
    final checks = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        for (final check in readiness.checks)
          _Check(check: check, blocking: provisional),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: provisional
              ? AppColors.rdFriseSelectedVeil
              : AppColors.resultsBannerClosedSurface,
          borderRadius: AppRadius.brLg,
          border: Border.all(
            color: provisional
                ? AppColors.rdFriseShadow
                : AppColors.resultsBannerClosedLine,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rdTilePad,
            vertical: AppSpacing.md,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  constraints.maxWidth /
                  MediaQuery.textScalerOf(context).scale(1);
              final head = _head(l10n, provisional);
              if (width >= AppBreakpoints.palmaresStateRowMin) {
                return Row(
                  children: [
                    Expanded(child: head),
                    const SizedBox(width: AppSpacing.md),
                    checks,
                    if (button != null) ...[
                      const SizedBox(width: AppDimensions.rdTilePad),
                      button,
                    ],
                  ],
                );
              }
              final beside = width >= AppBreakpoints.palmaresStateChecksMin;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (beside)
                    Row(
                      children: [
                        Expanded(child: head),
                        const SizedBox(width: AppSpacing.md),
                        checks,
                      ],
                    )
                  else ...[
                    head,
                    const SizedBox(height: AppSpacing.md),
                    checks,
                  ],
                  if (button != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    button,
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, bool provisional) {
    final icon = Icon(
      provisional ? Icons.schedule_rounded : Icons.lock_outline_rounded,
      size: AppDimensions.rpvStateIcon,
      color: AppColors.kubaBannerOn,
    );
    return Row(
      children: [
        Container(
          width: AppDimensions.rpvState,
          height: AppDimensions.rpvState,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: provisional ? AppColors.orDoux : AppColors.rdReady,
            borderRadius: AppRadius.brMd,
          ),
          child: provisional ? icon : PalmaresLock(child: icon),
        ),
        const SizedBox(width: AppDimensions.rdTilePad),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                provisional ? l10n.rplStatusProvisional : l10n.rplStatusFinal,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.kubaBannerOn,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              Text(
                provisional ? l10n.rpvProvisionalText : l10n.rpvFinalText,
                style: AppTypography.resultsBannerText.copyWith(
                  fontSize: AppTypography.rdCardNote.fontSize,
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  final PalmaresCheck check;

  /// Sur un palmarès définitif, une réserve informe sans bloquer.
  final bool blocking;

  const _Check({required this.check, required this.blocking});

  @override
  Widget build(BuildContext context) {
    final (fill, icon) = check.done
        ? (AppColors.rdReady, Icons.check_rounded)
        : blocking
        ? (AppColors.rdLate, Icons.close_rounded)
        : (AppColors.rdTileTrack, Icons.priority_high_rounded);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppDimensions.rpvCheck,
          height: AppDimensions.rpvCheck,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
          child: Icon(
            icon,
            size: AppDimensions.rpvCheckIcon,
            color: AppColors.kubaBannerOn,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            check.text,
            style: AppTypography.resultsBannerText.copyWith(
              fontSize: AppTypography.rdCardNote.fontSize,
              fontWeight: FontWeight.w500,
              color: check.done
                  ? AppColors.rpvGreenSoft
                  : AppColors.resultsBannerWarning,
            ),
          ),
        ),
      ],
    );
  }
}
