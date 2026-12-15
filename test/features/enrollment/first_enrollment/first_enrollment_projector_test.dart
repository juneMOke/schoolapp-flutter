import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/year_fees.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_projector.dart';

/// Les listes, compteurs, critères, tris et pages de la Première
/// inscription (R1-R8, contrat §2), sur la tablette.
void main() {
  final today = DateTime(2026, 9, 5); // un samedi

  FirstEnrollmentRow row(
    String id, {
    bool draft = false,
    bool suspended = false,
    List<DossierGap> gaps = const [],
    String lastName = 'MBALA',
    String firstName = 'ERIC',
    String date = '2026-09-05',
    String? level,
    int levelOrder = 0,
    YearFees fees = YearFees.none,
    bool former = false,
    bool unsent = false,
  }) => FirstEnrollmentRow(
    enrollmentId: id,
    studentId: 's$id',
    enrollmentType: 'NEW_ENROLLMENT',
    lastName: lastName,
    surname: '',
    firstName: firstName,
    isFemale: false,
    enrollmentDate: date,
    isDraft: draft,
    isSuspended: suspended,
    gaps: gaps,
    levelId: level,
    levelName: level,
    levelOrder: levelOrder,
    fees: fees,
    isFormerStudent: former,
    isUnsynced: unsent,
  );

  /// La démonstration de la spec : 478 élèves, 10 brouillons, 409 complets,
  /// 46 à compléter (21 sans tuteur), 13 désactivés (dont 3 incomplets).
  List<FirstEnrollmentRow> demo() => [
    for (var i = 0; i < 10; i++) row('d$i', draft: true),
    for (var i = 0; i < 409; i++) row('c$i'),
    for (var i = 0; i < 21; i++)
      row('g$i', gaps: const [DossierGap.guardian, DossierGap.address]),
    for (var i = 0; i < 25; i++) row('a$i', gaps: const [DossierGap.address]),
    for (var i = 0; i < 10; i++) row('x$i', suspended: true),
    for (var i = 0; i < 3; i++)
      row('y$i', suspended: true, gaps: const [DossierGap.guardian]),
  ];

  FirstEnrollmentViewData project(
    List<FirstEnrollmentRow> rows, [
    FirstEnrollmentQuery query = const FirstEnrollmentQuery(),
    String? source,
  ]) => FirstEnrollmentProjector.project(
    rows,
    query,
    formerSource: source,
    today: today,
  );

  test('A1 — compteurs de la démonstration, et leur somme', () {
    final counts = project(demo()).counts;

    expect(
      [for (final list in FirstEnrollmentList.values) counts.of(list)],
      [478, 10, 409, 46, 21, 13],
    );
    expect(
      counts.of(FirstEnrollmentList.drafts) +
          counts.of(FirstEnrollmentList.complete) +
          counts.of(FirstEnrollmentList.incomplete) +
          counts.of(FirstEnrollmentList.deactivated),
      counts.of(FirstEnrollmentList.all),
    );
    expect(counts.byGap, {DossierGap.guardian: 21, DossierGap.address: 46});
  });

  test(
    'L8 — ce que l’export laisse : brouillons et inscriptions non envoyées',
    () {
      final view = project([
        row('d1', draft: true, unsent: true),
        row('d2', draft: true),
        row('u1', unsent: true),
        row('c1'),
      ]);
      expect(view.draftMatches, 2);
      expect(view.unsentMatches, 1);
    },
  );

  test('une liste filtre ; un motif ne vaut que sur « à compléter »', () {
    final incomplete = project(
      demo(),
      const FirstEnrollmentQuery(
        list: FirstEnrollmentList.incomplete,
        missing: DossierGap.guardian,
      ),
    );
    expect(incomplete.matchCount, 21);

    final all = project(
      demo(),
      const FirstEnrollmentQuery(missing: DossierGap.guardian),
    );
    expect(all.matchCount, 478);
  });

  test('R1 — en module Réinscription, les anciens sortent du périmètre', () {
    final rows = [row('n'), row('o', former: true)];

    expect(
      project(rows, const FirstEnrollmentQuery(), 'CHECKBOX').matchCount,
      2,
    );
    final module = project(
      rows,
      const FirstEnrollmentQuery(),
      'REENROLLMENT_MODULE',
    );
    expect(module.matchCount, 1);
    expect(module.counts.of(FirstEnrollmentList.all), 1);
  });

  test('A3 — nom : début d’un mot, accents et casse ignorés', () {
    final rows = [
      row('1', lastName: 'ILUNGA NSIMBA'),
      row('2', lastName: 'KABILA ILUNGA'),
      row('3', lastName: 'KILUNGA'),
      row('4', lastName: 'ÉLONGA'),
    ];

    final ilunga = project(
      rows,
      const FirstEnrollmentQuery(lastName: 'ilunga'),
    );
    expect(ilunga.pageRows.map((r) => r.enrollmentId), ['1', '2']);

    final elonga = project(rows, const FirstEnrollmentQuery(lastName: 'elon'));
    expect(elonga.pageRows.single.enrollmentId, '4');
  });

  test('Inscrits : aujourd’hui, du lundi à aujourd’hui, toute l’année', () {
    final rows = [
      row('sat', date: '2026-09-05'),
      row('mon', date: '2026-08-31'),
      row('sun', date: '2026-08-30'),
      row('later', date: '2026-09-06'),
    ];

    List<String> ids(EnrolledPeriod p) => project(
      rows,
      FirstEnrollmentQuery(period: p, sort: FirstEnrollmentSort.name),
    ).pageRows.map((r) => r.enrollmentId).toList()..sort();

    expect(ids(EnrolledPeriod.day), ['sat']);
    expect(ids(EnrolledPeriod.week), ['mon', 'sat']);
    expect(ids(EnrolledPeriod.year), hasLength(4));
  });

  test('R8 — 15 par page ; la page demandée est bornée', () {
    final view = project(demo(), const FirstEnrollmentQuery(page: 99));

    expect(view.pageCount, 32);
    expect(view.page, 31);
    expect(view.pageRows, hasLength(478 - 31 * 15));
  });

  test('Plus récents : brouillons d’abord, puis la date décroissante', () {
    final rows = [
      row('old', date: '2026-09-01'),
      row('new', date: '2026-09-04'),
      row('draft', draft: true),
    ];

    expect(project(rows).pageRows.map((r) => r.enrollmentId), [
      'draft',
      'new',
      'old',
    ]);
  });

  test('Reste dû : USD d’abord, puis CDF, puis le nom', () {
    YearFees fees(int usd, int cdf) => YearFees([
      CurrencyFees(currency: 'USD', dueCents: usd, paidCents: 0),
      CurrencyFees(currency: 'CDF', dueCents: cdf, paidCents: 0),
    ]);
    final rows = [
      row('a', lastName: 'A', fees: fees(100, 0)),
      row('b', lastName: 'B', fees: fees(100, 900)),
      row('c', lastName: 'C', fees: fees(500, 0)),
      row('d', lastName: 'D'),
    ];

    final sorted = project(
      rows,
      const FirstEnrollmentQuery(sort: FirstEnrollmentSort.outstanding),
    ).pageRows.map((r) => r.enrollmentId);

    expect(sorted, ['c', 'b', 'a', 'd']);
  });

  test('Par classe : un groupe par niveau, sans niveau en dernier', () {
    final rows = [
      row('1', level: 'P1', levelOrder: 1, gaps: const [DossierGap.guardian]),
      row('2', level: 'M1', levelOrder: 0, draft: true),
      row(
        '3',
        level: 'P1',
        levelOrder: 1,
        fees: YearFees(const [
          CurrencyFees(currency: 'CDF', dueCents: 900, paidCents: 0),
          CurrencyFees(currency: 'USD', dueCents: 7500, paidCents: 0),
        ]),
      ),
      row('4', draft: true),
    ];

    final groups = project(
      rows,
      const FirstEnrollmentQuery(view: FirstEnrollmentView.byLevel),
    ).levelGroups;

    expect(groups.map((g) => g.levelId), ['M1', 'P1', null]);
    final p1 = groups[1];
    expect(p1.rows, hasLength(2));
    expect(p1.incomplete, 1);
    expect(p1.withoutGuardian, 1);
    expect(p1.remainingByCurrency.keys, ['USD', 'CDF']);
    expect(groups.first.drafts, 1);
  });
}
