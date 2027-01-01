import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';

/// « 4ème période (P4) », « 2ème trimestre », « Année 2026-2027 ».
String resultsTimeLabel(ResultsDashboard dashboard) {
  final header = dashboard.entete;
  final code = dashboard.caseOf(header.cibleKey)?.code;
  return code == null || code == header.cibleLibelle
      ? header.cibleLibelle
      : '${header.cibleLibelle} ($code)';
}
