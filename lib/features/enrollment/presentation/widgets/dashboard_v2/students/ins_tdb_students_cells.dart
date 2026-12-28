import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _pillSoftPercent = 12;

EteeloTonePill _pill(IconData icon, String label, Color ink) => EteeloTonePill(
  icon: icon,
  label: label,
  ink: ink,
  soft: DashboardTones.teinte(ink, _pillSoftPercent),
);

/// « Nouvel élève » (bleu) ou « Ancien élève » (vert).
class InsTdbTypePill extends StatelessWidget {
  final DirectoryType type;
  const InsTdbTypePill({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return type == DirectoryType.formerStudent
        ? _pill(
            Icons.how_to_reg_outlined,
            l10n.insTdbLatestFormer,
            AppColors.vertSavane,
          )
        : _pill(
            Icons.person_add_alt_outlined,
            l10n.insTdbLatestNew,
            AppColors.bleuArdoise,
          );
  }
}

/// Le tuteur et son numéro, ou « Sans tuteur » en rouge.
class InsTdbGuardianCell extends StatelessWidget {
  final StudentDirectoryRow row;
  const InsTdbGuardianCell({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = row.guardianName;
    if (name == null || name.trim().isEmpty) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: _pill(
          Icons.person_off_outlined,
          l10n.insTdbGuardianWithout,
          AppColors.error,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
        ),
        if (row.guardianPhone case final phone?)
          Text(
            PhoneNumberFormat.display(phone),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
              fontFeatures: AppTextStyles.tabularFigures,
            ),
          ),
      ],
    );
  }
}

/// Complet (vert), À compléter (ocre) et « Manque : … », ou Désactivé ;
/// l'arriéré de l'an dernier dessous, en rouge.
class InsTdbDossierCell extends StatelessWidget {
  final StudentDirectoryRow row;
  const InsTdbDossierCell({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final owing = [
      for (final m in row.arrears?.entries ?? const [])
        if (m.amountInCents > 0) MoneyFormat.compact(m),
    ];
    final Widget status;
    String? missing;
    if (row.deactivated) {
      status = _pill(
        Icons.pause_circle_outline_rounded,
        l10n.insTdbDossierDeactivated,
        AppColors.textSecondary,
      );
    } else if (row.missing.isNotEmpty) {
      status = _pill(
        Icons.error_outline_rounded,
        l10n.insTdbDossierIncomplete,
        AppColors.insOcre,
      );
      missing = l10n.insTdbMissingList(
        DossierGapLabels.join(l10n, row.missing).toLowerCase(),
      );
    } else {
      status = _pill(
        Icons.check_rounded,
        l10n.insTdbDossierComplete,
        AppColors.success,
      );
    }
    final small = AppTypography.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        status,
        if (missing != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(missing, style: small.copyWith(color: AppColors.insOcre)),
        ],
        if (owing.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.insTdbArrearsLine(owing.join(' · ')),
            style: small.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
