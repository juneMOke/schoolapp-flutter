import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_note.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/common/programme_sync_pill.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Mes notes (2) » ; sans rien, le titre seul.
String chapterCounted(String title, int count) =>
    count == 0 ? title : '$title ($count)';

/// « Mes notes » : datées, la plus récente en tête ; la direction ne les voit
/// pas.
class ChapterNotes extends StatefulWidget {
  final List<ChapitreNote> notes;

  /// Nuls : le compte lit seulement.
  final Future<Failure?> Function(String text)? onAdd;
  final ValueChanged<String>? onDelete;

  const ChapterNotes({
    super.key,
    required this.notes,
    required this.onAdd,
    required this.onDelete,
  });

  @override
  State<ChapterNotes> createState() => _ChapterNotesState();
}

class _ChapterNotesState extends State<ChapterNotes> {
  final _text = TextEditingController();
  bool _writing = false;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Un échec garde le texte saisi.
  Future<void> _add() async {
    final text = _text.text.trim();
    final add = widget.onAdd;
    if (text.isEmpty || _busy || add == null) return;
    setState(() => _busy = true);
    final failure = await add(text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (failure != null) return;
      _text.clear();
      _writing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notes = widget.notes;
    return ResultsPanel(
      icon: Icons.sticky_note_2_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.crsJnSoft,
      title: chapterCounted(l10n.crsChNotes, notes.length),
      subtitle: l10n.crsChNotesHint,
      action: widget.onAdd == null || _writing
          ? null
          : KubaButton(
              label: l10n.opgAdd,
              icon: Icons.add_rounded,
              tone: KubaButtonTone.outline,
              squared: true,
              onPressed: () => setState(() => _writing = true),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (_writing) ...[
            EteeloTextInput(
              controller: _text,
              label: l10n.chapitreNoteAdd,
              hideLabel: true,
              placeholder: l10n.chapitreNoteHint,
              autofocus: true,
              enabled: !_busy,
              keyboardType: EteeloTextInputType.multiline,
              capitalization: EteeloTextCapitalization.sentence,
              minLines: 3,
              maxLines: 8,
              onChanged: (_) => setState(() {}),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                KubaButton(
                  label: l10n.cancel,
                  tone: KubaButtonTone.outline,
                  onPressed: _busy
                      ? null
                      : () => setState(() => _writing = false),
                ),
                KubaButton(
                  label: l10n.opgSave,
                  icon: Icons.check_rounded,
                  busy: _busy,
                  onPressed: _text.text.trim().isEmpty
                      ? null
                      : () => unawaited(_add()),
                ),
              ],
            ),
          ],
          if (notes.isEmpty && !_writing)
            ProgrammeEmptyLine(l10n.chapitreNotesEmpty),
          for (final (i, n) in notes.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _note(l10n, n),
          ],
        ],
      ),
    );
  }

  Widget _note(AppLocalizations l10n, ChapitreNote note) {
    final day = SchoolTime.wallClock(note.ecriteLe);
    return Row(
      key: ValueKey(note.id),
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${TimetableDates.day(context, day)} ${day.year}',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  ProgrammeSyncPill(state: note.syncState),
                ],
              ),
              Text(note.texte, style: AppTypography.bodyMedium),
            ],
          ),
        ),
        if (widget.onDelete case final delete?)
          IconButton(
            tooltip: l10n.chapitreNoteDelete,
            onPressed: () => delete(note.id),
            color: AppColors.error,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    );
  }
}
