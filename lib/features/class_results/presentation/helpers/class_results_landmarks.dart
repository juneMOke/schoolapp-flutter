import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

/// Un élève à regarder, et le chiffre qui le désigne.
typedef ClassResultsLandmark = ({ClassResultsStudent student, double value});

/// Les trois repères (R6), choisis parmi les chiffres du serveur ; à
/// égalité, le premier du classement l'emporte.
class ClassResultsLandmarks {
  final ClassResultsLandmark? rise;
  final ClassResultsLandmark? drop;

  /// Le mieux placé des élèves sous le seuil.
  final ClassResultsLandmark? near;

  const ClassResultsLandmarks({this.rise, this.drop, this.near});

  factory ClassResultsLandmarks.of(ClassResults page) {
    ClassResultsLandmark? rise;
    ClassResultsLandmark? drop;
    ClassResultsLandmark? near;
    for (final s in page.classes) {
      final delta = s.evolution?.deltaPts;
      if (delta != null && delta > 0 && (rise == null || delta > rise.value)) {
        rise = (student: s, value: delta);
      }
      if (delta != null && delta < 0 && (drop == null || delta < drop.value)) {
        drop = (student: s, value: delta);
      }
      final pct = s.pourcentage;
      if (pct != null &&
          pct < page.entete.seuil &&
          (near == null || pct > near.value)) {
        near = (student: s, value: pct);
      }
    }
    return ClassResultsLandmarks(rise: rise, drop: drop, near: near);
  }
}
