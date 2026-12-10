import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe de la préparation : saisie, jauge, cours sans note ; « Prête »
/// quand rien ne manque.
class ResultsClassCard extends StatelessWidget {
  final ResultsClassReadiness item;

  const ResultsClassCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = item.prete || item.scellee;
    final card = Container(
      padding: const EdgeInsets.all(
        AppDimensions.spacingS + AppDimensions.spacingXS / 2,
      ),
      decoration: BoxDecoration(
        color: ready ? AppColors.rtbReadySurface : AppColors.rtbLateSurface,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        border: Border.all(
          color: ready ? AppColors.rtbReadyBorder : AppColors.rtbLateBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.classe,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
              ),
              Text(
                ready
                    ? l10n.rtbPrepClassReady
                    : '${ResultsFormat.whole(item.saisiePercent)} %',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ready ? AppColors.rtbUpInk : AppColors.rtbGoldInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingS),
          ResultsGauge(
            percent: ready ? 100 : item.saisiePercent,
            color: ready ? AppColors.vertSavane : AppColors.warning,
            height: AppDimensions.rtbClassGauge,
          ),
          if (!ready) ...[
            const SizedBox(height: AppDimensions.spacingXS),
            Text(
              l10n.rtbPrepCourses(item.coursSansNote),
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
    return ResultsLift(radius: AppDimensions.rtbCellRadius, child: card);
  }
}

/// « **11 / 18** classes prêtes » : le nombre de tête en gras (maquette).
class ResultsLeadBold extends StatelessWidget {
  final String text;

  const ResultsLeadBold(this.text, {super.key});

  static final _lead = RegExp(r'^[\d\s/]+');

  @override
  Widget build(BuildContext context) {
    final match = _lead.firstMatch(text);
    if (match == null) return Text(text);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: match.group(0),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          TextSpan(text: text.substring(match.end)),
        ],
      ),
    );
  }
}
