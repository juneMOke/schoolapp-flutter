import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/data/datasources/enrollment_directory_api.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// La liste nominative étendue pour la v2 (contrat §4 et §6), sans rien
/// changer à ce que la v1 envoie.
void main() {
  test('la v1 n’envoie rien de neuf', () {
    expect(const StudentDirectoryQuery().toQuery(), {'page': 0, 'size': 8});
  });

  test('les filtres v2 partent tels que le contrat les nomme', () {
    const q = StudentDirectoryQuery(
      missing: DossierGap.address,
      guardian: DirectoryGuardian.withoutGuardian,
      sort: DirectorySort.newest,
      arrearsAuto: true,
      size: 12,
    );
    expect(q.toQuery(), {
      'list': 'INCOMPLETE',
      'missing': 'ADDRESS',
      'guardian': 'WITHOUT',
      'sort': 'newest',
      'arrearsColumn': 'AUTO',
      'page': 0,
      'size': 12,
    });
    // L'export porte les mêmes filtres, sans page.
    expect(q.toQuery(paged: false).containsKey('page'), isFalse);
    expect(q.toQuery(paged: false)['arrearsColumn'], 'AUTO');
  });

  group('avenant U8 — l’état exclusif part en list=', () {
    Map<String, dynamic> of(StudentDirectoryQuery q) => q.toQuery(paged: false);

    test('le filtre Dossier', () {
      expect(
        of(const StudentDirectoryQuery(dossier: DirectoryDossier.complete)),
        {'list': 'COMPLETE'},
      );
      expect(
        of(const StudentDirectoryQuery(dossier: DirectoryDossier.deactivated)),
        {'list': 'DEACTIVATED'},
      );
    });

    test('« sans tuteur » seul est la liste WITHOUT_GUARDIAN', () {
      expect(
        of(
          const StudentDirectoryQuery(
            guardian: DirectoryGuardian.withoutGuardian,
          ),
        ),
        {'list': 'WITHOUT_GUARDIAN'},
      );
    });

    test('un motif porte toujours list=INCOMPLETE (400 sinon)', () {
      expect(of(const StudentDirectoryQuery(missing: DossierGap.guardian)), {
        'list': 'INCOMPLETE',
        'missing': 'GUARDIAN',
      });
    });

    test('« avec tuteur » reste un filtre à part', () {
      expect(
        of(
          const StudentDirectoryQuery(
            dossier: DirectoryDossier.complete,
            guardian: DirectoryGuardian.withGuardian,
          ),
        ),
        {'list': 'COMPLETE', 'guardian': 'WITH'},
      );
    });
  });

  test('copyWith garde la taille, le tri et AUTO ; efface un filtre', () {
    const q = StudentDirectoryQuery(
      guardian: DirectoryGuardian.withGuardian,
      sort: DirectorySort.newest,
      arrearsAuto: true,
      size: 12,
    );
    final next = q.copyWith(guardian: null, page: 2);
    expect(next.guardian, isNull);
    expect(next.sort, DirectorySort.newest);
    expect(next.arrearsAuto, isTrue);
    expect(next.size, 12);
    expect(next.page, 2);
  });

  test('« sans tuteur » se lit dans les compteurs', () {
    final page = EnrollmentDirectoryApi.pageFromJson({
      'content': const [],
      'counts': {'total': 203, 'noGuardian': 4, 'withoutGuardian': 15},
      'columns': const [],
    });
    expect(page.counts.withoutGuardian, 15);
    expect(page.counts.noGuardian, 4);
  });
}
