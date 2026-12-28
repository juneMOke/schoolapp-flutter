import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';

/// Un élève de liste d'Encaissement, sans argent par défaut.
CashierStudent s(
  String id,
  String last,
  String first, {
  String surname = '',
  String level = 'l1',
  String cycle = 'primaire',
  int levelOrder = 1,
  String? matricule,
  String? classicMatricule,
}) => CashierStudent(
  studentId: id,
  enrollmentId: 'e-$id',
  lastName: last,
  surname: surname,
  firstName: first,
  matricule: matricule,
  classicMatricule: classicMatricule,
  levelId: level,
  levelName: level == 'l1' ? '1ère primaire' : '2ème primaire',
  levelOrder: levelOrder,
  cycleId: cycle,
  cycleName: cycle == 'primaire' ? 'Primaire' : 'Maternelle',
  cycleOrder: cycle == 'primaire' ? 2 : 1,
  suspended: false,
  paid: MoneyBag.empty,
  remaining: MoneyBag.empty,
);
