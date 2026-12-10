import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_save_status_indicator.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le titre du bandeau (D1-D3) : « Classe 7e A · 3ème période », le niveau
/// et l'effectif, la jauge du % saisi de l'étape, puis l'état de
/// l'enregistrement. Le titre se renouvelle (fondu, léger glissement) quand
/// la classe ou l'étape change.
class CoteBandTitle extends StatelessWidget {
  final String title;

  /// « 7ème (CTEB) · 11 élèves » ; `null` avant la première classe.
  final String? detail;

  /// Le % saisi de l'étape, de 0 à 1 ; `null` : pas de jauge.
  final double? progress;

  const CoteBandTitle({
    super.key,
    required this.title,
    this.detail,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final motion = resultsMotion(context);
    final percent = progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: motion ? AppMotion.titleSwap : Duration.zero,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, AppDimensions.coteTitleSlide),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.topStart,
            children: [...previous, ?current],
          ),
          child: Text(
            title,
            key: ValueKey(title),
            style: AppTypography.coteBandTitle.copyWith(
              color: AppColors.bleuProfond,
            ),
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: AppDimensions.spacingXS),
          Wrap(
            spacing: AppDimensions.spacingS,
            runSpacing: AppDimensions.spacingXS,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                detail!,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (percent != null) ...[
                SizedBox(
                  width: AppDimensions.coteBandGauge,
                  child: ResultsGauge(
                    percent: percent * 100,
                    color: AppColors.warning,
                    height: AppDimensions.coteBandGaugeHeight,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.coteBandPercent(
                          (percent * 100).round().toString(),
                        ),
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(text: '  ${l10n.coteBandStepShare}'),
                    ],
                  ),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          BlocBuilder<CoteSaveCubit, CoteSaveStatus>(
            builder: (context, status) => CoteSaveStatusIndicator(
              status: status,
              onRetry: context.read<CoteSaveCubit>().retry,
            ),
          ),
        ],
      ],
    );
  }
}
