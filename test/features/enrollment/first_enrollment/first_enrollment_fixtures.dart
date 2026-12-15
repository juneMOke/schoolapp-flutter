import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/year_fees.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';

/// Les cycles et niveaux de la démonstration.
final demoGroups = [
  _group('m', 'Maternelle', 0, ['1ère maternelle', '2ème maternelle']),
  _group('p', 'Primaire', 1, [
    '1ère primaire',
    '3ème primaire',
    '6ème primaire',
  ]),
  _group('s', 'Secondaire', 2, ['8ème EB', '2ème humanités']),
];

SchoolLevelGroupBundle _group(
  String id,
  String name,
  int order,
  List<String> levels,
) => SchoolLevelGroupBundle(
  group: SchoolLevelGroup(id: id, name: name, code: id, displayOrder: order),
  levels: [
    for (final (i, l) in levels.indexed)
      SchoolLevel(
        id: '$id$i',
        name: l,
        code: '$id$i',
        displayOrder: i,
        splitIntoClassrooms: false,
      ),
  ],
);

const _last = ['ILUNGA', 'TSHALA', 'LUKUSA', 'KABONGO', 'MPUTU', 'NTUMBA'];
const _sur = ['NSIMBA', 'KALALA', 'KANKU', 'LWANGA', 'MUTEBA', 'MBUYI'];
const _first = [
  'Benoît',
  'Bénédicte',
  'Merveille',
  'Esther',
  'Chantal',
  'Sarah',
];

enum _K { complete, incomplete, noGuardian, draft, deactivated }

/// La démonstration de la spec : 478 élèves, 10 brouillons, 409 complets,
/// 46 à compléter (21 sans tuteur), 13 désactivés. Les quinze premières
/// lignes suivent img18 ; la date décroît avec le rang.
List<FirstEnrollmentRow> demoRows() {
  const head = [
    (_K.complete, 7500),
    (_K.noGuardian, 7500),
    (_K.complete, 7500),
    (_K.noGuardian, 7500),
    (_K.draft, 0),
    (_K.complete, 7500),
    (_K.noGuardian, 0),
    (_K.complete, 7500),
    (_K.complete, 7500),
    (_K.complete, 4500),
    (_K.complete, 3000),
    (_K.complete, 7500),
    (_K.complete, 7500),
    (_K.complete, 7500),
    (_K.complete, 7500),
  ];
  final kinds = [
    ...head,
    for (var i = 0; i < 9; i++) (_K.draft, 0),
    for (var i = 0; i < 398; i++) (_K.complete, i % 9 == 0 ? 4500 : 7500),
    for (var i = 0; i < 18; i++) (_K.noGuardian, 7500),
    for (var i = 0; i < 25; i++) (_K.incomplete, 7500),
    for (var i = 0; i < 13; i++) (_K.deactivated, 7500),
  ];
  final levels = [
    for (final g in demoGroups)
      for (final l in g.levels) (g, l),
  ];
  final today = DateTime.utc(2026, 9, 5, 15);
  return [
    for (final (i, (kind, paid)) in kinds.indexed)
      () {
        final (g, l) = levels[(i * 7) % levels.length];
        final at = today.subtract(Duration(minutes: 9 * i));
        final day = '2026-09-${'${at.day}'.padLeft(2, '0')}';
        final draft = kind == _K.draft;
        final gaps = switch (kind) {
          _K.noGuardian =>
            i == 3
                ? const [
                    DossierGap.guardian,
                    DossierGap.address,
                    DossierGap.previousYear,
                  ]
                : const [DossierGap.guardian, DossierGap.address],
          _K.incomplete =>
            i.isEven
                ? const [DossierGap.address]
                : const [DossierGap.firstName],
          _ => const <DossierGap>[],
        };
        return FirstEnrollmentRow(
          enrollmentId: 'e$i',
          studentId: 's$i',
          enrollmentType: 'NEW_ENROLLMENT',
          lastName: _last[i % 6],
          surname: _sur[(i ~/ 6) % 6],
          firstName: gaps.contains(DossierGap.firstName) ? '' : _first[i % 6],
          isFemale: i.isOdd,
          dateOfBirth: DateTime(2010 + i % 14, 3, 1),
          classicMatricule: draft ? null : 'GO-26-${'$i'.padLeft(4, '0')}',
          annualMatricule: draft ? null : 'GO-26-${'$i'.padLeft(4, '0')}',
          enrollmentDate: day,
          recordedAt: draft ? null : at,
          cycleId: g.group.id,
          cycleName: g.group.name,
          cycleOrder: g.group.displayOrder,
          levelId: l.id,
          levelName: l.name,
          levelOrder: l.displayOrder,
          guardianName: kind == _K.noGuardian
              ? null
              : '${_last[(i + 1) % 6]} ${_sur[i % 6]} MARIE',
          guardianPhone: kind == _K.noGuardian
              ? null
              : '+24382${'${3590000 + i}'}',
          isDraft: draft,
          draftStage: draft ? DraftStage.target : null,
          draftStartedAt: draft ? at : null,
          isSuspended: kind == _K.deactivated,
          gaps: gaps,
          fees: draft
              ? YearFees.none
              : YearFees([
                  CurrencyFees(
                    currency: 'USD',
                    dueCents: 7500,
                    paidCents: paid,
                  ),
                ]),
        );
      }(),
  ];
}
