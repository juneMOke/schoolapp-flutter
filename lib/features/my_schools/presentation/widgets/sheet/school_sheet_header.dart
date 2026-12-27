import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_card_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête de la fiche, à la couleur de l'école.
class SchoolSheetHeader extends StatelessWidget {
  final SchoolLook look;
  final SchoolFigures? figures;
  final VoidCallback onClose;

  const SchoolSheetHeader({
    super.key,
    required this.look,
    required this.figures,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final soft = AppColors.textOnDark.withValues(alpha: 0.82);
    final small = AppTextStyles.body.copyWith(
      fontSize: 13,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: soft,
    );
    final position = SchoolTexts.position(look.school, l10n);
    final cycles = figures?.cycles ?? const <String>[];
    final state = figures?.state;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: look.tint.gradient),
      child: Stack(
        children: [
          const KubaPatternLayer(),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.textOnDark,
                            width: 3,
                          ),
                        ),
                        child: SchoolBadge(look: look, size: 62),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            KubaBannerOvertitle(l10n.msSheetTitle),
                            Semantics(
                              header: true,
                              child: Text(
                                look.school.name,
                                style: AppTypography.serifTitle.copyWith(
                                  fontSize: 21,
                                  height: 1.25,
                                  color: AppColors.textOnDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            if (look.fullPlace.isNotEmpty)
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 13,
                                    color: soft,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(look.fullPlace, style: small),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.msClose,
                        onPressed: onClose,
                        constraints: const BoxConstraints.tightFor(
                          width: AppDimensions.minTouchTarget,
                          height: AppDimensions.minTouchTarget,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.textOnDark.withValues(
                            alpha: 0.1,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadius.brMd,
                          ),
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.textOnDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.tight,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (state != null) SchoolStateChip(state),
                      if (position != null)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.textOnDark.withValues(alpha: 0.16),
                            borderRadius: AppRadius.brPill,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 2,
                            ),
                            child: Text(
                              l10n.msYou(position),
                              style: AppTextStyles.badge.copyWith(
                                letterSpacing: 0,
                                color: AppColors.textOnDark,
                              ),
                            ),
                          ),
                        ),
                      if (cycles.isNotEmpty)
                        Text(cycles.join(' · '), style: small),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
