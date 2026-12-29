import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_success_motion.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_dark_surface.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau sombre de l'écran de fin : médaillon, nom, matricule, classe,
/// phrase de statut.
class AssistantDoneHero extends StatelessWidget {
  final String name;
  final String? matricule;
  final MatriculeStatus matriculeStatus;
  final String level;
  final String status;

  const AssistantDoneHero({
    super.key,
    required this.name,
    required this.matricule,
    required this.matriculeStatus,
    required this.level,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onDark = AppColors.textOnDark;
    final matriculeText = switch (matriculeStatus) {
      MatriculeStatus.assigned => matricule ?? '',
      MatriculeStatus.waiting => l10n.asstDoneMatriculeWaiting,
      MatriculeStatus.atSync => l10n.asstDoneMatriculeAtSync,
    };
    // M10 : le bandeau monte de 14 px en apparaissant.
    return AssistantRise(
      child: ClipRRect(
        borderRadius: AppRadius.brCard,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const KubaPatternLayer(),
              const AssistantGoldAccent(centered: true),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    AssistantDoneBadgeMotion(
                      ringColor: AppColors.asstStepDone,
                      child: Container(
                        width: AppDimensions.asstDoneBadge,
                        height: AppDimensions.asstDoneBadge,
                        decoration: const BoxDecoration(
                          color: AppColors.asstStepDone,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: AppDimensions.asstDoneBadgeGlyph,
                          color: onDark,
                          semanticLabel: l10n.asstDoneTitle,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.asstDoneTitle,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.orDoux,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: AppTypography.serifTitle.copyWith(
                        color: onDark,
                        fontSize:
                            MediaQuery.sizeOf(context).width <
                                AppBreakpoints.detailCompactMax
                            ? AppTypography.headlineLarge.fontSize
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        AssistantRise(
                          delay: AppMotion.doneMatricule,
                          child: _Chip(
                            text: matriculeText,
                            mono: matricule != null,
                          ),
                        ),
                        if (level.isNotEmpty)
                          AssistantRise(
                            delay: AppMotion.doneLevel,
                            child: _Chip(text: level, strong: true),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      status,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: onDark.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool mono;
  final bool strong;

  const _Chip({required this.text, this.mono = false, this.strong = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    // Maquette : le matricule cerclé en chasse fixe, la classe en pastille
    // pleine sans bord.
    decoration: BoxDecoration(
      color: strong
          ? AppColors.textOnDark.withValues(alpha: 0.10)
          : AppColors.textOnDark.withValues(alpha: 0.06),
      borderRadius: strong ? AppRadius.brPill : AppRadius.brMd,
      border: !strong
          ? Border.all(color: AppColors.textOnDark.withValues(alpha: 0.30))
          : null,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (strong) ...[
          Container(
            width: AppSpacing.sm,
            height: AppSpacing.sm,
            decoration: const BoxDecoration(
              color: AppColors.orDoux,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            text,
            style:
                (mono
                        ? AppTextStyles.identifier.copyWith(
                            fontSize: AppTypography.labelLarge.fontSize,
                          )
                        : AppTypography.labelLarge)
                    .copyWith(
                      color: AppColors.textOnDark,
                      fontWeight: strong ? FontWeight.w700 : null,
                      letterSpacing: mono ? 1 : null,
                    ),
          ),
        ),
      ],
    ),
  );
}
