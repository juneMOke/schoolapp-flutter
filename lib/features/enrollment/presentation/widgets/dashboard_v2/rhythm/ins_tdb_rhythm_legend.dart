import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/rhythm/ins_tdb_rhythm_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La légende du rythme : deux pastilles et le trait de la courbe, centrés
/// sous le graphique ; elle passe à la ligne quand la largeur manque.
class InsTdbRhythmLegend extends StatelessWidget {
  const InsTdbRhythmLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTextStyles.caption.copyWith(
      color: AppColors.textSecondary,
    );
    Widget entry(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: AppSpacing.tight),
        Flexible(child: Text(label, style: style)),
      ],
    );
    Widget square(Color c) => Container(
      width: AppSpacing.md,
      height: AppSpacing.md,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(AppSpacing.xs / 2),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        entry(square(insTdbRhythmLegendColors[0]), l10n.insTdbLegendNew),
        entry(square(insTdbRhythmLegendColors[1]), l10n.insTdbLegendFormer),
        entry(
          Container(
            width: AppDimensions.insTdbLegendLine,
            height: AppDimensions.insTdbLegendStroke,
            color: AppColors.terreCuite,
          ),
          l10n.insTdbLegendHeadcount,
        ),
      ],
    );
  }
}
