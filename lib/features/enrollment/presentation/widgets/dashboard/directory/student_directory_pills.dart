import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dossier_incomplete_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pastille de la liste nominative : fond doux, encre accentuée, bord léger —
/// le même dessin que la pastille de type du registre des inscrits. Le
/// libellé est toujours écrit : la couleur ne fait que l'appuyer.
class DirectoryTonePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;
  final Color soft;

  const DirectoryTonePill({
    super.key,
    required this.icon,
    required this.label,
    required this.ink,
    required this.soft,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.chipPaddingH,
      vertical: AppDimensions.chipPaddingV,
    ),
    decoration: BoxDecoration(
      color: soft,
      borderRadius: BorderRadius.circular(
        AppDimensions.enrollmentDashboardPillRadius,
      ),
      border: Border.all(color: ink.withValues(alpha: 0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: AppDimensions.enrollmentDashboardTypePillIconSize,
          color: ink,
        ),
        const SizedBox(width: AppDimensions.spacingXS),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.badge.copyWith(color: ink),
          ),
        ),
      ],
    ),
  );
}

/// La cellule « Dossier » : Complet (vert), À compléter (ambre, avec la liste
/// des manques au survol) ou Désactivé (gris) ; l'arriéré éventuel dessous,
/// en rouge.
class DirectoryDossierCell extends StatelessWidget {
  final StudentDirectoryRow row;

  const DirectoryDossierCell({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final owing = [
      for (final m in row.arrears?.entries ?? const [])
        if (m.amountInCents > 0) MoneyFormat.format(m),
    ];
    final Widget status;
    if (row.deactivated) {
      status = DirectoryTonePill(
        icon: Icons.pause_circle_outline_rounded,
        label: l10n.dirDossierDeactivated,
        ink: AppColors.textSecondary,
        soft: AppColors.surfaceAlt,
      );
    } else if (row.missing.isNotEmpty) {
      status = Tooltip(
        message: l10n.dossierMissingList(
          DossierGapLabels.join(l10n, row.missing),
        ),
        child: const DossierIncompletePill(compact: true),
      );
    } else {
      status = DirectoryTonePill(
        icon: Icons.check_rounded,
        label: l10n.dirDossierComplete,
        ink: AppColors.success,
        soft: AppColors.financeDetailSuccessSoft,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        status,
        if (owing.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.arrearsAmount(owing.join(' · ')),
            style: AppTextStyles.badge.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
