import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';

/// Ce que l'écran lit du dossier, résolu une fois : noms de la classe et du
/// cycle (contexte d'année), école, tuteur principal, pièces (Q8).
class DossierFacts {
  final DossierView view;
  final DateTime today;
  final String? levelName;
  final String? cycleName;
  final Color cycleTone;
  final String? yearName;

  /// « Complexe scolaire Eteelo · Gombe ».
  final String? schoolLabel;

  const DossierFacts._({
    required this.view,
    required this.today,
    required this.levelName,
    required this.cycleName,
    required this.cycleTone,
    required this.yearName,
    required this.schoolLabel,
  });

  factory DossierFacts.of(
    DossierView view, {
    required DateTime today,
    AcademicYearContext? year,
    School? school,
  }) {
    final enrollment = view.detail.enrollment;
    final groupId = enrollment.schoolLevelGroupId?.trim() ?? '';
    final levelId = enrollment.schoolLevelId?.trim() ?? '';
    String? levelName;
    String? cycleName;
    String? cycleCode;
    for (final bundle in year?.schoolLevelGroups ?? const []) {
      for (final level in bundle.levels) {
        if (level.id == levelId && levelId.isNotEmpty) {
          levelName = level.name;
          cycleName = bundle.group.name;
          cycleCode = bundle.group.code;
        }
      }
      if (cycleName == null && bundle.group.id == groupId) {
        cycleName = bundle.group.name;
        cycleCode = bundle.group.code;
      }
    }
    final ctxYear = year?.academicYear;
    final site = school?.municipality ?? school?.city;
    return DossierFacts._(
      view: view,
      today: today,
      levelName: levelName,
      cycleName: cycleName,
      cycleTone: cycleCode == null
          ? AppColors.orDoux
          : cycleColorForCode(cycleCode),
      yearName: ctxYear != null && ctxYear.id == enrollment.academicYearId
          ? ctxYear.name
          : null,
      schoolLabel: school == null
          ? null
          : [school.name, ?site].where((p) => p.trim().isNotEmpty).join(' · '),
    );
  }

  /// Le tuteur principal (R2) : le premier marqué principal qui a un numéro
  /// complet, sinon le premier qui en a un ; `null` = « Aucun » — la même
  /// règle que la complétude (`DossierCompleteness`).
  LocalParent? get primaryGuardian {
    final reachable = [
      for (final p in view.detail.parents)
        if (callablePhonesOf(p).isNotEmpty) p,
    ];
    if (reachable.isEmpty) return null;
    return reachable.firstWhere(
      (p) => p.primaryGuardian,
      orElse: () => reachable.first,
    );
  }

  static List<String> phonesOf(LocalParent p) => [
    if ((p.phoneNumber ?? '').trim().isNotEmpty) p.phoneNumber!.trim(),
    for (final s in p.secondaryPhones)
      if (s.trim().isNotEmpty) s.trim(),
  ];

  /// Les numéros qu'on peut appeler : complets (E.164 du pays, ou 8 à 15
  /// chiffres à l'étranger) ; un ancien numéro tronqué se lit sans
  /// « Appeler ».
  static List<String> callablePhonesOf(LocalParent p) => [
    for (final phone in phonesOf(p))
      if (PhoneNumberFormat.isCompleteE164(phone)) phone,
  ];

  static String displayPhone(String raw) => PhoneNumberFormat.display(raw);

  List<DossierAttachment> attachmentsOf(StudentDocumentKind kind) => [
    for (final a in view.attachments)
      if (a.kind == kind) a,
  ];

  /// Q8 : l'acte est-il au dossier (une pièce refusée ne compte pas) ?
  bool get birthCertificateReceived => attachmentsOf(
    StudentDocumentKind.birthCertificate,
  ).any((a) => a.state != StudentDocumentState.refused);

  int get reportCardsReceived => attachmentsOf(
    StudentDocumentKind.reportCard,
  ).where((a) => a.state != StudentDocumentState.refused).length;
}
