import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';

/// Une couleur d'ÉTAT : l'encre, le lavis où elle se lit, l'aplat des jauges.
class SchoolTone {
  final Color ink;
  final Color soft;
  final Color fill;

  const SchoolTone(this.ink, this.soft, this.fill);

  static const good = SchoolTone(
    AppColors.rtbUpInk,
    AppColors.gestureOkSoft,
    AppColors.rtbGood,
  );
  static const watch = SchoolTone(
    AppColors.warningInk,
    AppColors.gestureWarnSoft,
    AppColors.warning,
  );
  static const alert = SchoolTone(
    AppColors.finCollectLateInk,
    AppColors.gestureDangerSoft,
    AppColors.error,
  );
  static const neutral = SchoolTone(
    AppColors.bleuProfond,
    AppColors.gestureNeutralSoft,
    AppColors.gestureNeutral,
  );

  static SchoolTone ofLevel(FigureLevel? level) => switch (level) {
    FigureLevel.good => good,
    FigureLevel.watch => watch,
    FigureLevel.alert => alert,
    null => neutral,
  };

  static const todo = SchoolTone(
    AppColors.bleuArdoise,
    AppColors.bleuArdoiseSoft,
    AppColors.schoolLakeStart,
  );

  static SchoolTone ofSeverity(IssueSeverity severity) => switch (severity) {
    IssueSeverity.urgent => alert,
    IssueSeverity.important => watch,
    IssueSeverity.todo => todo,
  };

  static SchoolTone ofState(SchoolState state) => switch (state) {
    SchoolState.active => good,
    SchoolState.watch => watch,
    SchoolState.stopped => alert,
  };

  /// Vert sans aucun point, rouge dès qu'un seul est urgent, ocre sinon.
  static SchoolTone ofIssues(List<SchoolIssue> issues) => issues.isEmpty
      ? good
      : issues.any((i) => i.severity == IssueSeverity.urgent)
      ? alert
      : watch;
}
