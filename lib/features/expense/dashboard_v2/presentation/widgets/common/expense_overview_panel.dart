import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un panneau du Tableau de bord : médaillon cerclé, titre, phrase d'aide et
/// un filet qui s'efface vers la droite.
class ExpenseOverviewPanel extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final Color toneSoft;
  final String title;
  final String subtitle;
  final Widget? action;
  final Color? wash;
  final Widget child;

  const ExpenseOverviewPanel({
    super.key,
    required this.icon,
    required this.tone,
    required this.toneSoft,
    required this.title,
    required this.subtitle,
    required this.child,
    this.action,
    this.wash,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < AppBreakpoints.dialogCompactMax;
      final side = compact
          ? AppDimensions.rtbPanelPaddingCompact
          : AppDimensions.rtbPanelPaddingH;
      final action = this.action;
      return Container(
        decoration: ResultsPanel.decoration(wash: wash),
        padding: EdgeInsets.fromLTRB(
          side,
          AppDimensions.rtbPanelPaddingV,
          side,
          AppDimensions.rtbPanelPaddingH,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (action == null || compact) ...[
              _head(),
              if (action != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: action,
                ),
            ] else
              Row(
                children: [
                  Expanded(child: _head()),
                  const SizedBox(width: AppSpacing.md),
                  action,
                ],
              ),
            Container(
              height: 1,
              margin: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.gridGap,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tone.withValues(alpha: 0.4),
                    AppColors.border,
                    tone.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.35, 0.75],
                ),
              ),
            ),
            child,
          ],
        ),
      );
    },
  );

  Widget _head() => Row(
    children: [
      Container(
        width: AppDimensions.depTdbHeadIcon,
        height: AppDimensions.depTdbHeadIcon,
        decoration: BoxDecoration(
          color: Color.alphaBlend(tone.withValues(alpha: 0.06), toneSoft),
          borderRadius: AppRadius.brMd,
          border: Border.all(color: tone.withValues(alpha: 0.25)),
        ),
        child: Icon(icon, size: AppDimensions.depTdbHeadGlyph, color: tone),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTypography.depTdbTitle.copyWith(
                color: AppColors.financeInk,
              ),
            ),
            const SizedBox(height: AppSpacing.xs / 2),
            Text(
              subtitle,
              style: AppTypography.depControl.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
