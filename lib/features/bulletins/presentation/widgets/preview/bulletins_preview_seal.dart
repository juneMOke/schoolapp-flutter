import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_pill.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le sceau d'un bulletin : son numéro et sa date, sa remise ; ou pourquoi
/// il est encore provisoire.
class BulletinsPreviewSeal extends StatelessWidget {
  final BulletinRow row;

  const BulletinsPreviewSeal({super.key, required this.row});

  String _detail(AppLocalizations l10n) {
    final b = row.bulletin;
    if (b != null) {
      return [
        l10n.bulletinsPreviewSealed(BulletinsFormat.day(b.scelleLe)),
        if (b.visibleParents) l10n.bulletinsPreviewVisible,
        if (b.rectificatif case final n?) l10n.bulletinsPreviewRectified(n),
      ].join(' · ');
    }
    if (!row.verifie) return l10n.bulletinsPreviewUnknown;
    if (row.aucuneNote) return l10n.bulletinsPreviewNoGrade;
    if (row.manquantes == 0) return l10n.bulletinsPreviewComplete;
    return row.coursManquants.isEmpty
        ? l10n.bulletinsRowMissing(row.manquantes)
        : l10n.bulletinsPreviewMissing(row.coursManquants.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sealed = row.scelle;
    final pill = BulletinsPill.of(l10n, row);
    final body = Row(
      children: [
        Container(
          width: AppDimensions.buPreviewSeal,
          height: AppDimensions.buPreviewSeal,
          decoration: BoxDecoration(
            color: sealed ? AppColors.rdReadySoft : AppColors.rdAlmostSoft,
            borderRadius: AppRadius.brMd,
          ),
          child: Icon(
            sealed ? Icons.lock_outline_rounded : Icons.schedule_rounded,
            size: AppDimensions.rdMedallionIcon,
            color: sealed ? AppColors.rdReadyInk : AppColors.rdAlmostInk,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sealed
                    ? l10n.bulletinsSealedNumber(
                        row.bulletin?.numeroImprime ?? BulletinsFormat.dash,
                      )
                    : l10n.bulletinsPreviewProvisional,
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  height: 1.3,
                  color: AppColors.bleuProfond,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                _detail(l10n),
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.rdFigureRadius),
        border: Border.all(color: AppColors.rdNeutralCell),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.rdTilePad,
          vertical: AppSpacing.md,
        ),
        child: ResultsSheetFrame.isSheet(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [body, pill],
              )
            : Row(
                children: [
                  Expanded(child: body),
                  const SizedBox(width: AppSpacing.md),
                  pill,
                ],
              ),
      ),
    );
  }
}
