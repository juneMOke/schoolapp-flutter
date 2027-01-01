import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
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
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_hours_field.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_teacher_field.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/async_popin_body.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'enseignant et les heures d'un cours, en un geste. Rend `true` une fois
/// enregistré.
class CourseEditPopin extends StatefulWidget {
  final ClassCoursesCubit cubit;
  final ClassCourse course;

  const CourseEditPopin({super.key, required this.cubit, required this.course});

  @override
  State<CourseEditPopin> createState() => _CourseEditPopinState();
}

class _CourseEditPopinState extends State<CourseEditPopin> {
  late ClassCourse _course = widget.course;
  late String? _teacherId = _course.teacher?.id;
  late int? _hours = _course.hours;
  List<TeacherChoice> _choices = const [];

  /// Change pour relire les enseignants.
  int _reading = 0;
  bool _sending = false;
  String? _done;
  Failure? _failure;

  bool get _changed =>
      _teacherId != _course.teacher?.id || _hours != _course.hours;

  TeacherChoice? get _choice =>
      _choices.where((c) => c.teacher.id == _teacherId).firstOrNull;

  Future<void> _save() async {
    if (_sending || _done != null || !_changed) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final moved = _teacherId != _course.teacher?.id;
    final result = await widget.cubit.assign(
      _course,
      teacherId: _teacherId,
      hours: _hours,
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _sending = false;
      result.fold(_refused, (saved) {
        final teacher = saved.teacher;
        _done = moved && teacher != null
            ? l10n.occGiven(
                saved.branch,
                ClassCourseLabels.teacher(l10n, teacher),
              )
            : l10n.occSaved;
      });
    });
  }

  void _refused(Failure failure) {
    _failure = failure;
    final code = CourseRefusal.of(failure);
    if (code == CourseRefusal.changed) {
      // Repartir des valeurs du serveur : ne pas écraser l'autre geste.
      _course = widget.cubit.state.data?.course(_course.id) ?? _course;
      _teacherId = _course.teacher?.id;
      _hours = _course.hours;
    }
    if (code == CourseRefusal.changed || code == CourseRefusal.teacher) {
      _reading++;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final conflicts = _choice?.conflicts ?? const [];
    final hours = _hours;
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: const ProgrammeTile(
        color: AppColors.terreCuite,
        icon: Icons.edit_outlined,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: widget.cubit.state.data?.name ?? '',
      title: l10n.occEditOne(_course.branch),
      locked: _sending || _done != null,
      unsaved: _changed && _done == null,
      onSubmit: _save,
      overlay: switch (_done) {
        final label? => EtConfirmOverlay(
          label: label,
          onDone: () => Navigator.of(context).pop(true),
        ),
        null => null,
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (_failure case final failure?)
            EteeloNotice.error(ClassCourseLabels.failure(l10n, failure)),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                CourseHoursField(
                  hours: hours,
                  initial: _course.hours,
                  enabled: !_sending,
                  onChanged: (h) => setState(() => _hours = h),
                ),
                if (hours != null &&
                    hours != _course.hours &&
                    hours < _course.placed)
                  _warning(l10n.occWarnPlaced(_course.placed)),
              ],
            ),
          ),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Text(l10n.occWho, style: AppTypography.titleSmall),
                AsyncPopinBody<List<TeacherChoice>>(
                  key: ValueKey(_reading),
                  read: _read,
                  builder: (context, choices) => CourseTeacherField(
                    choices: choices,
                    selectedId: _teacherId,
                    enabled: !_sending,
                    onSelected: (id) => setState(() => _teacherId = id),
                    notice: conflicts.isEmpty
                        ? null
                        : _warning(
                            l10n.occWarnConflict(
                              ClassCourseLabels.teacher(l10n, _choice!.teacher),
                              [
                                for (final s in conflicts)
                                  ClassCourseLabels.session(context, s),
                              ].join(', '),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.cancel,
          tone: KubaButtonTone.outline,
          onPressed: _sending ? null : () => Navigator.of(context).maybePop(),
        ),
        KubaButton(
          label: l10n.occSave,
          icon: Icons.check_rounded,
          busy: _sending,
          onPressed: _changed ? () => unawaited(_save()) : null,
        ),
      ],
    );
  }

  Future<Either<Failure, List<TeacherChoice>>> _read() async {
    final result = await widget.cubit.teachers(_course.id);
    if (mounted) {
      setState(() => _choices = result.getOrElse(() => const []));
    }
    return result;
  }

  static Widget _warning(String text) => Semantics(
    liveRegion: true,
    child: EteeloNotice.tinted(
      message: text,
      icon: Icons.info_outline_rounded,
      ink: AppColors.warningInk,
      background: AppColors.crsTodoSoft,
    ),
  );
}
