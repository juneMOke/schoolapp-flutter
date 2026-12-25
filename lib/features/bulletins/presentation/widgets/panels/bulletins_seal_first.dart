import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Scellez d'abord : 2ème trimestre (avec l'examen). Y aller » (R4).
class BulletinsSealFirst extends StatelessWidget {
  final BulletinUnite etape;
  final VoidCallback onGo;

  const BulletinsSealFirst({
    super.key,
    required this.etape,
    required this.onGo,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onGo,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppSpacing.xl),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: AppDimensions.buStepIcon,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: l10n.bulletinsPrepSealFirstLead),
                      TextSpan(
                        text: BulletinsFormat.uniteAvecExamen(l10n, etape),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const TextSpan(text: '. '),
                      TextSpan(
                        text: l10n.bulletinsPrepGoThere,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.bleuArdoise,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  style: AppTypography.resultsBannerText.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
