import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dossier_incomplete_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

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
      status = EteeloTonePill(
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
      status = EteeloTonePill(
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
