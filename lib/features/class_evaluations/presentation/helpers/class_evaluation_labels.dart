import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_notation_visuals.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots d'Évaluations d'une classe, les mêmes aux trois niveaux.
abstract final class ClassEvaluationLabels {
  /// Le titre stocké, sinon « Interrogation du 12 juin 2026 ».
  static String title(BuildContext context, EvaluationLine line) {
    final l10n = AppLocalizations.of(context)!;
    return line.title ??
        l10n.evalDerivedName(
          typeEvaluationLabel(l10n, line.type),
          SuiviLabels.date(context, line.date),
        );
  }

  /// « Sur 20 · Poids 1 ».
  static String scale(BuildContext context, EvaluationLine line) {
    final l10n = AppLocalizations.of(context)!;
    return [
      if (line.maxPoints case final max?)
        l10n.crsEvOutOf(SuiviLabels.points(context, max)),
      l10n.crsEvWeight(line.weight),
    ].join(' · ');
  }

  static int daysFrom(DateTime today, DateTime date) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  /// « Moins de 50 %, baisse de 16 points ».
  static String reasons(
    AppLocalizations l10n, {
    required Set<AlertReason> reasons,
    required double? drop,
    required int absences,
  }) {
    final text = [
      if (reasons.contains(AlertReason.below50)) l10n.oevReasonBelow,
      if (reasons.contains(AlertReason.drop))
        l10n.oevReasonDrop(drop?.abs().round() ?? 15),
      if (reasons.contains(AlertReason.absences))
        l10n.oevReasonAbsences(absences),
    ].join(', ');
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  /// « +4 points », « -16 points ».
  static String delta(AppLocalizations l10n, double delta) {
    final points = delta.round();
    return l10n.oevDelta(points > 0 ? '+$points' : '$points', points.abs());
  }

  static String percent(double? value) =>
      value == null ? '—' : formatPercent(value).replaceAll(' ', '\u00a0');
}
