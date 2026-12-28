import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots de la page, écrits une fois.
extension DistributionLabels on AppLocalizations {
  String clsRepStatus(BoardLevel level) => switch (level.distribution) {
    LevelDistribution.noClass => clsRepStatusNoClass,
    LevelDistribution.single =>
      level.unplaced.isEmpty ? clsRepStatusSingle : clsRepStatusNewcomers,
    LevelDistribution.toDistribute => clsRepStatusToDistribute,
    LevelDistribution.newcomers => clsRepStatusNewcomers,
    LevelDistribution.balanced => clsRepStatusBalanced,
    LevelDistribution.uneven => clsRepStatusUneven(level.gap),
  };

  /// Toutes les options du secondaire tiennent sous « Humanités ».
  String clsRepCycle(CycleFamily family, String name) =>
      family == CycleFamily.humanites ? clsRepHumanities : name;

  /// « 14 F · 13 G », et « · 1 autre » s'il y en a.
  String clsRepLoad(ClassLoad load) => [
    clsRepGirlsShort(load.girls),
    clsRepBoysShort(load.boys),
    if (load.others > 0) clsRepOthersShort(load.others),
  ].join(' · ');

  String clsRepSplit(ClassLoad load) => [
    clsRepSplitSemantics(load.girls, load.boys),
    if (load.others > 0) clsRepOthersShort(load.others),
  ].join(', ');

  String clsRepGender(ClassGender gender) => switch (gender) {
    ClassGender.female => clsRepGenderGirl,
    ClassGender.male => clsRepGenderBoy,
    ClassGender.other => clsRepGenderOther,
  };

  String clsRepRefusal(MovementRefusal refusal) => switch (refusal) {
    MovementRefusal.tooMany => clsRepRefusedTooMany,
    MovementRefusal.notReversible => clsRepRefusedNotReversible,
    MovementRefusal.tooLate => clsRepRefusedTooLate,
    MovementRefusal.movedSince => clsRepRefusedMovedSince,
    MovementRefusal.nothingToMove => clsRepRefusedNothingToMove,
  };

  String clsRepFailure(Failure failure) => switch (failure) {
    AuthFailure() || InvalidCredentialsFailure() => clsRepNoSession,
    _ => clsRepWriteFailed,
  };
}

extension BoardStudentName on BoardStudent {
  String get family =>
      PersonNameFormat.family(lastName: lastName, surname: surname);

  String get given => PersonNameFormat.given(firstName);

  String get fullName => PersonNameFormat.full(
    lastName: lastName,
    surname: surname,
    firstName: firstName,
  );

  bool matches(String query) {
    final words = query.trim().split(RegExp(r'\s+'));
    final name = '$lastName $surname $firstName';
    return words.every((w) => SearchNormalizationHelper.contains(name, w));
  }
}

/// L'écart d'une classe à une répartition égale : « +4 », « −3 » ; `null` à
/// moins d'un élève.
String? deviationLabel(int value, int total, int classes) {
  if (classes < 2) return null;
  final gap = value - total / classes;
  if (gap.abs() < 1) return null;
  // À mi-chemin on arrondit vers le haut : +3,5 → +4, −3,5 → −3.
  final rounded = (gap + 0.5).floor();
  return rounded > 0 ? '+$rounded' : '−${-rounded}';
}

/// « 28 déc. · 02:05 », à l'heure de l'appareil.
String movementMoment(BuildContext context, DateTime instant) {
  final words = MaterialLocalizations.of(context);
  final local = instant.toLocal();
  final time = words.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: true,
  );
  return '${words.formatShortMonthDay(local)} · $time';
}
