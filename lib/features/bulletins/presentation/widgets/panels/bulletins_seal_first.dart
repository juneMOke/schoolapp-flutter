import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Scellez d'abord : 2ème trimestre (avec l'examen). Y aller » : l'étape
/// à sceller avant celle-ci, et le chemin pour y aller.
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
        borderRadius: AppRadius.brPill,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppDimensions.spacingXS),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: l10n.bulletinsPrepSealFirstLead),
                      TextSpan(
                        text: BulletinsFormat.uniteAvecExamen(l10n, etape),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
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
                  style: AppTextStyles.caption.copyWith(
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
