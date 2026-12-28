import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied de la fenêtre d'une classe : « ‹ 1 / 21 › », les deux autres
/// onglets, « Fermer ».
class ClassDashClassFoot extends StatelessWidget {
  final int index;
  final int count;

  /// −1 ou +1.
  final ValueChanged<int> onStep;

  /// `null` : le lien ne paraît pas.
  final VoidCallback? onDistribution;
  final VoidCallback? onLists;

  const ClassDashClassFoot({
    super.key,
    required this.index,
    required this.count,
    required this.onStep,
    required this.onDistribution,
    required this.onLists,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        _step(
          context,
          Icons.chevron_left,
          l10n.clsDashPrevious,
          index > 0 ? () => onStep(-1) : null,
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.clsDashPosition(index + 1, count),
            style: AppTypography.finance.copyWith(
              color: AppColors.textMutedAa,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        _step(
          context,
          Icons.chevron_right,
          l10n.clsDashNext,
          index < count - 1 ? () => onStep(1) : null,
        ),
      ],
    );
    final links = Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (onDistribution != null)
          KubaButton(
            label: l10n.clsDashToDistribution,
            icon: Icons.grid_view_outlined,
            tone: KubaButtonTone.outline,
            onPressed: onDistribution,
          ),
        if (onLists != null)
          KubaButton(
            label: l10n.clsDashToLists,
            icon: Icons.format_list_bulleted,
            tone: KubaButtonTone.outline,
            onPressed: onLists,
          ),
        KubaButton(
          label: l10n.clsDashClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
    if (classDashNarrow(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Align(alignment: AlignmentDirectional.centerStart, child: steps),
          links,
        ],
      );
    }
    return Row(
      spacing: AppSpacing.sm,
      children: [
        steps,
        Expanded(child: links),
      ],
    );
  }

  Widget _step(
    BuildContext context,
    IconData icon,
    String tooltip,
    VoidCallback? onPressed,
  ) {
    final side = pointerTarget(context, AppDimensions.clsDashStep);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: Size.square(side),
        minimumSize: Size.square(side),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: AppColors.financeInk,
        disabledForegroundColor: AppColors.borderStrong,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
        side: const BorderSide(color: AppColors.border),
      ),
      icon: Icon(icon, size: AppDimensions.detailMiniIconSize + AppSpacing.xs),
    );
  }
}
