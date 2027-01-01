import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_objectif.dart';
import 'package:school_app_flutter/features/course_programme/presentation/helpers/chapitre_form_model.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/form/chapitre_objectifs_field.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/form/chapitre_strategies_field.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/ressources/ressources_editor.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_period_field.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un chapitre de l'enseignant, pour toutes ses classes du niveau. Rend le
/// chapitre enregistré sur la tablette, réseau ou pas.
class TeacherChapterFormPopin extends StatefulWidget {
  final TeacherCourse course;

  /// Un chapitre refusé, à corriger ; nul : un chapitre neuf.
  final TeacherChapterDraft? draft;

  /// Le chapitre qu'on prépare ; nul, un chapitre neuf ou refusé.
  final OpenChapter? open;

  /// Nul : le chapitre ne se supprime pas.
  final VoidCallback? onDelete;
  final DateTime today;
  final String Function() newId;
  final Future<Either<Failure, SavedChapter>> Function(
    TeacherChapterDraft draft,
  )
  save;

  const TeacherChapterFormPopin({
    super.key,
    required this.course,
    this.draft,
    this.open,
    this.onDelete,
    required this.today,
    required this.newId,
    required this.save,
  });

  /// « Préparer » : tout le chapitre s'il est à l'enseignant, sinon ses
  /// objectifs et ce qui sert à la classe.
  factory TeacherChapterFormPopin.prepare(
    OpenChapter open, {
    Key? key,
    VoidCallback? onDelete,
    required DateTime today,
    required String Function() newId,
    required Future<Either<Failure, SavedChapter>> Function(
      TeacherChapterDraft draft,
    )
    save,
  }) => TeacherChapterFormPopin(
    key: key,
    course: open.course,
    open: open,
    onDelete: onDelete,
    draft: TeacherChapterDraft(
      id: open.chapter.id,
      branchId: open.chapter.branchId,
      title: open.chapter.title,
      periodId: open.chapter.periodId,
      lessons: [for (final l in open.chapter.lessons) l.title],
      goals: [for (final g in open.sheet.goals) g.text],
      strategies: open.sheet.strategies,
    ),
    today: today,
    newId: newId,
    save: save,
  );

  /// La borne du serveur.
  static const int goalMax = 500;

  @override
  State<TeacherChapterFormPopin> createState() =>
      _TeacherChapterFormPopinState();
}

class _TeacherChapterFormPopinState extends State<TeacherChapterFormPopin> {
  ProgrammeDetail get _programme => widget.course.programme;

  /// Un chapitre de l'école : l'enseignant n'y change ni le titre, ni les
  /// leçons, ni la période.
  bool get _ofSchool => !(widget.open?.mine ?? true);

  late final _model = ChapitreFormModel(
    coursId: '',
    newId: widget.newId,
    base: switch (widget.draft) {
      final d? => Chapitre(
        id: d.id ?? '',
        coursId: '',
        ordre: 0,
        titre: d.title,
        strategies: d.strategies,
        ressources: widget.open?.sheet.resources ?? const [],
        objectifs: [
          for (final g in d.goals)
            ChapitreObjectif(id: widget.newId(), texte: g),
        ],
      ),
      null => null,
    },
  );
  late final _lines = TextEditingController(
    text: widget.draft?.lessons.join('\n'),
  );
  late String? _branchId =
      widget.draft?.branchId ??
      (_programme.branches.length == 1 ? _programme.branches.single.id : null);

  /// Une période que l'école a retirée n'est plus choisie.
  late String? _periodId = widget.draft == null
      ? _firstPeriod?.id
      : _programme.period(widget.draft!.periodId)?.id;
  late final String _initial = _signature;

  /// Les erreurs se montrent à partir du premier envoi.
  bool _tried = false;
  bool _busy = false;
  bool _failed = false;
  SavedChapter? _saved;

  @override
  void initState() {
    super.initState();
    _initial;
  }

  @override
  void dispose() {
    _model.dispose();
    _lines.dispose();
    super.dispose();
  }

  /// La période en cours, sinon la première encore ouverte.
  ProgrammePeriod? get _firstPeriod {
    final open = _programme.periods.where((p) => !p.closed);
    return open.where((p) => p.isCurrentOn(widget.today)).firstOrNull ??
        open.firstOrNull;
  }

  List<String> get _lessons => [
    for (final line in _lines.text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  List<String> get _goals => [
    for (final line in _model.objectifs)
      if (line.controller.text.trim().isNotEmpty) line.controller.text.trim(),
  ];

  /// Ce qui serait perdu en fermant.
  String get _signature => [
    _model.titre.text.trim(),
    _lessons,
    _goals,
    _model.strategies,
    _model.strategyDraft.text.trim(),
    _model.addedRessources.length,
    _model.keptRessources.length,
    if (widget.draft != null) ...[_branchId, _periodId],
  ].join('|');

  String? _titleError(AppLocalizations l10n) {
    final title = _model.titre.text.trim().toLowerCase();
    if (title.isEmpty) return l10n.opgErrTitle;
    return _programme.chapters.any(
          (c) =>
              c.id != widget.draft?.id &&
              c.branchId == _branchId &&
              c.title.trim().toLowerCase() == title,
        )
        ? l10n.opgErrDuplicate
        : null;
  }

  /// Un chapitre peut naître sans leçon.
  String? _lessonsError(AppLocalizations l10n) {
    if (_lessons.length > ProgrammeLimits.lessons) {
      return l10n.opgErrLessonsMany(ProgrammeLimits.lessons);
    }
    if (_lessons.any((l) => l.length > ProgrammeLimits.title)) {
      return l10n.opgErrLessonLong(ProgrammeLimits.title);
    }
    return _usedLessonMissing ? l10n.opgErrLessonUsed : null;
  }

  /// Une leçon vue par une classe, ou rédigée, ne se retire pas.
  bool get _usedLessonMissing {
    final open = widget.open;
    if (open == null) return false;
    final kept = _lessons.toSet();
    return open.chapter.lessons.any(
      (l) =>
          (l.used || open.sheet.contents.containsKey(l.id)) &&
          !kept.contains(l.title.trim()),
    );
  }

  bool get _goalTooLong =>
      _goals.any((g) => g.length > TeacherChapterFormPopin.goalMax);

  bool get _periodMissing => _periodId == null && _programme.periods.isNotEmpty;

  List<String> get _removedResources {
    final kept = {for (final r in _model.keptRessources) r.id};
    return [
      for (final r in widget.open?.sheet.resources ?? const [])
        if (!kept.contains(r.id)) r.id as String,
    ];
  }

  Future<void> _save() async {
    if (_busy || _saved != null) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _model.addCustomStrategy();
      _tried = true;
      _failed = false;
    });
    final branch = _branchId;
    if (_goalTooLong ||
        branch == null ||
        !_ofSchool &&
            (_titleError(l10n) != null ||
                _lessonsError(l10n) != null ||
                _periodMissing)) {
      return;
    }
    setState(() => _busy = true);
    final result = await widget.save(
      TeacherChapterDraft(
        id: widget.draft?.id,
        branchId: branch,
        title: _model.titre.text.trim(),
        periodId: _periodId,
        lessons: _lessons,
        goals: _goals,
        strategies: [..._model.strategies],
        resources: [..._model.addedRessources],
        removedResources: _removedResources,
      ),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      result.fold((_) => _failed = true, (saved) => _saved = saved);
    });
  }

  void _changed([Object? _]) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final saved = _saved;
    final neuf = widget.draft == null;
    final open = widget.open;
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: ProgrammeTile(
        color: open == null ? AppColors.terreCuite : AppColors.info,
        size: AppDimensions.crsTileHero,
        text: open == null ? null : '${_programme.numberOf(open.chapter)}',
        icon: neuf ? Icons.add_rounded : Icons.edit_outlined,
      ),
      overtitle: '${_programme.summary.subject}, ${_programme.levelName}',
      title: open != null
          ? l10n.crsChPrepareTitle
          : neuf
          ? l10n.opgNewChapter
          : l10n.opgEditChapter,
      locked: _busy || saved != null,
      unsaved: saved == null && _signature != _initial,
      onSubmit: () => unawaited(_save()),
      overlay: saved == null
          ? null
          : EtConfirmOverlay(
              label: neuf ? l10n.opgChapterAdded : l10n.opgChapterSaved,
              onDone: () => Navigator.of(context).pop(saved),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (_failed) EteeloNotice.error(l10n.mcrSaveFailed),
          KubaPopinCard(child: _ofSchool ? _official(l10n) : _identity(l10n)),
          if (!_ofSchool) KubaPopinCard(child: _planning(l10n)),
          KubaPopinCard(child: _forClass(l10n)),
          if (widget.onDelete case final delete?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _busy
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        delete();
                      },
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.crsChDelete),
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
          label: neuf
              ? l10n.mcrCreate
              : open == null
              ? l10n.mcrResend
              : l10n.opgSave,
          icon: Icons.check_rounded,
          busy: _busy,
          onPressed: () => unawaited(_save()),
        ),
      ],
    );
  }

  /// Un chapitre de l'école : son titre se lit, ses objectifs s'écrivent.
  Widget _official(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      CreationCardTitle(l10n.opgTheChapter),
      Text(widget.open!.chapter.title, style: AppTypography.titleSmall),
      Text(
        l10n.crsChOfficialNote(
          ProgrammeLabels.period(
            l10n,
            _programme.period(widget.open!.chapter.periodId),
          ),
        ),
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      ..._goalFields(l10n),
    ],
  );

  List<Widget> _goalFields(AppLocalizations l10n) => [
    ChapitreObjectifsField(model: _model, onChanged: _changed),
    if (_tried && _goalTooLong)
      CreationIssue(l10n.mcrGoalTooLong(TeacherChapterFormPopin.goalMax)),
  ];

  Widget _identity(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      CreationCardTitle(
        l10n.opgTheChapter,
        hint: ProgrammeLabels.classes(l10n, _programme.classes),
      ),
      EteeloTextInput(
        controller: _model.titre,
        inputFormatters: [
          LengthLimitingTextInputFormatter(ProgrammeLimits.title),
        ],
        label: l10n.opgFieldTitle,
        placeholder: l10n.opgFieldTitleHint,
        required: true,
        autofocus: widget.draft == null,
        enabled: !_busy,
        capitalization: EteeloTextCapitalization.sentence,
        errorText: _tried ? _titleError(l10n) : null,
        onChanged: _changed,
      ),
      if (_programme.branches.length > 1)
        EteeloSelectInput<String>(
          label: l10n.opgFieldBranch,
          required: true,
          // Les classes d'un chapitre suivent sa branche.
          enabled: !_busy && widget.open == null,
          items: [
            for (final b in _programme.branches)
              EteeloSelectItem(value: b.id, label: b.name),
          ],
          value: _branchId,
          errorText: _tried && _branchId == null ? l10n.opgErrBranch : null,
          onChanged: (id) => setState(() => _branchId = id),
        ),
      ..._goalFields(l10n),
    ],
  );

  Widget _planning(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      CreationCardTitle(l10n.mcrTheLessons),
      EteeloTextInput(
        controller: _lines,
        label: l10n.opgLessonsField,
        placeholder: l10n.opgLessonsHint,
        minLines: 4,
        maxLines: 12,
        enabled: !_busy,
        capitalization: EteeloTextCapitalization.sentence,
        errorText: _tried ? _lessonsError(l10n) : null,
        onChanged: _changed,
      ),
      if (_programme.periods.isNotEmpty)
        ChapterPeriodField(
          programme: _programme,
          chapter: _programme.chapter(widget.draft?.id),
          today: widget.today,
          value: _periodId,
          keepsOrder: false,
          error: _tried && _periodMissing ? l10n.opgErrPeriod : null,
          onChanged: _busy ? null : (id) => setState(() => _periodId = id),
        ),
    ],
  );

  Widget _forClass(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      CreationCardTitle(l10n.mcrForClass),
      ChapitreStrategiesField(model: _model, onChanged: _changed),
      RessourcesEditor(model: _model, newId: widget.newId, onChanged: _changed),
    ],
  );
}
