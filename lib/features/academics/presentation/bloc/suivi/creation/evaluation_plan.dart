import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/create_evaluation_request.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/remise_devoir.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/eval_creation_rules.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/eval_title.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/sujet_draft_controller.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/eval/eval_type_cards.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qui empêche de donner l'épreuve à une classe, ce jour-là.
enum ClassIssue { dateMissing, examTaken, examNone }

/// L'épreuve en préparation : son type, ses classes et leurs dates, son
/// barème, sa période, son programme et son sujet.
class EvaluationPlan extends ChangeNotifier {
  /// Le cours d'où l'assistant est ouvert, puis les mêmes dans les autres
  /// classes du niveau.
  final List<CourseTracking> courses;
  final DateTime today;
  final SujetDraftController sujet;
  final TextEditingController max;
  final TextEditingController poids;

  TypeEvaluation _type = TypeEvaluation.interro;
  CoursePeriod? _period;
  final Map<String, DateTime?> _dates = {};
  final Set<String> _chapters = {};
  bool _touched = false;

  EvaluationPlan({
    required CourseTracking course,
    required Iterable<CourseTracking> all,
    required this.today,
    required String Function() newId,
    CoursePeriod? period,
    this.byDirection = false,
  }) : courses = [course, ...all.where(course.isParallelTo)],
       sujet = SujetDraftController(
         initial: EvaluationSujet(
           cadre: EvaluationCadre(
             dureeMinutes: evalTypeDefaults(
               TypeEvaluation.interro,
             ).dureeMinutes,
             remise: RemiseDevoir.parDefaut,
           ),
         ),
         maxPoints: evalTypeDefaults(TypeEvaluation.interro).max,
         newId: newId,
       ),
       max = TextEditingController(),
       poids = TextEditingController(),
       original = null,
       variante = false {
    _dates[course.coursId] = null;
    final asked = period != null && !period.closed ? period : null;
    if (asked?.isExam ?? false) _type = TypeEvaluation.examen;
    _applyDefaults();
    _period = asked ?? _currentOf(isExam);
    max.addListener(_onMax);
    poids.addListener(_change);
    sujet.addListener(_onSujet);
  }

  /// L'épreuve existe déjà : on la modifie, ou, avec [target], on la donne à
  /// une autre classe.
  EvaluationPlan.from({
    required CourseTracking course,
    required TrackedEvaluation eval,
    required EvaluationSujet sujet,
    required this.today,
    required String Function() newId,
    CourseTracking? target,
    this.variante = false,
    this.byDirection = false,
  }) : courses = [course, ?target],
       original = eval,
       sujet = SujetDraftController(
         initial: sujet,
         maxPoints: eval.maxPoints,
         newId: newId,
       ),
       max = TextEditingController(text: _text(eval.maxPoints)),
       poids = TextEditingController(text: '${eval.poids}') {
    _type = eval.type;
    _dates[course.coursId] = eval.date;
    if (target != null) _dates[target.coursId] = null;
    _period = course.periods
        .where((p) => p.evaluations.any((e) => e.id == eval.id))
        .firstOrNull;
    // Une période clôturée ne reçoit plus rien : la classe suivante passe
    // l'épreuve dans la période en cours.
    if (target != null && (_period?.closed ?? true)) {
      _period = _currentOf(isExam);
    }
    _chapters.addAll(eval.chapitreIds);
    max.addListener(_onMax);
    poids.addListener(_change);
    this.sujet.addListener(_onSujet);
  }

  /// L'évaluation de départ ; nulle à la création.
  final TrackedEvaluation? original;

  /// La direction écrit sur le cours d'un enseignant : jamais un jour passé.
  final bool byDirection;

  /// Le sujet donné ailleurs a changé d'ordre.
  bool variante;

  /// On modifie l'épreuve de ce cours, sans la donner ailleurs.
  bool get isEditing => original != null && courses.length == 1;

  CourseTracking get course => courses.first;
  TypeEvaluation get type => _type;
  bool get isExam => _type == TypeEvaluation.examen;
  bool get isDevoir => _type == TypeEvaluation.devoir;
  CoursePeriod? get period => _period;
  Set<String> get chapters => _chapters;

  /// Une saisie serait perdue en fermant.
  bool get isDirty => _touched || sujet.isDirty;

  double get maxPoints => _number(max.text) ?? 0;
  int get weight => int.tryParse(poids.text.trim()) ?? 0;

  bool isChosen(CourseTracking c) => _dates.containsKey(c.coursId);
  DateTime? dateOf(CourseTracking c) => _dates[c.coursId];
  List<CourseTracking> get chosen => courses.where(isChosen).toList();

  /// Les périodes où poser cette épreuve : les examens, ou les autres.
  List<CoursePeriod> get periods =>
      course.periods.where((p) => p.isExam == isExam).toList();

  bool canBe(TypeEvaluation type) =>
      !_rules(course, type: type).disabledTypes.contains(type) &&
      (type != TypeEvaluation.examen || course.periods.any((p) => p.isExam));

  void setType(TypeEvaluation type) {
    if (type == _type || !canBe(type)) return;
    final wasExam = isExam;
    _type = type;
    _applyDefaults();
    if (wasExam != isExam) _period = _currentOf(isExam);
    _change();
  }

  void toggle(CourseTracking c) {
    if (isChosen(c)) {
      if (_dates.length == 1) return;
      _dates.remove(c.coursId);
    } else {
      _dates[c.coursId] = null;
    }
    _change();
  }

  void setDate(CourseTracking c, DateTime? day) {
    _dates[c.coursId] = day == null
        ? null
        : DateTime.utc(day.year, day.month, day.day);
    _change();
  }

  void setPeriod(CoursePeriod period) {
    if (period.closed) return;
    _period = period;
    _change();
  }

  void setChapters(Set<String> ids) {
    _chapters
      ..clear()
      ..addAll(ids);
    _change();
  }

  List<String> get chapterTitles => [
    for (final c in course.detail.chapitresDisponibles)
      if (_chapters.contains(c.id)) c.titre,
  ];

  ClassIssue? issueOf(CourseTracking c) {
    if (_isUnmoved(c)) return null;
    final rules = _rules(c);
    if (rules.isExamenAbsent || rules.disabledTypes.contains(_type)) {
      return ClassIssue.examNone;
    }
    if (dateOf(c) == null) return ClassIssue.dateMissing;
    return rules.isExamTaken ? ClassIssue.examTaken : null;
  }

  /// L'épreuve garde sa place : elle ne se compte pas contre elle-même.
  bool _isUnmoved(CourseTracking c) {
    final from = original;
    if (from == null ||
        c.coursId != course.coursId ||
        isExam != (from.type == TypeEvaluation.examen)) {
      return false;
    }
    final samePeriod =
        _period?.evaluations.any((e) => e.id == from.id) ?? false;
    return samePeriod &&
        dateOf(c) != null &&
        (isExam || dateOf(c) == from.date);
  }

  /// Le premier jour qu'on peut choisir.
  DateTime get firstDay => byDirection ? today : DateTime(today.year - 1);

  bool get periodReady => _period != null && !_period!.closed;

  bool get testReady =>
      maxPoints > 0 &&
      weight > 0 &&
      periodReady &&
      chosen.every((c) => issueOf(c) == null);

  EvaluationCadre get cadre {
    final c = sujet.cadre;
    return EvaluationCadre(
      dureeMinutes: c.dureeMinutes,
      programme: c.programme,
      consignes: c.consignes,
      remise: isDevoir ? c.remise : null,
    );
  }

  String titleOf(AppLocalizations l10n, CourseTracking c) {
    final kept = _keptTitle(l10n, c);
    if (kept != null) return kept;
    final rules = _rules(c);
    return buildEvalTitle(
      l10n,
      type: _type,
      periode: rules.periode,
      sousPeriodeId: rules.sousPeriodeId,
      periodeCount: rules.periodes.length,
      chapitreTitres: chapterTitles,
    );
  }

  /// Modifiée sans changer de type ni de période, l'épreuve garde son rang ;
  /// seul le chapitre du titre suit.
  String? _keptTitle(AppLocalizations l10n, CourseTracking c) {
    final from = original;
    final titre = from?.titre?.trim() ?? '';
    if (from == null || titre.isEmpty || c.coursId != course.coursId) {
      return null;
    }
    if (_type != from.type ||
        !(_period?.evaluations.any((e) => e.id == from.id) ?? false)) {
      return null;
    }
    if (isExam || setEquals(_chapters, from.chapitreIds.toSet())) return titre;
    final base = titre.split(l10n.evalTitleWithSuffix('', '')).first;
    final titles = chapterTitles;
    return titles.length == 1
        ? fitEvalTitle(l10n.evalTitleWithSuffix(base, titles.single))
        : base;
  }

  /// La fiche à enregistrer, entière.
  EvaluationFiche ficheOf(AppLocalizations l10n) => isExam
      ? EvaluationFiche.examen(
          date: dateOf(course)!,
          poids: weight,
          periodeScolaireId: _period!.id,
          titre: titleOf(l10n, course),
          chapitreIds: _chapters.toList(),
        )
      : EvaluationFiche.journaliere(
          type: _type,
          date: dateOf(course)!,
          poids: weight,
          sousPeriodeId: _period!.id,
          titre: titleOf(l10n, course),
          chapitreIds: _chapters.toList(),
        );

  List<PlannedEvaluation> plan(AppLocalizations l10n, {required bool draft}) =>
      [
        for (final c in chosen)
          (
            coursId: c.coursId,
            request: (source) =>
                _request(l10n, c, draft: draft, source: source),
          ),
      ];

  CreateEvaluationRequest _request(
    AppLocalizations l10n,
    CourseTracking c, {
    required bool draft,
    required String? source,
  }) => isExam
      ? CreateEvaluationRequest.examen(
          date: dateOf(c)!,
          maxPoints: maxPoints,
          periodeScolaireId: _period!.id,
          poids: weight,
          chapitreIds: _chaptersOf(c),
          titre: titleOf(l10n, c),
          cadre: cadre,
          brouillon: draft,
          sourceEvaluationId: source,
          variante: variante,
        )
      : CreateEvaluationRequest.journaliere(
          type: _type,
          date: dateOf(c)!,
          maxPoints: maxPoints,
          sousPeriodeId: _period!.id,
          poids: weight,
          chapitreIds: _chaptersOf(c),
          titre: titleOf(l10n, c),
          cadre: cadre,
          brouillon: draft,
          sourceEvaluationId: source,
          variante: variante,
        );

  /// Un chapitre appartient à son cours : dans une autre classe, celui du même
  /// titre.
  List<String> _chaptersOf(CourseTracking c) {
    if (c.coursId == course.coursId) return _chapters.toList();
    final titles = {for (final t in chapterTitles) _key(t)};
    return [
      for (final o in c.detail.chapitresDisponibles)
        if (titles.contains(_key(o.titre))) o.id,
    ];
  }

  static String _key(String title) =>
      title.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  EvalCreationRules _rules(CourseTracking c, {TypeEvaluation? type}) {
    final period = _period;
    final semester = period == null
        ? null
        : c.semesterOf(period.id, exam: period.isExam);
    return EvalCreationRules(
      detail: c.detail,
      type: type ?? _type,
      periodeId: semester?.id,
      sousPeriodeId: period == null || period.isExam ? null : period.id,
      date: dateOf(c),
    );
  }

  CoursePeriod? _currentOf(bool exam) {
    if (!exam) {
      final current = course.currentOn(today);
      return current == null || current.isExam || current.closed
          ? null
          : current;
    }
    final now = course.currentOn(today);
    final semester = now == null
        ? null
        : course.semesterOf(now.id, exam: now.isExam);
    final open = course.periods.where((p) => p.isExam && !p.closed);
    return open.where((p) => p.id == semester?.id).firstOrNull ??
        open.firstOrNull;
  }

  void _applyDefaults() {
    final defaults = evalTypeDefaults(_type);
    max.text = _text(defaults.max);
    poids.text = '${defaults.poids}';
    sujet
      ..setMax(defaults.max)
      ..setDuree(defaults.dureeMinutes);
  }

  static double? _number(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  static String _text(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  void _onMax() {
    final value = _number(max.text);
    if (value != null && value > 0) sujet.setMax(value);
    notifyListeners();
  }

  /// « Ajuster le maximum » dans le sujet remonte au barème.
  void _onSujet() {
    if (_number(max.text) != null && _number(max.text) != sujet.maxPoints) {
      max.text = _text(sujet.maxPoints);
    }
    notifyListeners();
  }

  void _change() {
    _touched = true;
    notifyListeners();
  }

  @override
  void dispose() {
    max.dispose();
    poids.dispose();
    sujet.dispose();
    super.dispose();
  }
}
