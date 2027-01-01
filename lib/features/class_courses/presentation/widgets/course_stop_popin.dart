import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/domain/repositories/class_courses_repository.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/class_courses/presentation/helpers/class_course_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Arrêter un cours, ou reprendre un cours arrêté : ce que cela change, puis
/// la confirmation. Rend `true` une fois fait.
class CourseStopPopin extends StatefulWidget {
  final ClassCoursesCubit cubit;
  final ClassCourse course;

  const CourseStopPopin({super.key, required this.cubit, required this.course});

  @override
  State<CourseStopPopin> createState() => _CourseStopPopinState();
}

class _CourseStopPopinState extends State<CourseStopPopin> {
  /// Le geste demandé ; il ne change plus, même si le cours se relit.
  late final bool _stopping = !widget.course.stopped;
  late ClassCourse _course = widget.course;
  bool _sending = false;
  bool _done = false;
  Failure? _failure;

  Future<void> _send() async {
    if (_sending || _done) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final result = await widget.cubit.setStopped(_course, stopped: _stopping);
    if (!mounted) return;
    setState(() {
      _sending = false;
      result.fold((failure) {
        if (CourseRefusal.of(failure) == CourseRefusal.changed) {
          _course = widget.cubit.state.data?.course(_course.id) ?? _course;
          // Quelqu'un d'autre vient de faire ce geste.
          _done = _course.stopped == _stopping;
        }
        _failure = _done ? null : failure;
      }, (_) => _done = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = _course.branch;
    return KubaPopin(
      width: AppDimensions.crsGivePopin,
      leading: ProgrammeTile(
        color: _stopping ? AppColors.textMutedAa : AppColors.bleuArdoise,
        icon: _stopping ? Icons.block_rounded : Icons.replay_rounded,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: widget.cubit.state.data?.name ?? '',
      title: _stopping ? l10n.occStopTitle(name) : l10n.occResumeTitle(name),
      locked: _sending || _done,
      onSubmit: _send,
      overlay: _done
          ? EtConfirmOverlay(
              label: _stopping
                  ? l10n.occStoppedDone(name)
                  : l10n.occResumedDone(name),
              onDone: () => Navigator.of(context).pop(true),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (_failure case final failure?)
            EteeloNotice.error(ClassCourseLabels.failure(l10n, failure)),
          if (_stopping)
            EteeloNotice.tinted(
              message: l10n.occStopNotice,
              icon: Icons.info_outline_rounded,
              ink: AppColors.warningInk,
              background: AppColors.crsTodoSoft,
            ),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (final (icon, text) in _effects(l10n)) _effect(icon, text),
              ],
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.cancel,
          tone: KubaButtonTone.outline,
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: _stopping ? l10n.occStopConfirm : l10n.occResumeConfirm,
          icon: _stopping ? Icons.block_rounded : Icons.replay_rounded,
          busy: _sending,
          onPressed: () => unawaited(_send()),
        ),
      ],
    );
  }

  List<(IconData, String)> _effects(AppLocalizations l10n) => _stopping
      ? [
          if (_course.placed > 0)
            (
              Icons.calendar_today_outlined,
              l10n.occStopSessions(_course.placed),
            ),
          if (_course.teacher case final teacher?)
            (
              Icons.person_outline_rounded,
              l10n.occStopTeacher(ClassCourseLabels.teacher(l10n, teacher)),
            ),
          (Icons.grading_rounded, l10n.occStopMarked),
          (Icons.remove_circle_outline_rounded, l10n.occStopUnmarked),
          (Icons.lock_outline_rounded, l10n.occStopSealed),
        ]
      : [
          (Icons.grading_rounded, l10n.occResumeCounts),
          (Icons.calendar_today_outlined, l10n.occResumeSessions),
          (Icons.lock_outline_rounded, l10n.occStopSealed),
        ];

  static Widget _effect(IconData icon, String text) => Row(
    spacing: AppSpacing.md,
    children: [
      Icon(
        icon,
        size: AppDimensions.agendaActionIcon,
        color: AppColors.bleuArdoise,
      ),
      Expanded(child: Text(text, style: AppTypography.bodyMedium)),
    ],
  );
}
