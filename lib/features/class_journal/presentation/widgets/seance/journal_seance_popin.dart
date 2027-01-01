import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_draft.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_editor.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_foot.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_read.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_start.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_review_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/review/journal_review_parts.dart';

/// La fenêtre d'une séance : la lire, choisir d'où partir, l'écrire. Elle suit
/// la séance ouverte dans [JournalWeekCubit] et se ferme avec elle.
class JournalSeancePopin extends StatefulWidget {
  final bool editable;

  const JournalSeancePopin({super.key, required this.editable});

  @override
  State<JournalSeancePopin> createState() => _JournalSeancePopinState();
}

class _JournalSeancePopinState extends State<JournalSeancePopin>
    with WidgetsBindingObserver {
  late JournalWeekState _state = _cubit.state;
  JournalSeanceDraft? _draft;

  /// L'heure de la version que [_draft] prolonge.
  DateTime? _known;
  bool _pristine = false;
  bool _starting = false;
  bool _startFailed = false;
  bool _forward = true;

  JournalWeekCubit get _cubit => context.read<JournalWeekCubit>();
  List<JournalLine> get _lines => _state.day?.lines ?? const [];
  int get _index =>
      _lines.indexWhere((l) => l.idOn(_state.selected) == _state.seanceId);

  bool get _writing =>
      widget.editable && !_locked && _state.window == JournalWindowMode.write;

  /// Visée au moment de l'ouvrir. Un visa qui descend pendant la saisie ne
  /// l'interrompt pas.
  late bool _locked = _isLocked();

  bool _isLocked() => switch (_state.seance) {
    final line? => context.read<JournalReviewCubit>().state.locks(
      line,
      _state.selected,
    ),
    null => false,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _openDraft();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _draft?.dispose();
    super.dispose();
  }

  /// La tablette mise en veille peut tuer l'application : rien n'attend.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_draft?.flush());
  }

  /// Lue seulement : une séance visée ne se modifie plus.
  bool _canWrite(JournalLine line) =>
      widget.editable &&
      !context.watch<JournalReviewCubit>().state.locks(line, _state.selected);

  /// Une séance déjà écrite s'ouvre tout de suite en saisie ; une vide
  /// demande d'abord d'où partir.
  void _openDraft({JournalFields? fields}) {
    final line = _state.seance;
    if (line == null || !_writing) return;
    if (fields == null && line.isBlank) return;
    final key = line.keyOn(_state.selected);
    final cubit = _cubit;
    _known = line.entry?.clientUpdatedAt;
    _draft = JournalSeanceDraft(
      fields: fields ?? line.entry!.fields,
      chapitreId: fields == null ? line.entry!.chapitreId : null,
      lesson: fields == null ? line.entry!.lesson : null,
      save: (input) async {
        final saved = await cubit.save(
          key,
          fields: input.fields,
          chapitreId: input.chapitreId,
          lesson: input.lesson,
        );
        return saved.fold((_) => false, (entry) {
          _known = entry.clientUpdatedAt;
          return true;
        });
      },
    );
  }

  void _closeDraft() {
    _draft?.dispose();
    _draft = null;
    _pristine = false;
  }

  /// La séance écrite sur un autre appareil arrive fenêtre ouverte : elle
  /// remplace ce qui est affiché, tant que rien n'est en cours de saisie.
  void _adopt() {
    if (_starting || !_writing) return;
    final draft = _draft;
    if (draft == null) return _openDraft();
    final at = _state.seance?.entry?.clientUpdatedAt;
    if (!draft.isSettled || at == null) return;
    if (_known case final known? when !at.isAfter(known)) return;
    _closeDraft();
    _openDraft();
  }

  void _follow(BuildContext context, JournalWeekState next) {
    final seance = next.seance;
    if (seance == null) {
      // Déjà en train de se fermer, elle emporterait la page avec elle ; une
      // question posée par-dessus ne la retient pas.
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      route.isCurrent
          ? Navigator.of(context).pop()
          : Navigator.of(context).removeRoute(route);
      return;
    }
    final moved =
        next.seanceId != _state.seanceId || next.window != _state.window;
    setState(() {
      if (moved) {
        final before = _index;
        _closeDraft();
        _startFailed = false;
        _state = next;
        _locked = _isLocked();
        _forward = _index >= before;
        _openDraft();
      } else {
        _state = next;
        _adopt();
      }
    });
  }

  Future<void> _start(JournalStart start) async {
    final line = _state.seance!;
    final id = _state.seanceId;
    setState(() {
      _starting = true;
      _startFailed = false;
    });
    final (fields, chapitreId, lesson) = await switch (start) {
      JournalStartFree() => Future.value((JournalFields.empty, null, null)),
      JournalStartChapter() => _take(line, line.planned!),
      JournalStartCopy(:final from) => _copy(line, from),
    };
    if (!mounted || _state.seanceId != id) return;
    setState(() {
      _starting = false;
      // Écrite ailleurs pendant la lecture du chapitre : elle s'ouvre telle
      // quelle.
      if (!_state.seance!.isBlank) return _openDraft();
      _startFailed = fields == null;
      if (fields == null) return;
      _pristine = start is JournalStartChapter;
      _openDraft(fields: JournalFields.empty);
      if (start is! JournalStartFree) {
        _draft!.update(
          fields: fields,
          chapitreId: () => chapitreId,
          lesson: () => lesson,
        );
      }
    });
    unawaited(_draft?.flush());
  }

  /// Le chapitre au programme, à la leçon où en est la classe.
  Future<(JournalFields?, String?, JournalLesson?)> _take(
    JournalLine line,
    JournalChapterRef planned,
  ) async {
    final lesson = planned.nextLesson;
    return (
      await _cubit.prefill(line, planned.id, lessonId: lesson?.id),
      planned.id,
      lesson == null ? null : JournalLesson(lesson.id),
    );
  }

  /// La séance de l'autre classe, rattachée au chapitre de même titre dans le
  /// programme de celle-ci, et à la même leçon s'il la contient.
  Future<(JournalFields?, String?, JournalLesson?)> _copy(
    JournalLine line,
    JournalLine from,
  ) async {
    final title = from.chapter?.title;
    final chapters = title == null ? null : await _cubit.chaptersOf(line);
    final id = chapters?.where((c) => c.titre == title).firstOrNull?.id;
    final lesson = from.entry!.lesson;
    return (
      from.entry!.fields.copyWith(observation: ''),
      id,
      _cubit.chapterRef(id)?.lesson(lesson?.id) == null ? null : lesson,
    );
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context)!;
    final line = _state.seance!;
    final sure = await showAppConfirmationDialog(
      context: context,
      title: l10n.crsJnClearDo,
      message: l10n.crsJnClearAsk,
      confirmLabel: l10n.crsJnClearDo,
      cancelLabel: l10n.crsJnKeep,
      isDestructive: true,
    );
    if (!sure || !mounted) return;
    // Ce qui attendait encore part d'abord : le vide a le dernier mot.
    await _draft?.flush();
    if (!mounted) return;
    // La séance vide referme la saisie ([_adopt]) ; un échec la laisse.
    await _cubit.save(
      line.keyOn(_state.selected),
      fields: JournalFields.empty,
      chapitreId: null,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<JournalWeekCubit, JournalWeekState>(
        listener: _follow,
        child: _popin(context),
      );

  Widget _popin(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = _state.seance;
    if (line == null) return const SizedBox.shrink();
    final canWrite = _canWrite(line);
    final remarks = context.watch<JournalReviewCubit>().state.onLine(
      line,
      _state.selected,
    );
    final draft = _draft;
    final course = JournalTexts.course(l10n, line);
    final due = line.isDue(_state.selected, _state.now);
    final range = JournalTexts.range(l10n, line);
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: CoursClassTile(
        className: line.classroomLabel,
        toneIndex: line.classRank,
        size: AppDimensions.crsTileHero,
      ),
      // Sans leçon, le titre dit déjà le cours : le surtitre dit la page.
      overtitle: !_writing
          ? (JournalTexts.lesson(line) == null ? l10n.crsJnTitle : course)
          : draft != null
          ? l10n.crsJnEditTitle
          : due
          ? l10n.crsJnFillTitle
          : l10n.crsJnPrepareTitle,
      title: _writing ? course : JournalTexts.lesson(line) ?? course,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            JournalFillPill(status: line.status),
            if (range != null) CoursHeroMeta(Icons.schedule_rounded, range),
            if (line.room case final room?)
              CoursHeroMeta(Icons.place_outlined, room),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (line.entry?.isRejected ?? false)
            EteeloNotice.error(l10n.crsJnRejected),
          if (_startFailed) EteeloNotice.error(l10n.crsJnFillFailed),
          if (remarks.isNotEmpty) ...[
            KubaPopinCard(
              child: JournalRemarkList(
                key: ValueKey(_state.seanceId),
                remarks: remarks,
                editable: widget.editable,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          EtStepSwitcher(
            stepKey: ValueKey((_state.seanceId, _writing, draft != null)),
            forward: _forward,
            child: !_writing
                ? JournalSeanceRead(
                    line: line,
                    onWrite: canWrite
                        ? () => _cubit.setWindow(JournalWindowMode.write)
                        : null,
                  )
                : draft == null
                ? JournalSeanceStart(
                    line: line,
                    copies: _copies(line),
                    onStart: _starting ? null : (s) => unawaited(_start(s)),
                  )
                : JournalSeanceEditor(
                    key: ObjectKey(draft),
                    draft: draft,
                    pristine: _pristine,
                    chapters: () => _cubit.chaptersOf(line),
                    refOf: _cubit.chapterRef,
                    prefill: (id, lessonId, current) => _cubit.prefill(
                      line,
                      id,
                      lessonId: lessonId,
                      current: current,
                    ),
                  ),
          ),
        ],
      ),
      foot: _foot(l10n, line, draft, canWrite),
    );
  }

  List<JournalLine> _copies(JournalLine line) => [
    for (final other in _lines)
      if (!other.isBlank &&
          other.subjectLabel == line.subjectLabel &&
          other.classroomLabel != line.classroomLabel)
        other,
  ];

  Widget? _foot(
    AppLocalizations l10n,
    JournalLine line,
    JournalSeanceDraft? draft,
    bool canWrite,
  ) {
    if (!_writing) {
      return PopinPager(
        index: _index,
        count: _lines.length,
        onIndex: (i) => _cubit.openSeance(_lines[i].idOn(_state.selected)),
        previousTooltip: l10n.crsJnPrevious,
        nextTooltip: l10n.crsJnNext,
        label: !canWrite
            ? l10n.journalClose
            : !line.isBlank
            ? l10n.crsJnEdit
            : line.isDue(_state.selected, _state.now)
            ? l10n.crsJnFill
            : l10n.crsJnPrepare,
        icon: canWrite ? Icons.edit_outlined : Icons.close_rounded,
        onOpen: canWrite
            ? () => _cubit.setWindow(JournalWindowMode.write)
            : () => Navigator.of(context).pop(),
      );
    }
    if (draft == null) return null;
    final next = _lines
        .skip(_index + 1)
        .where((l) => !l.isFilled && l.isDue(_state.selected, _state.now))
        .firstOrNull;
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) => JournalSeanceFoot(
        missing: _cubit.rule.missing(draft.fields, date: _state.selected),
        saving: _state.saving || draft.isDirty && !_state.saveFailed,
        failed: _state.saveFailed,
        canClear: !draft.fields.isBlank || draft.chapitreId != null,
        onClear: () => unawaited(_clear()),
        next: next == null
            ? null
            : (
                JournalTexts.start(l10n, next),
                () => _cubit.openSeance(
                  next.idOn(_state.selected),
                  window: JournalWindowMode.write,
                ),
              ),
        onDone: () => Navigator.of(context).pop(),
      ),
    );
  }
}
