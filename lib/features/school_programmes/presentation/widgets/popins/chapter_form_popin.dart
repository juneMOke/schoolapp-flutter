import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_refusal.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_lessons_field.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_period_field.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/programme_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un chapitre neuf ou à modifier : son titre, sa période, ses leçons.
class ChapterFormPopin extends StatefulWidget {
  final ProgrammeDetail programme;

  /// Nul : un chapitre neuf.
  final ProgrammeChapter? chapter;
  final DateTime today;
  final ChapterGestures gestures;

  const ChapterFormPopin({
    super.key,
    required this.programme,
    this.chapter,
    required this.today,
    required this.gestures,
  });

  @override
  State<ChapterFormPopin> createState() => _ChapterFormPopinState();
}

class _ChapterFormPopinState extends State<ChapterFormPopin> {
  ProgrammeDetail get _programme => widget.programme;
  ProgrammeChapter? get _chapter => widget.chapter;

  late final _title = TextEditingController(text: _chapter?.title);

  /// Un chapitre neuf : une leçon par ligne.
  final _lines = TextEditingController();
  late final List<LessonField> _lessons = [
    for (final l in _chapter?.lessons ?? const <ProgrammeLesson>[])
      LessonField(l),
  ];
  late String? _branchId =
      _chapter?.branchId ??
      (_programme.branches.length == 1 ? _programme.branches.single.id : null);
  late String? _periodId = widget.chapter == null
      ? _firstPeriod?.id
      : widget.chapter!.periodId;

  /// Les erreurs se montrent à partir du premier envoi.
  bool _tried = false;
  bool _busy = false;
  bool _deleted = false;
  GestureResult? _result;

  @override
  void dispose() {
    _title.dispose();
    _lines.dispose();
    for (final l in _lessons) {
      l.dispose();
    }
    super.dispose();
  }

  /// La période en cours, sinon la première qu'on peut encore choisir.
  ProgrammePeriod? get _firstPeriod {
    final open = [
      for (final p in _programme.periods)
        if (ChapterPeriodField.isOpen(_programme, _chapter, p)) p,
    ];
    return open.where((p) => p.isCurrentOn(widget.today)).firstOrNull ??
        open.firstOrNull;
  }

  List<({String? id, String title, String? goal, String? code})> get _draft =>
      _chapter == null
      ? [
          for (final line in _lines.text.split('\n'))
            if (line.trim().isNotEmpty)
              (id: null, title: line.trim(), goal: null, code: null),
        ]
      : [
          for (final l in _lessons)
            if (l.title.text.trim().isNotEmpty)
              (
                id: l.source?.id,
                title: l.title.text.trim(),
                goal: l.source?.goal,
                code: l.source?.code,
              ),
        ];

  /// Une leçon déjà vue dont on a effacé le titre partirait sans le dire.
  bool get _erasedUsed => _lessons.any(
    (l) => (l.source?.used ?? false) && l.title.text.trim().isEmpty,
  );

  bool get _dirty {
    final chapter = _chapter;
    if (chapter == null) {
      return _title.text.trim().isNotEmpty || _lines.text.trim().isNotEmpty;
    }
    final draft = _draft;
    return _title.text.trim() != chapter.title ||
        _branchId != chapter.branchId ||
        _periodId != chapter.periodId ||
        draft.length != chapter.lessons.length ||
        Iterable<int>.generate(draft.length).any(
          (i) =>
              draft[i].id != chapter.lessons[i].id ||
              draft[i].title != chapter.lessons[i].title,
        );
  }

  bool get _duplicate {
    final title = _title.text.trim().toLowerCase();
    return _programme.chapters.any(
      (c) =>
          c.id != _chapter?.id &&
          c.branchId == _branchId &&
          c.title.trim().toLowerCase() == title,
    );
  }

  /// Un chapitre de la v1 a pu naître sans période : il se corrige sans.
  bool get _periodMissing => _chapter == null && _periodId == null;

  String? _titleError(AppLocalizations l10n) {
    if (_title.text.trim().isEmpty) return l10n.opgErrTitle;
    return _duplicate ? l10n.opgErrDuplicate : null;
  }

  String? _lessonsError(AppLocalizations l10n) {
    final draft = _draft;
    if (draft.isEmpty) return l10n.opgErrLessons;
    if (_erasedUsed) return l10n.opgLessonKept;
    if (draft.length > ProgrammeLimits.lessons) {
      return l10n.opgErrLessonsMany(ProgrammeLimits.lessons);
    }
    return draft.any((l) => l.title.length > ProgrammeLimits.title)
        ? l10n.opgErrLessonLong(ProgrammeLimits.title)
        : null;
  }

  Future<void> _run(
    Future<GestureResult> Function() gesture, {
    bool deleting = false,
  }) async {
    setState(() {
      _busy = true;
      _deleted = deleting;
      _result = null;
    });
    final result = await gesture();
    if (!mounted) return;
    if (result is GestureOutdated) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _busy = false;
      _result = result;
    });
  }

  void _save() {
    if (_busy || _result is GestureDone) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _tried = true);
    final branch = _branchId;
    if (_titleError(l10n) != null ||
        _lessonsError(l10n) != null ||
        branch == null ||
        _periodMissing) {
      return;
    }
    unawaited(
      _run(
        () => widget.gestures.save(_programme, _chapter?.id, (
          branchId: branch,
          title: _title.text.trim(),
          periodId: _periodId,
          lessons: _draft,
        )),
      ),
    );
  }

  Future<void> _delete(ProgrammeChapter chapter) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showAppConfirmationDialog(
      context: context,
      title: l10n.opgDeleteAsk(chapter.title),
      message: l10n.opgDeleteHint,
      confirmLabel: l10n.opgDelete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!sure || !mounted) return;
    await _run(
      () => widget.gestures.delete(_programme, chapter.id),
      deleting: true,
    );
  }

  void _addLesson() {
    final field = LessonField();
    setState(() => _lessons.add(field));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) field.focus.requestFocus();
    });
  }

  void _removeLesson(LessonField field) {
    setState(() => _lessons.remove(field));
    // Son champ est encore à l'écran jusqu'à la fin de l'image.
    WidgetsBinding.instance.addPostFrameCallback((_) => field.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chapter = _chapter;
    final result = _result;
    final done = result is GestureDone;
    return KubaPopin(
      width: AppDimensions.crsPopin,
      overtitle: '${_programme.summary.subject}, ${_programme.levelName}',
      title: chapter == null ? l10n.opgNewChapter : l10n.opgEditChapter,
      locked: _busy || done,
      unsaved: _dirty && !done,
      onSubmit: _save,
      overlay: done
          ? EtConfirmOverlay(
              label: _deleted
                  ? l10n.opgChapterDeleted
                  : chapter == null
                  ? l10n.opgChapterAdded
                  : l10n.opgChapterSaved,
              tone: _deleted ? EtTone.danger : EtTone.ok,
              onDone: () => Navigator.of(context).pop(result),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (result is GestureFailed)
            EteeloNotice.error(
              // En supprimant, une leçon qui sert retient tout le chapitre.
              _deleted &&
                      ProgrammeRefusal.of(result.failure) ==
                          ProgrammeRefusal.lessonInUse
                  ? l10n.opgErrChapterUsed
                  : ProgrammeLabels.failure(l10n, result.failure),
            ),
          KubaPopinCard(child: _identity(l10n)),
          KubaPopinCard(
            child: ChapterLessonsField(
              lines: _chapter == null ? _lines : null,
              lessons: _lessons,
              error: _tried ? _lessonsError(l10n) : null,
              enabled: !_busy,
              onChanged: () => setState(() {}),
              onAdd: _addLesson,
              onRemove: _removeLesson,
            ),
          ),
          Text(
            l10n.opgFormNote(ProgrammeLabels.classes(l10n, _programme.classes)),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          // Commencé, il ne se retire plus.
          if (chapter != null && !chapter.started)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _busy || done ? null : () => _delete(chapter),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.opgDeleteChapter),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                ),
              ),
            ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.cancel,
          tone: KubaButtonTone.outline,
          onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
        ),
        KubaButton(
          label: chapter == null ? l10n.opgAdd : l10n.opgSave,
          icon: Icons.check_rounded,
          busy: _busy,
          onPressed: _save,
        ),
      ],
    );
  }

  Widget _identity(AppLocalizations l10n) {
    final chapter = _chapter;
    final locked = chapter?.started ?? false;
    final refused = switch (_result) {
      GestureFailed(:final failure) => ProgrammeRefusal.of(failure),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        CreationCardTitle(l10n.opgTheChapter),
        EteeloTextInput(
          controller: _title,
          inputFormatters: [
            LengthLimitingTextInputFormatter(ProgrammeLimits.title),
          ],
          label: l10n.opgFieldTitle,
          placeholder: l10n.opgFieldTitleHint,
          required: true,
          autofocus: chapter == null,
          enabled: !_busy,
          capitalization: EteeloTextCapitalization.sentence,
          errorText: _tried
              ? _titleError(l10n) ??
                    (refused == ProgrammeRefusal.chapterDuplicate
                        ? l10n.opgErrDuplicate
                        : null)
              : null,
          onChanged: (_) => setState(() {}),
        ),
        if (_programme.branches.length > 1)
          EteeloSelectInput<String>(
            label: l10n.opgFieldBranch,
            required: true,
            enabled: !_busy,
            readOnly: locked,
            items: [
              for (final b in _programme.branches)
                EteeloSelectItem(value: b.id, label: b.name),
            ],
            value: _branchId,
            errorText: _tried && _branchId == null ? l10n.opgErrBranch : null,
            onChanged: (id) => setState(() => _branchId = id),
          ),
        ChapterPeriodField(
          programme: _programme,
          chapter: chapter,
          today: widget.today,
          value: _periodId,
          error: _tried && _periodMissing ? l10n.opgErrPeriod : null,
          onChanged: _busy ? null : (id) => setState(() => _periodId = id),
        ),
      ],
    );
  }
}
