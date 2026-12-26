import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';

/// Un bloc de la page agent : un bandeau à la teinte de sa section — filet,
/// médaillon, titre — puis son contenu.
class StaffFormBlock extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final StaffStepStyle style;
  final List<Widget> children;

  const StaffFormBlock({
    super.key,
    required this.title,
    required this.icon,
    required this.style,
    required this.children,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax;
    final side = compact ? AppSpacing.lg : AppDimensions.staffBlockPadding;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        boxShadow: AppElevation.shadowRaised,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brCard,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(
                title: title,
                subtitle: subtitle,
                icon: icon,
                style: style,
                side: side,
              ),
              Padding(
                padding: EdgeInsets.all(side),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final StaffStepStyle style;
  final double side;

  const _Heading({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.style,
    required this.side,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [style.soft, AppColors.staffBlockHeaderEnd],
      ),
      border: const Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: AppDimensions.staffBlockStripe,
          child: ColoredBox(color: style.color),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: side,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.staffBlockIcon,
                height: AppDimensions.staffBlockIcon,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [style.color, style.color.withValues(alpha: 0.86)],
                  ),
                  borderRadius: AppRadius.brMd,
                  boxShadow: AppElevation.shadowCard,
                ),
                child: Icon(icon, size: 20, color: AppColors.textOnDark),
              ),
              const SizedBox(width: AppSpacing.gridGap),
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title, style: AppTypography.titleSmall),
                      ),
                      if (subtitle case final subtitle?)
                        Text(
                          subtitle,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Une grille de champs : [columns] colonnes tant que chaque champ garde une
/// largeur lisible, une seule sur un téléphone.
class StaffFieldGrid extends StatelessWidget {
  final int columns;
  final List<Widget> children;

  const StaffFieldGrid({
    super.key,
    required this.columns,
    required this.children,
  });

  static const double _gap = AppSpacing.gridGap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.maxWidth;
      final minField = MediaQuery.textScalerOf(
        context,
      ).scale(AppDimensions.staffFieldMinWidth);
      final count = available < AppBreakpoints.formGridTwoColMin
          ? 1
          : ((available + _gap) / (minField + _gap)).floor().clamp(1, columns);
      final cell = (available - _gap * (count - 1)) / count;
      return Wrap(
        spacing: _gap,
        runSpacing: AppSpacing.md,
        children: [
          for (final child in children)
            SizedBox(
              width: switch (child) {
                StaffFieldSpan(:final span) =>
                  cell * span.clamp(1, count) +
                      _gap * (span.clamp(1, count) - 1),
                _ => cell,
              },
              child: child,
            ),
        ],
      );
    },
  );
}

/// Un champ qui occupe plusieurs colonnes d'une [StaffFieldGrid].
class StaffFieldSpan extends StatelessWidget {
  final int span;
  final Widget child;

  const StaffFieldSpan({super.key, required this.span, required this.child});

  @override
  Widget build(BuildContext context) => child;
}
