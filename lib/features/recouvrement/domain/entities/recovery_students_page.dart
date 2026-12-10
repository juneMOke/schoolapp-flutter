import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_dashboard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';

/// La promesse vivante d'un élève, telle que le serveur la juge sous la règle
/// de la lecture (Recouvrement v3, lot 2).
class RecoveryRowPromise extends Equatable {
  final String id;
  final DateTime promisedFor;
  final Money? amount;
  final String? note;
  final PaymentPromiseState state;

  const RecoveryRowPromise({
    required this.id,
    required this.promisedFor,
    this.amount,
    this.note,
    required this.state,
  });

  @override
  List<Object?> get props => [id, promisedFor, amount, note, state];
}

/// Un élève de la liste nominative (E) : ses montants par devise, sa
/// situation, et s'il est en ordre selon la règle posée.
class RecoveryStudentRow extends Equatable {
  final String studentId;
  final String displayName;
  final String? matriculationNumber;
  final String? parentName;
  final String? classroomId;

  /// `null` pour un non-affecté.
  final String? classroomName;
  final List<Money> due;

  /// Versé, brut.
  final List<Money> paid;
  final List<Money> outstanding;

  /// Échu restant à ce jour, une entrée par devise de la ligne, 0 compris
  /// (v3) ; vide dans une photo d'avant la v3.
  final List<Money> exigible;
  final StudentChargeStatus situation;
  final bool inOrder;

  /// La marque « à renvoyer » est active (v3, lot 2) ; `false` dans une photo
  /// d'avant.
  final bool marked;

  /// L'état de la marque, `null` sans marque.
  final RecoveryMarkState? markState;
  final DateTime? markedAt;

  /// Le nom de qui a marqué, jamais son adresse.
  final String? markedBy;
  final RecoveryRowPromise? promise;

  /// La dernière relance de l'année (v3, lot 3), `null` sans relance.
  final DateTime? lastReminderAt;
  final int reminderCount;

  const RecoveryStudentRow({
    required this.studentId,
    required this.displayName,
    this.matriculationNumber,
    this.parentName,
    this.classroomId,
    this.classroomName,
    required this.due,
    required this.paid,
    required this.outstanding,
    this.exigible = const [],
    required this.situation,
    required this.inOrder,
    this.marked = false,
    this.markState,
    this.markedAt,
    this.markedBy,
    this.promise,
    this.lastReminderAt,
    this.reminderCount = 0,
  });

  @override
  List<Object?> get props => [
    studentId,
    displayName,
    matriculationNumber,
    parentName,
    classroomId,
    classroomName,
    due,
    paid,
    outstanding,
    exigible,
    situation,
    inOrder,
    marked,
    markState,
    markedAt,
    markedBy,
    promise,
    lastReminderAt,
    reminderCount,
  ];
}

/// Compteurs des quatre onglets (après le filtre de situation, avant la
/// recherche).
class RecoveryTabCounts extends Equatable {
  final int toChase;

  /// Pas en ordre, promesse en vigueur (v3) ; 0 dans une photo d'avant.
  final int promised;
  final int inOrder;
  final int all;

  const RecoveryTabCounts({
    required this.toChase,
    this.promised = 0,
    required this.inOrder,
    required this.all,
  });

  int of(RecoveryTab tab) => switch (tab) {
    RecoveryTab.toChase => toChase,
    RecoveryTab.promised => promised,
    RecoveryTab.inOrder => inOrder,
    RecoveryTab.all => all,
  };

  @override
  List<Object?> get props => [toChase, promised, inOrder, all];
}

/// Une page de `GET /finance-stats/recovery/students`.
class RecoveryStudentsPage extends Equatable {
  final DateTime situationAt;

  /// Le jour de Kinshasa du calcul de l'échu (v3) ; `null` avant la v3.
  final DateTime? asOf;
  final int pendingWrites;

  /// Le titre R10, composé par le serveur — le même que celui des exports.
  final String title;
  final String? perimeterLabel;
  final List<String> currencies;
  final bool atLeastAvailable;
  final RecoveryTabCounts counts;
  final RecoverySituationCounts situationCounts;
  final List<RecoveryStudentRow> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final DateTime? cachedAt;

  const RecoveryStudentsPage({
    required this.situationAt,
    this.asOf,
    required this.pendingWrites,
    required this.title,
    this.perimeterLabel,
    required this.currencies,
    required this.atLeastAvailable,
    required this.counts,
    required this.situationCounts,
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    this.cachedAt,
  });

  bool get isMixed => currencies.length > 1;

  RecoveryStudentsPage cached(DateTime at) => RecoveryStudentsPage(
    situationAt: situationAt,
    asOf: asOf,
    pendingWrites: pendingWrites,
    title: title,
    perimeterLabel: perimeterLabel,
    currencies: currencies,
    atLeastAvailable: atLeastAvailable,
    counts: counts,
    situationCounts: situationCounts,
    content: content,
    page: page,
    size: size,
    totalElements: totalElements,
    totalPages: totalPages,
    cachedAt: at,
  );

  @override
  List<Object?> get props => [
    situationAt,
    asOf,
    pendingWrites,
    title,
    perimeterLabel,
    currencies,
    atLeastAvailable,
    counts,
    situationCounts,
    content,
    page,
    size,
    totalElements,
    totalPages,
    cachedAt,
  ];
}

/// Le format d'un export du tableau de bord.
enum RecoveryExportFormat { pdf, xlsx }

/// Un export reçu du serveur. Les octets sont gardés par la visionneuse :
/// chaque PDF consomme un numéro de pièce.
class RecoveryExportFile extends Equatable {
  final RecoveryExportFormat format;
  final Uint8List bytes;
  final String fileName;
  final DateTime? situationAt;

  const RecoveryExportFile({
    required this.format,
    required this.bytes,
    required this.fileName,
    this.situationAt,
  });

  @override
  List<Object?> get props => [format, bytes.length, fileName, situationAt];
}
