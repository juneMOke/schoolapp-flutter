import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le titre d'une section (« À venir 1 », « Archives 3 ») : le compteur, un
/// filet qui s'efface, et « Afficher ⌄ / Masquer ⌃ » si elle se replie.
class CalendarsSectionTitle extends StatelessWidget {
  final String title;
  final int count;
  final bool expanded;

  /// `null` : la section ne se replie pas.
  final VoidCallback? onToggle;

  const CalendarsSectionTitle({
    super.key,
    required this.title,
    required this.count,
    this.expanded = true,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _row(box.maxWidth));

  /// Le filet prend ce qui reste ; un très gros texte se tronque plutôt que
  /// de déborder.
  Widget _row(double width) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: onToggle == null
          ? AppSpacing.xxl
          : AppDimensions.minTouchTarget,
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        _capped(
          width,
          Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.agdCalStrong.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
          ),
        ),
        Container(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.agdCalCount,
            minHeight: AppDimensions.agdCalCount,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
          decoration: const BoxDecoration(
            color: AppColors.agdCalCount,
            borderRadius: AppRadius.brPill,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              '$count',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.bleuArdoise,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const Expanded(
          child: SizedBox(
            height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.agdCalSectionRule,
                    AppColors.agdCalSectionRuleEnd,
                  ],
                ),
              ),
            ),
          ),
        ),
        if (onToggle case final toggle?)
          _capped(
            width,
            _Toggle(title: title, expanded: expanded, onPressed: toggle),
          ),
      ],
    ),
  );

  Widget _capped(double width, Widget child) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: width * AppDimensions.agdCalSectionPart,
    ),
    child: child,
  );
}

class _Toggle extends StatelessWidget {
  final String title;
  final bool expanded;
  final VoidCallback onPressed;

  const _Toggle({
    required this.title,
    required this.expanded,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      expanded: expanded,
      hint: title,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.bleuArdoise,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          textStyle: AppTypography.agdCalStrong,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Flexible(
              child: Text(
                expanded ? l10n.schoolCalendarHide : l10n.schoolCalendarShow,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: etDuration(context, AppMotion.chevronTurn),
              curve: AppMotion.outCurve,
              child: const Icon(
                Icons.expand_more_rounded,
                size: AppDimensions.detailMiniIconSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La grille des cartes : autant de colonnes de 300 dp au moins que la
/// largeur en tient.
class CalendarsGrid extends StatelessWidget {
  final List<Widget> children;

  const CalendarsGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppSpacing.md;
      final columns =
          ((constraints.maxWidth + gap) / (AppDimensions.agdCalCardMin + gap))
              .floor()
              .clamp(1, 1 << 10);
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
