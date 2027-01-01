import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_label.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/students/results_students_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre la liste des élèves derrière un chiffre, sur la question de la page
/// (règle 14).
Future<void> openResultsStudents(
  BuildContext context,
  ResultsDashboard dashboard, {
  required ResultsStudentFilter filter,
  required String title,
  ResultsQuestion? question,
}) async {
  final year = context.read<ResultsDashboardCubit>().state.academicYearId;
  if (year == null) return;
  await ResultsStudentsDialog.show(
    context,
    academicYearId: year,
    question: question ?? dashboard.entete.question,
    filter: filter,
    eyebrow: resultsTimeLabel(dashboard),
    title: title,
    seuil: dashboard.entete.seuil,
  );
}

/// Le classement des élèves d'une classe (R13).
Future<void> openResultsClass(
  BuildContext context,
  ResultsDashboard dashboard,
  ResultsRankedClass classe,
) => openResultsStudents(
  context,
  dashboard,
  filter: ResultsStudentFilter.ranked,
  question: dashboard.entete.question.withScope(
    ResultsScope.classroom,
    classe.classroomId,
  ),
  title: AppLocalizations.of(context)!.rdListClass(classe.classe),
);
