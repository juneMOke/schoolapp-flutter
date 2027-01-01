import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Provisoire. La 5ème période est en cours de saisie (82 % des notes
/// saisies). Moyennes et rangs bougeront jusqu'à la clôture. »
class ResultsProvisionalNote extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsProvisionalNote({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    final saisieKey = header.saisieCibleKey;
    final current = saisieKey == null ? null : dashboard.caseOf(saisieKey);
    final percent = header.saisiePercent;
    final String lead;
    if (current == null) {
      lead = l10n.rtbProvisionalSomeOpen(ResultsUnitScope.of(context));
    } else if (percent == null) {
      lead = l10n.rtbProvisionalCurrent(current.libelle);
    } else {
      lead = l10n.rtbProvisionalCurrentPercent(
        current.libelle,
        ResultsFormat.whole(percent),
      );
    }
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingM - AppDimensions.spacingXS,
          vertical: AppDimensions.spacingS + AppDimensions.spacingXS / 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.rtbCurrentSoft,
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          border: Border.all(color: AppColors.rtbCurrentBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: AppDimensions.spacingXS / 2),
              child: Icon(
                Icons.schedule,
                size: AppDimensions.spacingM,
                color: AppColors.warningInk,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: l10n.rtbProvisionalTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.rtbGoldInk,
                      ),
                    ),
                    const TextSpan(text: ' '),
                    TextSpan(text: l10n.rtbProvisionalBody(lead)),
                  ],
                ),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.rtbCurrentText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
