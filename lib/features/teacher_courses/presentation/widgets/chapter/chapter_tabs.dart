import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois parties d'un chapitre, sur le bandeau : la pastille blanche
/// glisse de l'une à l'autre ; les flèches du clavier aussi.
class ChapterTabs extends StatefulWidget {
  final ChapterPart part;
  final ValueChanged<ChapterPart> onPart;

  const ChapterTabs({super.key, required this.part, required this.onPart});

  @override
  State<ChapterTabs> createState() => _ChapterTabsState();
}

class _ChapterTabsState extends State<ChapterTabs> {
  final _nodes = [for (final _ in ChapterPart.values) FocusNode()];

  ChapterPart get part => widget.part;

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _step(int by) {
    final next = part.index + by;
    if (next >= 0 && next < ChapterPart.values.length) {
      _pick(ChapterPart.values[next]);
    }
  }

  /// Les flèches partent de l'onglet qu'on vient de choisir.
  void _pick(ChapterPart next) {
    _nodes[next.index].requestFocus();
    if (next != part) widget.onPart(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const values = ChapterPart.values;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, box) {
        final short = box.maxWidth < AppBreakpoints.dataTableCardsMax * scale;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: short
                  ? double.infinity
                  : values.length * AppDimensions.crsChTab * scale,
            ),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: l10n.crsChParts,
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                      _step(-1),
                  const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                      _step(1),
                },
                child: Material(
                  color: AppColors.opgOnBannerTrack,
                  borderRadius: AppRadius.brLg,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AnimatedAlign(
                            duration: etDuration(context, AppMotion.layout),
                            curve: AppMotion.glide,
                            alignment: AlignmentDirectional(
                              part.index - 1.0,
                              0,
                            ),
                            child: FractionallySizedBox(
                              widthFactor: 1 / values.length,
                              heightFactor: 1,
                              child: const DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.kubaBannerOn,
                                  borderRadius: AppRadius.brMd,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (final p in values)
                              Expanded(child: _tab(l10n, p, short: short)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tab(AppLocalizations l10n, ChapterPart p, {required bool short}) {
    final selected = p == part;
    final label = switch (p) {
      ChapterPart.lessons => l10n.crsChPartLessons,
      ChapterPart.tracking =>
        short ? l10n.crsChPartTrackingShort : l10n.crsChPartTracking,
      ChapterPart.preparation => l10n.crsChPartPreparation,
    };
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        focusNode: _nodes[p.index],
        onTap: () => _pick(p),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.crsChTabHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: selected
                        ? AppColors.bleuProfond
                        : AppColors.kubaBannerOn,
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
