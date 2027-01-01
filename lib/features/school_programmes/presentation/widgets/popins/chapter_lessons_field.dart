import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/fields/numbered_line_row.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une leçon en cours de saisie ; [source] nulle, une leçon neuve.
class LessonField {
  final ProgrammeLesson? source;
  final TextEditingController title;
  final focus = FocusNode();

  LessonField([this.source])
    : title = TextEditingController(text: source?.title);

  void dispose() {
    title.dispose();
    focus.dispose();
  }
}

/// Les leçons d'un chapitre : une par ligne pour un chapitre neuf, l'une après
/// l'autre pour un chapitre à modifier.
class ChapterLessonsField extends StatelessWidget {
  /// Le texte d'un chapitre neuf ; nul, on modifie [lessons].
  final TextEditingController? lines;
  final List<LessonField> lessons;
  final String? error;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback onAdd;
  final ValueChanged<LessonField> onRemove;

  const ChapterLessonsField({
    super.key,
    required this.lines,
    required this.lessons,
    required this.error,
    required this.enabled,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = this.error;
    if (lines case final lines?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          CreationCardTitle(l10n.opgItsLessons),
          EteeloTextInput(
            controller: lines,
            label: l10n.opgLessonsField,
            placeholder: l10n.opgLessonsHint,
            required: true,
            minLines: 5,
            maxLines: 12,
            enabled: enabled,
            capitalization: EteeloTextCapitalization.sentence,
            errorText: error,
            onChanged: (_) => onChanged(),
          ),
        ],
      );
    }
    final anyUsed = lessons.any((l) => l.source?.used ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        CreationCardTitle(
          l10n.opgItsLessons,
          hint: anyUsed ? l10n.opgLessonKept : null,
        ),
        for (final (i, field) in lessons.indexed)
          NumberedLineRow(
            key: ObjectKey(field),
            number: i + 1,
            controller: field.title,
            focusNode: field.focus,
            label: l10n.opgLessonNumber(i + 1),
            removeTooltip: l10n.opgLessonRemove,
            onRemove: !enabled || (field.source?.used ?? false)
                ? null
                : () => onRemove(field),
            onChanged: (_) => onChanged(),
          ),
        if (error != null) CreationIssue(error),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: KubaButton(
            label: l10n.opgLessonAdd,
            icon: Icons.add_rounded,
            tone: KubaButtonTone.outline,
            dense: true,
            onPressed: enabled ? onAdd : null,
          ),
        ),
      ],
    );
  }
}
