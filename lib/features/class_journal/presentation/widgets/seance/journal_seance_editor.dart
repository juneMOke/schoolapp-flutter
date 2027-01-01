import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_field.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_draft.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_suggestions.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/presentation/helpers/chapitre_statut_visual.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';

/// La saisie d'une séance : la leçon, puis l'évaluation et l'observation.
///
/// Changer de chapitre recopie le nouveau tant que rien n'a été retouché ;
/// sinon « Reprendre du chapitre » le propose, sans rien écraser.
class JournalSeanceEditor extends StatefulWidget {
  final JournalSeanceDraft draft;

  /// Les champs viennent d'un remplissage automatique : ils se remplacent.
  final bool pristine;
  final Future<List<Chapitre>> Function() chapters;
  final Future<JournalFields?> Function(
    String chapitreId,
    String? lessonId,
    JournalFields current,
  )
  prefill;

  /// Un chapitre et ses leçons, tels que « Mes cours » les montre.
  final JournalChapterRef? Function(String? chapitreId) refOf;

  const JournalSeanceEditor({
    super.key,
    required this.draft,
    required this.pristine,
    required this.chapters,
    required this.prefill,
    required this.refOf,
  });

  @override
  State<JournalSeanceEditor> createState() => _JournalSeanceEditorState();
}

class _JournalSeanceEditorState extends State<JournalSeanceEditor> {
  static const _free = '';

  late final Map<JournalField, TextEditingController> _texts = {
    for (final f in JournalField.values)
      f: TextEditingController(text: f.valueOf(_draft.fields)),
  };
  late JournalFields? _pristine = widget.pristine ? _draft.fields : null;
  List<Chapitre>? _chapters;
  bool _canTake = false;

  JournalSeanceDraft get _draft => widget.draft;

  @override
  void initState() {
    super.initState();
    unawaited(
      widget.chapters().then((chapters) {
        if (mounted) setState(() => _chapters = chapters);
      }),
    );
  }

  @override
  void dispose() {
    for (final c in _texts.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _write(JournalField field, String value) =>
      _draft.update(fields: field.write(_draft.fields, value));

  void _add(JournalField field, String suggestion) {
    final text = JournalSuggestions.add(_texts[field]!.text, suggestion);
    if (text.length > JournalFields.maxLength) return;
    _texts[field]!.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _write(field, text);
  }

  Future<void> _choose(String? value) async {
    final id = value == null || value == _free ? null : value;
    if (id == _draft.chapitreId) return;
    final untouched = _draft.fields.isBlank || _draft.fields == _pristine;
    _draft.update(
      chapitreId: () => id,
      lesson: () => switch (widget.refOf(id)?.nextLesson) {
        final next? => JournalLesson(next.id),
        null => null,
      },
    );
    await _offer(untouched);
  }

  Future<void> _chooseLesson(String? value) async {
    final id = value == null || value == _free ? null : value;
    if (id == _draft.lesson?.id) return;
    final untouched = _draft.fields.isBlank || _draft.fields == _pristine;
    _draft.update(lesson: () => id == null ? null : JournalLesson(id));
    await _offer(untouched);
  }

  /// Recopie le choix sur une saisie jamais retouchée ; sinon le propose.
  Future<void> _offer(bool untouched) async {
    final chosen = _draft.chapitreId != null;
    setState(() => _canTake = chosen && !untouched);
    if (chosen && untouched) await _take();
  }

  Future<void> _take() async {
    final id = _draft.chapitreId;
    if (id == null) return;
    final lessonId = _draft.lesson?.id;
    final before = _draft.fields;
    final fields = await widget.prefill(id, lessonId, before);
    if (!mounted ||
        fields == null ||
        _draft.chapitreId != id ||
        _draft.lesson?.id != lessonId) {
      return;
    }
    // Quelques lettres tapées pendant la lecture ne se perdent pas.
    if (_draft.fields != before) return setState(() => _canTake = true);
    for (final MapEntry(:key, :value) in _texts.entries) {
      value.text = key.valueOf(fields);
    }
    _pristine = fields;
    _draft.update(fields: fields);
    setState(() => _canTake = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _card(l10n.crsJnLessonCard, [
          _chapter(l10n),
          _pair(
            _field(l10n, JournalField.objectif, required: true),
            _field(l10n, JournalField.contenu, required: true),
          ),
          _field(l10n, JournalField.cb),
          _pair(
            _field(l10n, JournalField.strategie),
            _field(l10n, JournalField.ressources),
          ),
        ]),
        _card(l10n.crsJnEvalCard, [
          _pair(
            _field(l10n, JournalField.evaluation),
            _field(l10n, JournalField.observation),
          ),
        ]),
      ],
    );
  }

  static Widget _card(String title, List<Widget> children) => KubaPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppTypography.serifTitle.copyWith(
              fontSize: AppDimensions.crsJnGoalText,
            ),
          ),
        ),
        ...children,
      ],
    ),
  );

  static Widget _pair(Widget a, Widget b) => LayoutBuilder(
    builder: (context, box) =>
        box.maxWidth < AppDimensions.journalFieldMinWidth * 2
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [a, b],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(child: a),
              Expanded(child: b),
            ],
          ),
  );

  Widget _chapter(AppLocalizations l10n) {
    final id = _draft.chapitreId;
    final chapters = _chapters ?? const <Chapitre>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        EteeloSelectInput<String>(
          label: l10n.journalChapterLabel,
          value: _chapters == null ? null : id ?? _free,
          enabled: _chapters != null,
          items: [
            EteeloSelectItem(value: _free, label: l10n.crsJnFreeChapter),
            if (id != null && !chapters.any((c) => c.id == id))
              EteeloSelectItem(
                value: id,
                label: l10n.journalChapterUnavailable,
              ),
            for (final (i, c) in chapters.indexed)
              EteeloSelectItem(
                value: c.id,
                label: switch (widget.refOf(c.id)) {
                  final ref? when ref.lessons.isNotEmpty =>
                    l10n.crsJnChapterTitle(ref.number, ref.title),
                  _ => l10n.journalChapterOption(
                    i + 1,
                    c.titre,
                    ChapitreStatutVisual.label(l10n, c.statut),
                  ),
                },
              ),
          ],
          onChanged: (v) => unawaited(_choose(v)),
        ),
        ..._lesson(l10n),
        if (_canTake)
          KubaButton(
            label: l10n.journalChapterApply,
            icon: Icons.auto_awesome_outlined,
            tone: KubaButtonTone.outline,
            squared: true,
            dense: true,
            onPressed: () => unawaited(_take()),
          ),
      ],
    );
  }

  /// La leçon du chapitre, et si la séance l'a terminée.
  List<Widget> _lesson(AppLocalizations l10n) {
    final lessons = widget.refOf(_draft.chapitreId)?.lessons ?? const [];
    final chosen = _draft.lesson;
    if (lessons.isEmpty && chosen == null) return const [];
    return [
      EteeloSelectInput<String>(
        key: ValueKey(('lesson', _draft.chapitreId)),
        label: l10n.crsJnLessonField,
        value: chosen?.id ?? _free,
        items: [
          EteeloSelectItem(value: _free, label: l10n.crsJnNoLesson),
          if (chosen != null && !lessons.any((l) => l.id == chosen.id))
            EteeloSelectItem(value: chosen.id, label: l10n.crsJnLessonGone),
          for (final (i, l) in lessons.indexed)
            EteeloSelectItem(
              value: l.id,
              label: l10n.crsJnChapterTitle(i + 1, l.title),
            ),
        ],
        onChanged: (v) => unawaited(_chooseLesson(v)),
      ),
      if (chosen != null)
        CheckboxListTile(
          value: chosen.done,
          onChanged: (v) => setState(
            () => _draft.update(
              lesson: () => JournalLesson(chosen.id, done: v ?? false),
            ),
          ),
          title: Text(
            l10n.crsJnLessonDoneHere,
            style: AppTypography.bodyMedium,
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: AppColors.vertSavane,
        ),
    ];
  }

  Widget _field(
    AppLocalizations l10n,
    JournalField field, {
    bool required = false,
  }) {
    final (label, hint) = switch (field) {
      JournalField.objectif => (l10n.crsJnObjective, null),
      JournalField.contenu => (l10n.crsJnContent, null),
      JournalField.cb => (l10n.crsJnCb, null),
      JournalField.strategie => (l10n.crsJnStrategy, l10n.crsJnAskStrategy),
      JournalField.ressources => (l10n.crsJnResources, l10n.crsJnAskResources),
      JournalField.evaluation => (
        l10n.crsJnEvaluation,
        l10n.crsJnAskEvaluation,
      ),
      JournalField.observation => (
        l10n.crsJnObservation,
        l10n.crsJnAskObservation,
      ),
    };
    final suggestions = JournalSuggestions.of(l10n, field);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        EteeloTextInput(
          controller: _texts[field]!,
          label: label,
          placeholder: hint,
          required: required,
          minLines: 1,
          maxLines: 6,
          keyboardType: EteeloTextInputType.multiline,
          inputFormatters: [
            LengthLimitingTextInputFormatter(JournalFields.maxLength),
          ],
          onChanged: (v) => _write(field, v),
        ),
        if (suggestions.isNotEmpty)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in suggestions)
                ActionChip(
                  avatar: const Icon(Icons.add_rounded),
                  label: Text(s),
                  onPressed: () => _add(field, s),
                  backgroundColor: AppColors.surfaceRaised,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: AppTypography.bodySmall,
                ),
            ],
          ),
      ],
    );
  }
}
