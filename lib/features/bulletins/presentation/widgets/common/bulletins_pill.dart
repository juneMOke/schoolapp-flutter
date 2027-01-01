import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une pastille de la page : la remise, l'état d'un bulletin, un manque.
class BulletinsPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color ink;
  final Color soft;

  const BulletinsPill({
    super.key,
    this.icon,
    required this.label,
    required this.ink,
    required this.soft,
  });

  const BulletinsPill.delivered({super.key, required this.label})
    : icon = Icons.check_rounded,
      ink = AppColors.rdReadyInk,
      soft = AppColors.rdReadySoft;

  const BulletinsPill.visible({super.key, required this.label})
    : icon = Icons.visibility_outlined,
      ink = AppColors.bulSentInk,
      soft = AppColors.bulSentSoft;

  const BulletinsPill.pending({super.key, required this.label})
    : icon = Icons.schedule_rounded,
      ink = AppColors.rdNeutralInk,
      soft = AppColors.rdNeutralSoft;

  const BulletinsPill.missing({super.key, required this.label, this.icon})
    : ink = AppColors.rdAlmostInk,
      soft = AppColors.rdAlmostSoft;

  const BulletinsPill.alert({super.key, required this.label, this.icon})
    : ink = AppColors.rdLateInk,
      soft = AppColors.rdLateSoft;

  /// L'état d'une ligne : la remise d'un bulletin scellé, ou ce qui manque à
  /// un provisoire. Elle surgit quand elle change (M5).
  static Widget of(AppLocalizations l10n, BulletinRow row) {
    final delivered = row.bulletin?.remisLe;
    final pill = row.scelle
        ? delivered != null
              ? BulletinsPill.delivered(
                  label: l10n.bulletinsRemiseDeliveredOn(
                    BulletinsFormat.day(delivered),
                  ),
                )
              : BulletinsPill.pending(label: l10n.bulletinsRemisePending)
        : !row.verifie
        ? BulletinsPill.pending(label: l10n.bulletinsRowProvisional)
        : row.aucuneNote
        ? BulletinsPill.alert(
            icon: Icons.error_outline_rounded,
            label: l10n.bulletinsRowNoGrade,
          )
        : row.manquantes > 0
        ? BulletinsPill.missing(
            icon: Icons.warning_amber_rounded,
            label: l10n.bulletinsRowMissing(row.manquantes),
          )
        : BulletinsPill(
            icon: Icons.check_circle_outline_rounded,
            label: l10n.bulletinsRowComplete,
            ink: AppColors.bulCompleteInk,
            soft: AppColors.bulCompleteSoft,
          );
    return ResultsPop(key: ValueKey((row.key, pill.label)), child: pill);
  }

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: AppDimensions.buPill),
    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.rdFriseGap),
    decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppDimensions.buPillIcon, color: ink),
          const SizedBox(width: AppSpacing.xs + 1),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.rdMicro.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
