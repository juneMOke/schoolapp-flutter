import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_chips.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_tab.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

class _Repo extends Mock implements EnrollmentDirectoryRepository {}

StudentDirectoryRow _row(int i, {bool girl = false, bool noGuardian = false}) =>
    StudentDirectoryRow(
      studentId: 's-$i',
      enrollmentId: 'e-$i',
      lastName: 'NOM$i',
      firstName: 'Prénom$i',
      gender: girl ? 'FEMALE' : 'MALE',
      classroomName: '1ère A',
      type: DirectoryType.newStudent,
      enrollmentDate: '2026-09-05',
      guardianName: noGuardian ? null : 'Tuteur $i',
      guardianPhone: noGuardian ? null : '+243823594368',
      missing: noGuardian ? const [DossierGap.guardian] : const [],
    );

StudentDirectoryPage _page(int count, {int total = 468, int page = 0}) =>
    StudentDirectoryPage(
      rows: [
        for (var i = 0; i < count; i++)
          _row(i, girl: i.isOdd, noGuardian: i == 1),
      ],
      counts: StudentDirectoryCounts(total: total),
      page: page,
      totalPages: (total / 12).ceil(),
      totalElements: total,
      arrearsServed: false,
    );

class _Spy {
  final filters = <InsTdbStudentFilter>[];
}

Future<(_Spy, _Repo)> _pump(
  WidgetTester tester, {
  required Size size,
  double textScale = 1,
  InsTdbStudentFilter filter = InsTdbStudentFilter.none,
  bool? arrears = true,
  StudentDirectoryPage? page,
  Failure? failure,
}) async {
  final spy = _Spy();
  final repo = _Repo();
  when(() => repo.students(any())).thenAnswer(
    (_) async => failure != null ? Left(failure) : Right(page ?? _page(12)),
  );
  final cubit = StudentDirectoryCubit(repo);
  addTearDown(cubit.close);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: BlocProvider.value(
              value: cubit,
              child: LayoutBuilder(
                builder: (context, c) => InsTdbStudentsTab(
                  filter: filter,
                  arrears: arrears,
                  classes: const [(id: 'k-1', name: '1ère A')],
                  total: 468,
                  compact: c.maxWidth < 760,
                  onFilter: spy.filters.add,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (spy, repo);
}

void main() {
  setUpAll(() => registerFallbackValue(const StudentDirectoryQuery()));
  final l10n = AppLocalizationsFr();

  const formats = [
    Size(360, 740),
    Size(740, 360),
    Size(600, 960),
    Size(800, 1280),
    Size(960, 600),
    Size(1280, 800),
    Size(1440, 900),
    Size(1920, 1080),
  ];

  group('formats', () {
    for (final size in formats) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('${size.width.toInt()}×${size.height.toInt()} ×$scale', (
          tester,
        ) async {
          await _pump(
            tester,
            size: size,
            textScale: scale,
            filter: const InsTdbStudentFilter(
              guardian: DirectoryGuardian.withoutGuardian,
            ),
          );
          expect(tester.takeException(), isNull);
          expect(find.text('Liste nominative'), findsOneWidget);
          expect(find.text('Sans tuteur'), findsWidgets);
        });
      }
    }
  });

  testWidgets('le téléphone du tuteur, servi collé, se lit par groupes', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900));
    expect(find.text('+243 82 359 4368'), findsWidgets);
    expect(find.text('+243823594368'), findsNothing);
  });

  testWidgets('la requête : 12 par page, récents d’abord, arriérés AUTO', (
    tester,
  ) async {
    final (_, repo) = await _pump(tester, size: const Size(1440, 900));
    final query =
        verify(() => repo.students(captureAny())).captured.single
            as StudentDirectoryQuery;
    expect(query.toQuery(), containsPair('size', 12));
    expect(query.toQuery(), containsPair('sort', 'newest'));
    expect(query.toQuery(), containsPair('arrearsColumn', 'AUTO'));
  });

  testWidgets('sans arriérés à servir, le filtre Arriérés ne part pas', (
    tester,
  ) async {
    final (spy, repo) = await _pump(
      tester,
      size: const Size(1440, 900),
      arrears: false,
      filter: const InsTdbStudentFilter(arrears: DirectoryArrears.withArrears),
    );
    final query =
        verify(() => repo.students(captureAny())).captured.single
            as StudentDirectoryQuery;
    expect(query.arrears, isNull);
    expect(spy.filters.single.arrears, isNull);
  });

  testWidgets('422 sur le filtre Arriérés : il quitte l’adresse', (
    tester,
  ) async {
    final (spy, _) = await _pump(
      tester,
      size: const Size(1440, 900),
      filter: const InsTdbStudentFilter(arrears: DirectoryArrears.withArrears),
      failure: const ValidationFailure(),
    );
    expect(spy.filters.last.arrears, isNull);
  });

  testWidgets('403 sur le filtre Arriérés : il quitte l’adresse', (
    tester,
  ) async {
    final (spy, _) = await _pump(
      tester,
      size: const Size(1440, 900),
      filter: const InsTdbStudentFilter(arrears: DirectoryArrears.withArrears),
      failure: const UnauthorizedFailure(),
    );
    expect(spy.filters.last.arrears, isNull);
  });

  testWidgets('sous-titre filtré : « {n} élèves sur 468 »', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      filter: const InsTdbStudentFilter(
        guardian: DirectoryGuardian.withoutGuardian,
      ),
      page: _page(12, total: 21),
    );
    expect(find.textContaining('21 élèves sur 468'), findsOneWidget);
    expect(find.text('1–12 sur 21 élèves'), findsOneWidget);
  });

  testWidgets('une puce s’efface ; « Tout effacer » vide tout', (tester) async {
    final (spy, _) = await _pump(
      tester,
      size: const Size(1440, 900),
      filter: const InsTdbStudentFilter(
        guardian: DirectoryGuardian.withoutGuardian,
        classroomId: 'k-1',
      ),
    );
    await tester.tap(find.byTooltip('Retirer ce filtre').first);
    expect(spy.filters.last.classroomId, isNull);
    expect(spy.filters.last.guardian, DirectoryGuardian.withoutGuardian);
    await tester.tap(find.text('Tout effacer').first);
    expect(spy.filters.last, InsTdbStudentFilter.none);
  });

  testWidgets('aucun résultat : phrase de la spec', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      filter: const InsTdbStudentFilter(type: DirectoryType.formerStudent),
      page: _page(0, total: 0),
    );
    expect(
      find.text('Aucun élève ne correspond à ces critères. Retirez un filtre.'),
      findsOneWidget,
    );
  });

  testWidgets('erreur réseau : Réessayer', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      failure: const NetworkFailure(),
    );
    expect(find.text('Réessayer'), findsWidgets);
  });

  testWidgets('ligne : sexe et date, manques, sans tuteur', (tester) async {
    await _pump(tester, size: const Size(1440, 900));
    expect(find.text('Garçon · inscrit le 05/09/2026'), findsWidgets);
    expect(find.text('Fille · inscrite le 05/09/2026'), findsWidgets);
    expect(find.text('Manque : tuteur'), findsOneWidget);
    expect(find.text('Nouvel élève'), findsWidgets);
  });

  group('puces', () {
    test('fenêtre du rythme', () {
      final chips = insTdbChips(
        const InsTdbStudentFilter(
          window: {
            'period': 'custom',
            'from': '2026-08-31',
            'to': '2026-09-05',
          },
        ),
        l10n,
        className: (_) => null,
      );
      expect(chips.single.label, 'Inscrits du 31/08/2026 au 05/09/2026');
      expect(chips.single.without.isEmpty, isTrue);
    });

    test('il manque, classe, sexe', () {
      final chips = insTdbChips(
        const InsTdbStudentFilter(
          missing: DossierGap.address,
          classroomId: 'k-1',
          gender: 'FEMALE',
        ),
        l10n,
        className: (id) => id == 'k-1' ? '1ère A' : null,
      );
      expect(chips.map((c) => c.label), [
        '1ère A',
        'Filles',
        'Il manque : adresse',
      ]);
    });
  });

  group('adresse', () {
    test('recherche, type et sexe font l’aller-retour', () {
      const f = InsTdbStudentFilter(
        q: 'ilunga',
        type: DirectoryType.formerStudent,
        gender: 'MALE',
      );
      expect(f.toParams()['recherche'], 'ilunga');
      expect(f.toParams()['type'], 'ancien');
      expect(f.toParams()['sexe'], 'garcon');
      expect(InsTdbStudentFilter.fromParams(f.toParams()), f);
    });

    test('une recherche trop longue est coupée', () {
      final f = InsTdbStudentFilter.fromParams({'recherche': 'a' * 200});
      expect(f.q.length, InsTdbStudentFilter.searchMax);
    });
  });
}
