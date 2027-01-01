import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/helpers/class_course_labels.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_teacher_avatar.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Qui enseigne le cours : les mieux placés d'abord, puis tous, avec une
/// recherche.
class CourseTeacherField extends StatefulWidget {
  final List<TeacherChoice> choices;

  /// Nul : « Choisir plus tard ».
  final String? selectedId;
  final bool enabled;
  final ValueChanged<String?> onSelected;

  /// Sous l'enseignant choisi, pour rester à l'écran : ses conflits.
  final Widget? notice;

  const CourseTeacherField({
    super.key,
    required this.choices,
    required this.selectedId,
    required this.onSelected,
    this.enabled = true,
    this.notice,
  });

  @override
  State<CourseTeacherField> createState() => _CourseTeacherFieldState();
}

class _CourseTeacherFieldState extends State<CourseTeacherField> {
  static const _suggested = 3;

  final _search = TextEditingController();
  late final String? _initialId = widget.selectedId;
  bool _all = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Repliée, la liste montre aussi le titulaire et l'enseignant choisi.
  List<TeacherChoice> get _shown {
    if (_all) {
      return [
        for (final c in widget.choices)
          if (SearchNormalizationHelper.containsAllWords([
            c.teacher.name,
            ...c.subjects,
          ], _search.text))
            c,
      ];
    }
    return [
      for (final (i, c) in widget.choices.indexed)
        if (i < _suggested ||
            c.teacher.id == widget.selectedId ||
            c.teacher.id == _initialId)
          c,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = _shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (_all)
          EteeloSearchField(
            controller: _search,
            hint: l10n.occSearchTeacher,
            clearLabel: l10n.occSearchClear,
            onChanged: (_) => setState(() {}),
          ),
        for (final c in shown) ...[
          _ChoiceRow(
            leading: CourseTeacherAvatar(
              c.teacher,
              size: AppDimensions.crsTile,
            ),
            title: ClassCourseLabels.teacher(l10n, c.teacher),
            subtitle: c.subjects.isEmpty
                ? l10n.occNewTeacher
                : l10n.occTeacherSubjects(
                    _subjects(l10n, c.subjects),
                    c.teacher.load,
                  ),
            selected: c.teacher.id == widget.selectedId,
            onTap: widget.enabled
                ? () => widget.onSelected(c.teacher.id)
                : null,
          ),
          if (c.teacher.id == widget.selectedId) ?widget.notice,
        ],
        if (shown.isEmpty && _all) ProgrammeEmptyLine(l10n.occNoMatch),
        _ChoiceRow(
          title: l10n.occLater,
          selected: widget.selectedId == null,
          onTap: widget.enabled ? () => widget.onSelected(null) : null,
        ),
        if (!_all && shown.length < widget.choices.length)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: KubaButton(
              label: l10n.occSeeTeachers(widget.choices.length),
              icon: Icons.expand_more_rounded,
              tone: KubaButtonTone.outline,
              dense: true,
              onPressed: () => setState(() => _all = true),
            ),
          ),
      ],
    );
  }

  /// Au primaire, un enseignant a trente matières.
  static String _subjects(AppLocalizations l10n, List<String> all) {
    const shown = 2;
    final text = all.take(shown).join(', ');
    return all.length > shown
        ? l10n.tjnSubjectsMore(text, all.length - shown)
        : text;
  }
}

class _ChoiceRow extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  const _ChoiceRow({
    this.leading,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? AppColors.bleuArdoiseSoft : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(
            color: selected ? AppColors.bleuArdoise : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  ?leading,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: AppTypography.titleSmall),
                        if (subtitle case final subtitle?)
                          Text(
                            subtitle,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMutedAa,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected
                        ? AppColors.bleuArdoise
                        : AppColors.textMutedAa,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
