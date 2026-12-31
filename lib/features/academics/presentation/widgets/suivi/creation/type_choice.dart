import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/eval/eval_type_cards.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Quel type d'épreuve ? » : trois cartes et leurs valeurs d'usage.
class TypeChoice extends StatelessWidget {
  final EvaluationPlan plan;

  const TypeChoice({super.key, required this.plan});

  static const _types = [
    TypeEvaluation.interro,
    TypeEvaluation.devoir,
    TypeEvaluation.examen,
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final stacked = box.maxWidth < AppBreakpoints.classCourseRowMin;
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            for (final type in _types)
              Expanded(child: _card(context, type, stacked)),
          ],
        ),
      );
    },
  );

  Widget _card(BuildContext context, TypeEvaluation type, bool stacked) {
    final l10n = AppLocalizations.of(context)!;
    final selected = plan.type == type;
    final enabled = plan.canBe(type);
    final tone = EvaluationTypeTile.tone(type);
    final defaults = evalTypeDefaults(type);
    final max = SuiviLabels.points(context, defaults.max);
    final detail = !enabled
        ? l10n.crsNwTypeNone
        : defaults.poids > 1
        ? l10n.crsNwTypeDetailWeight(max, '${defaults.poids}')
        : l10n.crsNwTypeDetail(
            max,
            SuiviLabels.duration(l10n, defaults.dureeMinutes),
          );
    final label = typeEvaluationLabel(l10n, type);
    final texts = Column(
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: AppTypography.titleSmall),
        ),
        Text(
          detail,
          textAlign: stacked ? TextAlign.center : TextAlign.start,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    final tile = EvaluationTypeTile(type: type, quiet: !selected);
    void onTap() => plan.setType(type);
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      enabled: enabled,
      label: '$label. $detail',
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: EtPressable(
          onTap: enabled ? onTap : null,
          borderRadius: AppRadius.brLg,
          child: Container(
            padding: EdgeInsets.all(stacked ? AppSpacing.sm : AppSpacing.md),
            decoration: BoxDecoration(
              color: selected ? tone.soft : AppColors.surfaceRaised,
              borderRadius: AppRadius.brLg,
              border: Border.all(
                color: selected ? tone.color : AppColors.border,
              ),
            ),
            child: stacked
                ? Column(spacing: AppSpacing.sm, children: [tile, texts])
                : Row(
                    spacing: AppSpacing.md,
                    children: [
                      tile,
                      Expanded(child: texts),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
