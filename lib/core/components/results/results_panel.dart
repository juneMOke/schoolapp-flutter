import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_section_head.dart';

/// Un panneau blanc posé sur le fond kuba : en-tête de section (médaillon
/// teinté, titre, phrase d'aide, filet), puis le contenu.
class ResultsPanel extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final Color toneSoft;
  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget child;

  /// Un voile de couleur qui part du haut du panneau (« À traiter » rosé
  /// quand un point est rouge). Sans voile par défaut.
  final Color? wash;

  const ResultsPanel({
    super.key,
    required this.icon,
    required this.tone,
    required this.toneSoft,
    required this.title,
    this.subtitle,
    this.action,
    required this.child,
    this.wash,
  });

  static BoxDecoration decoration({
    double radius = AppDimensions.rtbPanelRadius,
    Color? wash,
  }) => BoxDecoration(
    color: AppColors.surfaceRaised,
    gradient: wash == null
        ? null
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [wash, AppColors.surfaceRaised],
          ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border),
    boxShadow: const [
      BoxShadow(
        color: AppColors.rtbPanelShadow,
        blurRadius: AppDimensions.rtbPanelShadowBlur,
        offset: Offset(0, AppDimensions.rtbPanelShadowY),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _build(constraints.maxWidth < AppBreakpoints.dialogCompactMax),
    );
  }

  Widget _build(bool compact) {
    final head = ExpenseSectionHead(
      icon: icon,
      title: title,
      subtitle: subtitle,
      accent: tone,
      accentSoft: toneSoft,
    );
    return Container(
      decoration: decoration(wash: wash),
      padding: EdgeInsets.fromLTRB(
        compact
            ? AppDimensions.rtbPanelPaddingCompact
            : AppDimensions.rtbPanelPaddingH,
        AppDimensions.rtbPanelPaddingV,
        compact
            ? AppDimensions.rtbPanelPaddingCompact
            : AppDimensions.rtbPanelPaddingH,
        AppDimensions.rtbPanelPaddingH,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (action == null || compact) ...[
            head,
            if (action != null)
              Align(alignment: Alignment.centerLeft, child: action!),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: head),
                const SizedBox(width: AppDimensions.spacingM),
                action!,
              ],
            ),
          const Divider(height: AppDimensions.spacingL),
          DefaultTextStyle.merge(style: AppTextStyles.body, child: child),
        ],
      ),
    );
  }
}
