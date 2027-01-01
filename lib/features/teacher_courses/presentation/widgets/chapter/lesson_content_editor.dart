import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/course_programme/domain/services/contenu_limits.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/lesson_block_visual.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/lesson_content_draft.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La rédaction d'une leçon, bloc par bloc. Elle s'enregistre sur la tablette
/// après chaque pause, au [LessonContentEditorState.finish], et si l'écran se
/// ferme.
class LessonContentEditor extends StatefulWidget {
  final List<LessonBlock> initial;

  /// Une leçon pas encore rédigée part d'un plan.
  final bool fromPlan;
  final String Function() newId;
  final Future<Failure?> Function(List<LessonBlock> blocks) save;

  const LessonContentEditor({
    super.key,
    required this.initial,
    required this.fromPlan,
    required this.newId,
    required this.save,
  });

  @override
  State<LessonContentEditor> createState() => LessonContentEditorState();
}

class LessonContentEditorState extends State<LessonContentEditor> {
  late final _draft = LessonContentDraft(widget.initial, newId: widget.newId);
  late List<LessonBlock> _saved = widget.initial;
  Timer? _pause;
  bool _failed = false;
  bool _kept = false;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    if (widget.fromPlan && _draft.lines.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      _draft
        ..add(LessonBlockType.title, l10n.crsChPlanSituation)
        ..add(LessonBlockType.situation)
        ..add(LessonBlockType.title, l10n.crsChPlanKnowledge)
        ..add(LessonBlockType.list)
        ..add(LessonBlockType.keyPoint)
        ..add(LessonBlockType.title, l10n.crsChPlanSteps)
        ..add(LessonBlockType.list)
        ..add(LessonBlockType.title, l10n.crsChPlanExercises)
        ..add(LessonBlockType.exercise);
      // Un plan que personne n'a rempli ne s'enregistre pas.
      _saved = _draft.blocks;
    }
    _draft.addListener(_changed);
  }

  @override
  void dispose() {
    _pause?.cancel();
    if (_pending) unawaited(widget.save(_draft.blocks));
    _draft.dispose();
    super.dispose();
  }

  bool get _blocked => _draft.tooHeavy || _draft.itemsTooLong;

  bool get _pending => !_blocked && !listEquals(_draft.blocks, _saved);

  void _changed() {
    _pause?.cancel();
    _pause = Timer(AppMotion.draftAutosaveDebounce, () => unawaited(_save()));
    setState(() {});
  }

  Future<bool> _save() async {
    if (!_pending) return !_blocked;
    final blocks = _draft.blocks;
    final failure = await widget.save(blocks);
    if (failure == null) _saved = blocks;
    if (mounted) {
      setState(() {
        _failed = failure != null;
        _kept = failure == null;
      });
    }
    return failure == null;
  }

  /// Enregistre ce qui reste ; faux, la saisie continue.
  Future<bool> finish() {
    _pause?.cancel();
    return _save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = _draft.lines;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (_failed) EteeloNotice.error(l10n.crsChSaveFailed),
          if (_draft.tooHeavy) EteeloNotice.error(l10n.contenuTooHeavy),
          if (_draft.itemsTooLong)
            EteeloNotice.error(
              l10n.crsChItemTooLong(
                LessonContentDraft.maxItems,
                LessonContentDraft.maxItemLength,
              ),
            ),
          Text(
            [
              _kept && !_pending ? l10n.crsChSaved : l10n.crsChSaving,
              l10n.crsChFractionHint,
            ].join('. '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          for (final (i, line) in lines.indexed)
            _BlockEditor(
              key: ValueKey(line.id),
              line: line,
              onUp: i == 0 ? null : () => _draft.move(line, -1),
              onDown: i == lines.length - 1 ? null : () => _draft.move(line, 1),
              onDelete: () => _draft.remove(line),
            ),
          if (_draft.hasRemoved)
            Row(
              spacing: AppSpacing.sm,
              children: [
                Flexible(
                  child: Text(
                    l10n.crsChBlockRemoved,
                    style: AppTypography.bodyMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: _draft.restore,
                  icon: const Icon(Icons.undo_rounded),
                  label: Text(l10n.crsChPutBack),
                ),
              ],
            ),
          _addBar(l10n),
        ],
      ),
    );
  }

  Widget _addBar(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.sm,
    children: [
      Text(
        _draft.canAdd
            ? l10n.contenuAddBloc
            : l10n.contenuTooManyBlocs(ContenuLimits.maxBlocs),
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final type in LessonBlockType.values)
            OutlinedButton.icon(
              onPressed: _draft.canAdd ? () => _draft.add(type) : null,
              icon: Icon(
                LessonBlockVisual.icon(type),
                size: AppDimensions.agendaActionIcon,
              ),
              label: Text(LessonBlockVisual.label(l10n, type)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
              ),
            ),
        ],
      ),
    ],
  );
}

class _BlockEditor extends StatelessWidget {
  final LessonBlockLine line;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback onDelete;

  const _BlockEditor({
    super.key,
    required this.line,
    required this.onUp,
    required this.onDown,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = line.type;
    final label = LessonBlockVisual.label(l10n, type);
    final title = type == LessonBlockType.title;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: title ? AppColors.crsStat : AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              Icon(
                LessonBlockVisual.icon(type),
                size: AppDimensions.agendaActionIcon,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.blocMoveUp,
                onPressed: onUp,
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
              IconButton(
                tooltip: l10n.blocMoveDown,
                onPressed: onDown,
                icon: const Icon(Icons.arrow_downward_rounded),
              ),
              IconButton(
                tooltip: l10n.blocDelete,
                onPressed: onDelete,
                color: AppColors.error,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          EteeloTextInput(
            controller: line.text,
            label: label,
            hideLabel: true,
            placeholder: LessonBlockVisual.hint(l10n, type),
            keyboardType: title
                ? EteeloTextInputType.text
                : EteeloTextInputType.multiline,
            capitalization: EteeloTextCapitalization.sentence,
            minLines: title ? null : 2,
            maxLines: title ? 1 : 12,
          ),
          if (type == LessonBlockType.exercise)
            EteeloTextInput(
              controller: line.answer,
              label: l10n.crsChAnswerField,
              keyboardType: EteeloTextInputType.multiline,
              capitalization: EteeloTextCapitalization.sentence,
              minLines: 1,
              maxLines: 8,
            ),
        ],
      ),
    );
  }
}
