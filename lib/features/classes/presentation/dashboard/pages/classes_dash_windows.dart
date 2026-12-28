import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_navigation.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_class_popin.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_exit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_inactive_popin.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/student_dossier_window.dart';

/// Les deux fenêtres du tableau de bord, et ce qui suit leur fermeture.
abstract final class ClassesDashWindows {
  static Future<ClassDashRow?> openInactives(
    BuildContext context,
    ClassDashFigures figures,
  ) => ClassDashInactivePopin.show(context, figures);

  static Future<void> openClass(
    BuildContext context, {
    required ClassDashFigures figures,
    required ClassDashRow row,
    required ClassDashQuestion question,
    required bool isCurrentYear,
    bool onInactives = false,
  }) async {
    final rows = rowsAround(figures, row, question);
    final exit = await ClassDashClassPopin.show(
      context,
      ClassDashClassPopin(
        rows: rows,
        initialIndex: rows.indexWhere((r) => r.id == row.id),
        onInactives: onInactives,
        canOpenDossier: PermissionGate.allows(context, const [
          Perm.enrollmentRead,
        ]),
        // Répartition et Listes ne lisent que l'année en cours.
        canNavigate:
            isCurrentYear &&
            PermissionGate.allows(context, const [Perm.classroomRead]),
      ),
    );
    if (exit == null || !context.mounted) return;
    switch (exit) {
      case ClassDashToDistribution(:final row):
        ClassDashNavigation.openDistribution(context, row.level.id);
      case ClassDashToLists(:final row):
        ClassDashNavigation.openLists(context, row.id);
      case ClassDashToDossier(:final enrollmentId):
        await StudentDossierWindow.show(context, enrollmentId: enrollmentId);
    }
  }

  /// L'ordre du tableau filtré ; une classe que le filtre écarte — ouverte du
  /// graphique ou d'un cycle — se suit dans toutes les classes.
  static List<ClassDashRow> rowsAround(
    ClassDashFigures figures,
    ClassDashRow row,
    ClassDashQuestion question,
  ) {
    final filtered = ClassDashTable.of(figures, question).rows;
    if (filtered.any((r) => r.id == row.id)) return filtered;
    return ClassDashTable.of(
      figures,
      question.copyWith(cycleKey: () => null, search: ''),
    ).rows;
  }
}
