import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/services/chapter_order.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un chapitre dans l'ordre à changer : verrouillé s'il est commencé, sinon
/// une poignée et deux flèches.
class OrderRow extends StatelessWidget {
  final ChapterOrder order;
  final ProgrammeChapter chapter;

  /// Son rang dans la liste qui défile, titres de période compris.
  final int line;
  final ValueChanged<ChapterOrder> onMove;

  const OrderRow({
    super.key,
    required this.order,
    required this.chapter,
    required this.line,
    required this.onMove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final programme = order.programme;
    final locked = chapter.started;
    final move = order.touched.contains(chapter.id)
        ? order.moveOf(chapter.id)
        : null;
    final before = move == null
        ? null
        : move.from == move.to
        ? l10n.opgBeforePeriod(
            ProgrammeLabels.period(l10n, programme.period(move.fromPeriodId)),
          )
        : l10n.opgBeforeChapter(move.from);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: locked
            ? AppColors.opgLocked
            : move == null
            ? AppColors.surfaceRaised
            : AppColors.crsNoticeFrom,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brLg,
          side: locked
              ? BorderSide.none
              : BorderSide(
                  color: move == null
                      ? AppColors.border
                      : AppColors.crsNoticeBorder,
                ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: LayoutBuilder(
            builder: (context, box) {
              // Au téléphone, les flèches passent sous le titre.
              final wide =
                  box.maxWidth >=
                  MediaQuery.textScalerOf(
                    context,
                  ).scale(AppDimensions.opgOrderRowMin);
              final arrows = Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [_arrow(l10n, down: false), _arrow(l10n, down: true)],
              );
              return Row(
                children: [
                  if (locked)
                    const SizedBox(
                      width: AppDimensions.opgHandle,
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: AppDimensions.agendaActionIcon,
                        color: AppColors.textMutedAa,
                      ),
                    )
                  else
                    ReorderableDragStartListener(
                      index: line,
                      child: const MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: SizedBox(
                          width: AppDimensions.opgHandle,
                          height: AppDimensions.minTouchTarget,
                          child: Icon(
                            Icons.drag_indicator_rounded,
                            color: AppColors.textMutedAa,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: AppSpacing.sm),
                  ChapterNumber(order.indexOf(chapter.id) + 1, quiet: locked),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs / 2,
                      children: [
                        Text(chapter.title, style: AppTypography.titleSmall),
                        Text(
                          locked
                              ? l10n.opgStartedIn(
                                  ProgrammeLabels.startedIn(
                                    l10n,
                                    programme,
                                    chapter,
                                  ),
                                )
                              : l10n.opgLessons(chapter.lessons.length),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMutedAa,
                          ),
                        ),
                        if (before != null)
                          Text(
                            before,
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.warningInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (!locked && !wide) arrows,
                      ],
                    ),
                  ),
                  if (!locked && wide) arrows,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _arrow(AppLocalizations l10n, {required bool down}) {
    final next = order.step(chapter.id, down: down);
    return IconButton(
      tooltip: down
          ? l10n.opgDownOf(chapter.title)
          : l10n.opgUpOf(chapter.title),
      onPressed: next == null ? null : () => onMove(next),
      icon: Icon(
        down
            ? Icons.keyboard_arrow_down_rounded
            : Icons.keyboard_arrow_up_rounded,
      ),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.bleuProfond,
        backgroundColor: AppColors.surfaceRaised,
        fixedSize: const Size.square(AppDimensions.minTouchTarget),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}
