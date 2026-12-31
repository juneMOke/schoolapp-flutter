import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les leçons laissées de côté : celles qui attendent une réponse, puis les
/// autres.
class UntreatedPanel extends StatelessWidget {
  final UntreatedLessons lessons;
  final List<ProgrammeClass> classes;

  /// La leçon dont la réponse est en route.
  final String? busyKey;
  final ProgrammesFlash? flash;

  /// Nuls hors connexion.
  final ValueChanged<UntreatedLesson>? onAccept;
  final ValueChanged<UntreatedLesson>? onRedo;

  const UntreatedPanel({
    super.key,
    required this.lessons,
    required this.classes,
    this.busyKey,
    this.flash,
    required this.onAccept,
    required this.onRedo,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (lessons.waiting.isEmpty && lessons.seen.isEmpty) {
      return ProgrammeEmptyLine(l10n.opgUntreatedNone);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xl,
      children: [
        if (lessons.waiting.isNotEmpty)
          _group(context, l10n.opgWaiting, lessons.waiting),
        if (lessons.seen.isNotEmpty)
          _group(context, l10n.opgSeen, lessons.seen),
      ],
    );
  }

  Widget _group(
    BuildContext context,
    String title,
    List<UntreatedLesson> items,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, lesson) in items.indexed) ...[
              if (i > 0) const Divider(height: 1),
              EtFlash(
                key: ValueKey(lesson.key),
                flashId: (flash?.keys.contains(lesson.key) ?? false)
                    ? flash!.id
                    : null,
                tone: lesson.decision == UntreatedDecision.redo
                    ? EtTone.warn
                    : EtTone.ok,
                playOnMount: true,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _row(context, lesson),
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _row(BuildContext context, UntreatedLesson lesson) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    final index = classes.indexWhere((c) => c.name == lesson.className);
    final lead = SuiviLead(
      tile: CoursClassTile(
        className: lesson.className,
        toneIndex: index < 0 ? 0 : index,
      ),
      title: lesson.lessonTitle,
      subtitle: lesson.chapterRank == null
          ? l10n.opgWhereBare(lesson.subject, lesson.chapterTitle)
          : l10n.opgWhere(
              lesson.subject,
              lesson.chapterRank!,
              lesson.chapterTitle,
            ),
    );
    final when = lesson.markedAt == null
        ? null
        : ProgrammeLabels.day(context, lesson.markedAt!);
    final who = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs / 2,
      children: [
        Text(lesson.reason, style: AppTypography.bodyMedium),
        if (lesson.teacher ?? when case final only?)
          Text(
            lesson.teacher != null && when != null
                ? l10n.opgTeacherOn(lesson.teacher!, when)
                : only,
            style: muted,
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth >=
            MediaQuery.textScalerOf(
              context,
            ).scale(AppDimensions.opgUntreatedRowMin);
        final end = _end(l10n, lesson, wide);
        return wide
            ? Row(
                spacing: AppSpacing.lg,
                children: [
                  Expanded(flex: 5, child: lead),
                  Expanded(flex: 4, child: who),
                  // La même largeur partout : les motifs restent alignés.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.textScalerOf(
                        context,
                      ).scale(AppDimensions.opgUntreatedEnd),
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: end,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [lead, who, end],
              );
      },
    );
  }

  Widget _end(AppLocalizations l10n, UntreatedLesson lesson, bool wide) {
    switch (lesson.decision) {
      case UntreatedDecision.accepted:
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: wide ? 1 : null,
          child: EteeloTonePill(
            icon: Icons.check_rounded,
            label: l10n.opgAccepted,
            ink: AppColors.vertSavane,
            soft: AppColors.crsDoneSoft,
          ),
        );
      case UntreatedDecision.redo:
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: wide ? 1 : null,
          child: EteeloTonePill(
            icon: Icons.replay_rounded,
            label: l10n.opgRedoAsked,
            ink: AppColors.warningInk,
            soft: AppColors.crsTodoSoft,
          ),
        );
      case null:
        KubaButton button(
          String label,
          IconData icon,
          ValueChanged<UntreatedLesson>? act, {
          bool busy = false,
        }) => KubaButton(
          label: label,
          icon: icon,
          tone: KubaButtonTone.outline,
          squared: true,
          dense: true,
          busy: busy,
          quietWhenDisabled: true,
          onPressed: act == null || busyKey != null ? null : () => act(lesson),
        );
        final accept = button(
          l10n.opgAccept,
          Icons.check_rounded,
          onAccept,
          busy: busyKey == lesson.key,
        );
        final redo = button(l10n.opgRedo, Icons.replay_rounded, onRedo);
        return wide
            ? Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [accept, redo],
              )
            : Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [accept, redo],
              );
    }
  }
}
