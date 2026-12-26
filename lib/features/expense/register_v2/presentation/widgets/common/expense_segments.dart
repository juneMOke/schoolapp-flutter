import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Des choix sur un rang : la barre dessine 40, chaque choix se touche sur 48.
/// Trop étroit, le rang défile et garde le choix posé en vue.
class ExpenseSegments<T> extends StatefulWidget {
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final String semanticsLabel;

  /// Posée sur le bandeau bleu ; faux : sur un panneau blanc.
  final bool dark;

  /// Trop étroit, les choix passent à la ligne au lieu de défiler.
  final bool wraps;

  const ExpenseSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.semanticsLabel,
    this.dark = true,
    this.wraps = false,
  });

  @override
  State<ExpenseSegments<T>> createState() => _ExpenseSegmentsState<T>();
}

class _ExpenseSegmentsState<T> extends State<ExpenseSegments<T>> {
  final _chosen = GlobalKey();

  /// L'écran tourne ou se resserre : le choix posé reste en vue.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context);
    _reveal();
  }

  @override
  void didUpdateWidget(ExpenseSegments<T> old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _reveal();
  }

  /// Seul le rang défile : la page, elle, ne bouge pas.
  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = _chosen.currentContext;
    final RenderObject? box = target?.findRenderObject();
    if (target == null || box == null) return;
    Scrollable.maybeOf(target)?.position.ensureVisible(box, alignment: 0.5);
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: widget.semanticsLabel,
    child: Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: Container(
              height: widget.wraps
                  ? null
                  : MediaQuery.textScalerOf(
                      context,
                    ).scale(AppDimensions.depSegmentTray),
              decoration: BoxDecoration(
                color: widget.dark
                    ? AppColors.enrollmentBannerTabTray
                    : AppColors.depDayTrack,
                borderRadius: AppRadius.brMd,
                border: Border.all(
                  color: widget.dark
                      ? AppColors.calendarBannerTileBorder
                      : AppColors.border,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.depSegmentPad + 1,
          ),
          child: widget.wraps
              ? Wrap(
                  spacing: AppDimensions.depSegmentPad,
                  children: [
                    for (final entry in widget.options.entries)
                      _segment(context, entry.key, entry.value),
                  ],
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppDimensions.depSegmentPad,
                    children: [
                      for (final entry in widget.options.entries)
                        _segment(context, entry.key, entry.value),
                    ],
                  ),
                ),
        ),
      ],
    ),
  );

  Widget _segment(BuildContext context, T value, String label) {
    final on = value == widget.selected;
    final ink = on
        ? AppColors.bleuProfond
        : widget.dark
        ? AppColors.kubaBannerOnMuted
        : AppColors.textSecondary;
    return Semantics(
      key: on ? _chosen : null,
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: on,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => widget.onSelected(value),
          borderRadius: AppRadius.brSm,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppMotion.fast,
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.depSegment,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: on
                      ? widget.dark
                            ? AppColors.blancCasse
                            : AppColors.surfaceRaised
                      : null,
                  borderRadius: AppRadius.brSm,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    label,
                    style: AppTypography.depControl.copyWith(
                      color: ink,
                      fontWeight: on ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
