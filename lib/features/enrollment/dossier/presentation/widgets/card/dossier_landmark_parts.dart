import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_guardians_read.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les pièces d'un repère de la carte : libellé, valeur(s), sous-ligne.
final dossierLandmarkSub = AppTypography.bodySmall.copyWith(
  color: AppColors.textOnDark.withValues(alpha: 0.72),
);

class DossierLandmarkValue {
  final String text;
  final Color color;

  const DossierLandmarkValue(this.text, {this.color = AppColors.textOnDark});
}

class DossierLandmark extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<DossierLandmarkValue> values;
  final Widget? trailing;
  final String? sub;
  final List<Widget> extra;

  const DossierLandmark({
    super.key,
    required this.icon,
    required this.label,
    required this.values,
    this.trailing,
    this.sub,
    this.extra = const [],
  });

  @override
  Widget build(BuildContext context) {
    final sub = this.sub;
    final trailing = this.trailing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: PdDim.landmarkIcon, color: AppColors.orDoux),
            const SizedBox(width: AppSpacing.tight),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: dossierLandmarkSub,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final v in values)
          Row(
            children: [
              Flexible(
                child: Text(
                  v.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium.copyWith(
                    color: v.color,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing,
              ],
            ],
          ),
        ...extra,
        if (sub != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            sub,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: dossierLandmarkSub,
          ),
        ],
      ],
    );
  }
}

/// Le petit carré vert « Appeler » du repère tuteur (cible de 48 dp).
class DossierCallSquare extends StatelessWidget {
  final String phone;
  final String name;

  const DossierCallSquare({super.key, required this.phone, required this.name});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context)!.pdCallName(name),
    excludeSemantics: true,
    child: InkWell(
      onTap: () => dossierCall(phone),
      customBorder: const CircleBorder(),
      child: SizedBox.square(
        dimension: AppDimensions.minTouchTarget,
        child: Center(
          child: Container(
            width: PdDim.callButton,
            height: PdDim.callButton,
            decoration: const BoxDecoration(
              color: AppColors.vertSavane,
              borderRadius: AppRadius.brSm,
            ),
            child: const Icon(
              Icons.call_outlined,
              size: PdDim.callGlyph,
              color: AppColors.textOnDark,
            ),
          ),
        ),
      ),
    ),
  );
}
