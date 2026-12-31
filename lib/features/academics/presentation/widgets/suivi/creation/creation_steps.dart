import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les étapes de l'assistant, sous sa tête : faite (coche), en cours, à venir.
/// Une étape faite s'ouvre en la touchant.
class CreationSteps extends StatelessWidget {
  final List<String> labels;
  final int step;
  final ValueChanged<int>? onStep;

  /// Les étapes déjà remplies, hors leur ordre : une épreuve qu'on modifie.
  final Set<int> filled;

  const CreationSteps({
    super.key,
    required this.labels,
    required this.step,
    required this.onStep,
    this.filled = const {},
  });

  @override
  Widget build(BuildContext context) {
    final stacked =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(child: _step(context, i, label, stacked)),
        ],
      ),
    );
  }

  Widget _step(BuildContext context, int i, String label, bool stacked) {
    final current = i == step;
    final done = !current && (i < step || filled.contains(i));
    final onTap = done && onStep != null ? () => onStep!(i) : null;
    final dot = Container(
      width: AppDimensions.crsStepDot,
      height: AppDimensions.crsStepDot,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: current
            ? AppColors.bleuArdoise
            : done
            ? AppColors.vertSavane
            : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: current || done
            ? null
            : Border.all(color: AppColors.borderStrong),
      ),
      child: done
          ? const Icon(
              Icons.check_rounded,
              size: AppDimensions.agendaActionIcon,
              color: AppColors.textOnDark,
            )
          : Text(
              '${i + 1}',
              textScaler: TextScaler.noScaling,
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: current ? AppColors.textOnDark : AppColors.textSecondary,
              ),
            ),
    );
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 1,
      style: AppTypography.labelLarge.copyWith(
        fontWeight: current ? FontWeight.w700 : FontWeight.w500,
        color: current ? AppColors.bleuProfond : AppColors.textSecondary,
      ),
    );
    return Semantics(
      button: onTap != null,
      selected: current,
      label: AppLocalizations.of(
        context,
      )!.crsNwStepSpoken(i + 1, labels.length, label),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.md,
          ),
          child: Flex(
            direction: stacked ? Axis.vertical : Axis.horizontal,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: stacked ? MainAxisSize.min : MainAxisSize.max,
            spacing: stacked ? AppSpacing.xs : AppSpacing.sm,
            children: [
              dot,
              if (stacked)
                FittedBox(fit: BoxFit.scaleDown, child: text)
              else
                Flexible(
                  child: FittedBox(fit: BoxFit.scaleDown, child: text),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une carte de l'assistant : sa question, une précision, son contenu.
class CreationCardTitle extends StatelessWidget {
  final String title;
  final String? hint;

  const CreationCardTitle(this.title, {super.key, this.hint});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: AppTypography.agendaHeroYear.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
      ),
      if (hint case final hint?)
        Text(
          hint,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ],
  );
}

/// Ce qui manque, sous le champ concerné.
class CreationIssue extends StatelessWidget {
  final String text;

  const CreationIssue(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: AppTypography.bodySmall.copyWith(color: AppColors.error),
    ),
  );
}
