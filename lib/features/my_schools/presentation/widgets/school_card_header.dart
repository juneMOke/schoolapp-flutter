import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La bande d'une école, à sa couleur : écusson, nom, lieu, état.
class SchoolCardHeader extends StatelessWidget {
  final SchoolLook look;
  final SchoolState? state;

  const SchoolCardHeader({super.key, required this.look, required this.state});

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: AppRadius.card),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: look.tint.gradient),
        child: Stack(
          children: [
            const KubaPatternLayer(),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MySchoolsDimensions.stripHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.orDoux,
                      AppColors.orDoux.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.35],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SchoolBadge(
                    look: look,
                    size: MySchoolsDimensions.cardBadge,
                    onTint: true,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _names()),
                  if (state != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    SchoolStateChip(state),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _names() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          look.school.name,
          // Le site finit le nom : le couper rendrait deux écoles d'un même
          // groupe indiscernables au téléphone.
          maxLines: 6,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.sectionTitle.copyWith(
            fontFamily: AppTypography.serifTitle.fontFamily,
            fontSize: 18,
            height: 1.22,
            color: AppColors.textOnDark,
          ),
        ),
      ),
      if (look.place.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 13,
                color: AppColors.textOnDark.withValues(alpha: 0.82),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  look.place,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textOnDark.withValues(alpha: 0.82),
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// « Active », « À surveiller », « À l'arrêt » : toujours une icône et un mot,
/// jamais la couleur seule.
class SchoolStateChip extends StatelessWidget {
  final SchoolState state;

  const SchoolStateChip(this.state, {super.key});

  @override
  Widget build(BuildContext context) {
    final tone = SchoolTone.ofState(state);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              switch (state) {
                SchoolState.active => Icons.check_circle_outline_rounded,
                SchoolState.watch => Icons.error_outline_rounded,
                SchoolState.stopped => Icons.pause_circle_outline_rounded,
              },
              size: 13,
              color: tone.ink,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              SchoolTexts.state(state, AppLocalizations.of(context)!),
              style: AppTextStyles.badge.copyWith(
                letterSpacing: 0,
                fontWeight: FontWeight.w600,
                color: tone.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
