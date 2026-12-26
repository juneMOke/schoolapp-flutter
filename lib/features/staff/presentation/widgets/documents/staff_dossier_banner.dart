import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_dossier.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_texts.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_dossier_meter.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où en est le dossier : complet, ou ce qui manque — avec les pièces que le
/// contrat exige.
class StaffDossierBanner extends StatelessWidget {
  final StaffDossier dossier;
  final StaffContractKind? kind;

  const StaffDossierBanner({
    super.key,
    required this.dossier,
    required this.kind,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final complete = dossier.isComplete;
    final ink = complete ? AppColors.success : AppColors.staffPartialInk;
    final contract = StaffContractTexts.title(l10n, kind).toLowerCase();
    final phrase = kind == null
        ? l10n.hrAgentFileForAll(dossier.done, dossier.total)
        : l10n.hrAgentFileFor(contract, dossier.done, dossier.total);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: complete ? AppColors.gestureOkSoft : AppColors.staffMissingSoft,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: complete ? AppColors.border : AppColors.staffMissingBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            complete ? Icons.check_circle_outline : Icons.error_outline,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.gridGap),
          Expanded(
            child: Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      complete
                          ? l10n.hrAgentFileComplete
                          : l10n.hrAgentFileMissing(
                              dossier.total - dossier.done,
                            ),
                      style: AppTypography.titleSmall.copyWith(color: ink),
                    ),
                    _phrase(phrase, bold: kind == null ? null : contract),
                  ],
                ),
                StaffDossierMeter(dossier: dossier),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Le statut en gras dans la phrase, où que la langue le place.
  Widget _phrase(String text, {String? bold}) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final at = bold == null ? -1 : text.indexOf(bold);
    if (bold == null || at < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, at)),
          TextSpan(
            text: bold,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: text.substring(at + bold.length)),
        ],
      ),
    );
  }
}
