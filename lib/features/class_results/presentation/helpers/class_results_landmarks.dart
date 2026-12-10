import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

/// Un repère élève (meilleure / plus basse moyenne, plus forte progression
/// ou baisse) ou cours (le mieux réussi, le plus faible).
class ClassResultsLandmark {
  final ClassResultsStudent? student;
  final ClassResultsCourse? course;
  final double value;

  const ClassResultsLandmark.student(this.student, this.value) : course = null;

  const ClassResultsLandmark.course(this.course, this.value) : student = null;
}

/// Les repères (C15), choisis parmi les chiffres du serveur — le premier
/// rencontré dans l'ordre du serveur l'emporte en cas d'égalité.
class ClassResultsLandmarks {
  final ClassResultsLandmark? best;
  final ClassResultsLandmark? lowest;
  final ClassResultsLandmark? rise;
  final ClassResultsLandmark? drop;
  final ClassResultsLandmark? bestCourse;
  final ClassResultsLandmark? weakestCourse;

  const ClassResultsLandmarks({
    this.best,
    this.lowest,
    this.rise,
    this.drop,
    this.bestCourse,
    this.weakestCourse,
  });

  bool get isEmpty =>
      best == null &&
      lowest == null &&
      rise == null &&
      drop == null &&
      bestCourse == null &&
      weakestCourse == null;

  factory ClassResultsLandmarks.of(ClassResults page) {
    ClassResultsLandmark? pick(
      Iterable<(ClassResultsStudent, double)> values,
      bool Function(double candidate, double current) better,
    ) {
      ClassResultsLandmark? found;
      for (final (student, value) in values) {
        if (found == null || better(value, found.value)) {
          found = ClassResultsLandmark.student(student, value);
        }
      }
      return found;
    }

    final ranked = [
      for (final s in page.classes)
        if (s.pourcentage != null) (s, s.pourcentage!),
    ];
    final deltas = [
      for (final s in page.classes)
        if (s.evolution?.deltaPts != null) (s, s.evolution!.deltaPts!),
    ];
    final rise = pick(deltas, (a, b) => a > b);
    final drop = pick(deltas, (a, b) => a < b);

    ClassResultsLandmark? course(bool Function(double a, double b) better) {
      ClassResultsLandmark? found;
      for (final c in page.cours) {
        final value = c.moyenneClasse;
        if (value == null) continue;
        if (found == null || better(value, found.value)) {
          found = ClassResultsLandmark.course(c, value);
        }
      }
      return found;
    }

    return ClassResultsLandmarks(
      best: pick(ranked, (a, b) => a > b),
      lowest: ranked.length < 2 ? null : pick(ranked, (a, b) => a < b),
      // Une progression doit progresser, une baisse baisser.
      rise: rise != null && rise.value > 0 ? rise : null,
      drop: drop != null && drop.value < 0 ? drop : null,
      bestCourse: course((a, b) => a > b),
      weakestCourse: page.cours.length < 2 ? null : course((a, b) => a < b),
    );
  }
}
