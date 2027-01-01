import 'dart:convert';
import 'dart:io';

import 'package:school_app_flutter/features/results_dashboard/data/wire/results_closure_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_filling_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';

/// Les réponses du contrat (`RESULTATS_TABLEAU_CONTRAT_BACK.md` §2-§5),
/// complétées des cases que l'exemple élide.
Object? resultsJson(String name) => jsonDecode(
  File(
    'test/features/results_dashboard/fixtures/$name.json',
  ).readAsStringSync(),
);

/// École en trimestres, P4 choisie (close), P5 en cours.
ResultsDashboard schoolDashboard() =>
    ResultsDashboardWire.dashboard(resultsJson('dashboard_school'));

/// Classe CPL en étapes, E2 choisie (§2.4).
ResultsDashboard cplDashboard() =>
    ResultsDashboardWire.dashboard(resultsJson('dashboard_cpl'));

/// École en rythme mixte, l'année seule (§2.3).
ResultsDashboard mixedDashboard() =>
    ResultsDashboardWire.dashboard(resultsJson('dashboard_mixed'));

ResultsClosureBoard closureBoard() =>
    ResultsClosureWire.board(resultsJson('closure'));

ResultsClosureTask closureTask() =>
    ResultsClosureWire.task(resultsJson('task'));

ResultsStudentsPage studentsPage() =>
    ResultsClosureWire.students(resultsJson('students'));

SchoolLeaders schoolLeaders() =>
    ResultsClosureWire.leaders(resultsJson('leaders'));

ResultsFilling schoolFilling() =>
    ResultsFillingWire.filling(resultsJson('filling'));

ResultsClassFilling classFilling() =>
    ResultsFillingWire.classFilling(resultsJson('class_filling'));

/// La page telle que le serveur du lot 2 la rend.
ResultsDashboard schoolDashboardV2() =>
    ResultsDashboardWire.dashboard(resultsJson('dashboard_school_v2'));
