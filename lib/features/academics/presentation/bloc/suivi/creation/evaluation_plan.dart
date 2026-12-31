import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/create_evaluation_request.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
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
enum ClassIssue { dateMissing, dayFull, examTaken, examNone }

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
       poids = TextEditingController() {
    _dates[course.coursId] = null;
    final asked = period != null && !period.closed ? period : null;
    if (asked?.isExam ?? false) _type = TypeEvaluation.examen;
    _applyDefaults();
    _period = asked ?? _currentOf(isExam);
    max.addListener(_onMax);
    poids.addListener(_change);
    sujet.addListener(_onSujet);
  }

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
    final rules = _rules(c);
    if (rules.isExamenAbsent || rules.disabledTypes.contains(_type)) {
      return ClassIssue.examNone;
    }
    if (dateOf(c) == null) return ClassIssue.dateMissing;
    if (!rules.isPlafondReached) return null;
    return isExam ? ClassIssue.examTaken : ClassIssue.dayFull;
  }

  bool get testReady =>
      maxPoints > 0 &&
      weight > 0 &&
      _period != null &&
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
