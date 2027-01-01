import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/schedule/domain/teacher/teacher_class.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Vue professeur » : la direction choisit de qui elle regarde l'emploi du
/// temps. Le premier choix est le sien. Posé sur le bandeau sombre.
class TeacherPicker extends StatelessWidget {
  final List<TimetableTeacher> teachers;
  final TimetableTeacher? selected;
  final ValueChanged<String?> onSelected;

  const TeacherPicker({
    super.key,
    required this.teachers,
    required this.selected,
    required this.onSelected,
  });

  static const _mine = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teacher = selected;
    return Row(
      spacing: AppSpacing.md,
      children: [
        if (teacher != null)
          PersonAvatar(
            // « NOM Postnom Prénom » : les deux premiers mots, comme la liste.
            firstName: teacher.name.split(' ').skip(1).join(' '),
            lastName: teacher.name.split(' ').first,
            personId: teacher.id,
            size: AvatarSize.lg,
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              ExcludeSemantics(
                child: Text(
                  l10n.crsTtTeacherView,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ),
              EteeloSelectInput<String>(
                label: l10n.crsTtTeacherView,
                hideLabel: true,
                value: teacher?.id ?? _mine,
                items: [
                  EteeloSelectItem(value: _mine, label: l10n.scheduleTitle),
                  for (final t in teachers)
                    EteeloSelectItem(
                      value: t.id,
                      label: t.name,
                      subtitle: t.subjects.isEmpty
                          ? null
                          : t.subjects.join(', '),
                    ),
                ],
                onChanged: (id) => onSelected(id == _mine ? null : id),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
