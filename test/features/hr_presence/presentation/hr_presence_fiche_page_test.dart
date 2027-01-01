import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_fiche_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_tablet_note.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_heat_cell.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_month_table.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_parts.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_tiles.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_watch.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';

import '../../../test_helpers/reference_formats.dart';
import '../hr_presence_builders.dart';
import 'hr_presence_file_harness.dart';

void main() {
  late HrPresenceFileHarness h;

  setUpAll(HrPresenceFileHarness.registerFallbacks);
  setUp(() => h = HrPresenceFileHarness()..register());
  tearDown(() async => getIt.reset());

  Future<void> pump(
    WidgetTester tester, {
    HrAttendanceProfiles? answer,
    Failure? failure,
    Size? size = const Size(1280, 1600),
  }) async {
    if (size != null) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
    }
    when(() => h.profiles(any())).thenAnswer(
      (_) async =>
          failure == null ? Right(answer ?? profilesOf()) : Left(failure),
    );
    await pumpFileApp(tester, const HrPresenceFichePage());
    await tester.pumpAndSettle();
  }

  HrAttendanceMonthSummary month(
    String month,
    int? presence, {
    HrAttendanceMonthState state = HrAttendanceMonthState.classMonth,
  }) => HrAttendanceMonthSummary(
    month: month,
    state: state,
    classDays: 22,
    scored: presence == null ? 0 : 22,
    presenceRatePct: presence,
    lateRatePct: presence == null ? null : 0,
    absenceRatePct: presence == null ? null : 100 - presence,
    profile: PresenceProfile.notEvaluated,
  );

  final months = [
    month('2026-09', 98),
    month('2026-10', 85),
    for (final later in ['2026-11', '2026-12', '2027-01', '2027-02'])
      month(later, null, state: HrAttendanceMonthState.future),
  ];

  HrAttendanceProfiles yearOf() => profilesOf(
    month: null,
    staff: [
      profileRow('a-1', lastName: 'MWAMBA', months: months),
      profileRow('a-2', lastName: 'MAYALA', months: months),
    ],
  );

  testWidgets('une ligne par agent : retards, absences, profil', (
    tester,
  ) async {
    await pump(
      tester,
      answer: profilesOf(
        presenceRatePct: 91,
        staff: [
          profileRow(
            'a-1',
            lastName: 'MWAMBA',
            firstName: 'Clarisse',
            lateCount: 2,
            lateMinutes: 37,
            justified: 1,
            profile: PresenceProfile.late,
          ),
          profileRow('a-2', lastName: 'MAYALA', firstName: 'Ruth'),
        ],
      ),
    );
    expect(find.byType(FicheMonthTable), findsOneWidget);
    expect(find.text('Profil de présence · octobre 2026'), findsOneWidget);
    expect(find.textContaining('MWAMBA Clarisse'), findsOneWidget);
    expect(find.text('37 min cumulées'), findsOneWidget);
    expect(find.text('1 justifiée · 0 non'), findsOneWidget);
    expect(find.text('Aucun'), findsOneWidget);
    expect(find.text('Aucune'), findsOneWidget);
    // Ni non justifiée, ni trois retards : personne à surveiller.
    expect(find.text('2 agents · présence moyenne'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(FicheTiles), matching: find.text('91')),
      findsOneWidget,
    );
    expect(find.byType(FicheWatch), findsNothing);
  });

  testWidgets('une tuile filtre, sa pastille retire', (tester) async {
    await pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(FicheTiles),
        matching: find.text('Exemplaire'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FicheRowShell), findsOneWidget);
    await tester.tap(find.byType(InputChip));
    await tester.pumpAndSettle();
    expect(find.byType(FicheRowShell), findsNWidgets(3));
  });

  testWidgets('« Non évalué » n\'a sa tuile que s\'il y en a', (tester) async {
    await pump(tester);
    expect(find.text('Non évalué'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await pump(
      tester,
      answer: profilesOf(
        staff: [
          profileRow(
            'a',
            lastName: 'ILUNGA',
            profile: PresenceProfile.notEvaluated,
          ),
        ],
      ),
    );
    expect(
      find.descendant(
        of: find.byType(FicheTiles),
        matching: find.text('Non évalué'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('à surveiller : chacun ouvre sa fenêtre', (tester) async {
    await pump(
      tester,
      answer: profilesOf(
        staff: [
          profileRow('a-1', lastName: 'MWAMBA', unjustified: 2),
          profileRow('a-2', lastName: 'MAYALA', lateCount: 2),
        ],
      ),
    );
    expect(find.text('2 absences non justifiées'), findsOneWidget);
    await tester.tap(find.text('2 absences non justifiées'));
    await tester.pumpAndSettle();
    expect(find.byType(HrPresenceAgentWindow), findsOneWidget);
    verify(() => h.month('a-1', month: '2026-10')).called(1);
  });

  testWidgets('la ligne ouvre la fenêtre ; ses voisins suivent la liste '
      'triée, son mois est celui de la page', (tester) async {
    await pump(tester);
    await tester.tap(find.textContaining('MAYALA Ruth'));
    await tester.pumpAndSettle();
    // KALALA, MAYALA, MWAMBA.
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Mois précédent').last);
    await tester.pumpAndSettle();
    expect(find.text('Profil de présence · septembre 2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Fermer').first);
    await tester.pumpAndSettle();
    expect(find.byType(HrPresenceAgentWindow), findsNothing);
  });

  testWidgets('le tri par les en-têtes', (tester) async {
    await pump(tester);
    List<String> order() => [
      for (final row in tester.widgetList<FicheRowShell>(
        find.byType(FicheRowShell),
      ))
        row.row.agent.staffMemberId,
    ];
    expect(order(), ['a-3', 'a-2', 'a-1']);
    await tester.tap(find.text('ASSIDUITÉ'));
    await tester.pumpAndSettle();
    expect(order(), ['a-1', 'a-3', 'a-2']);
    await tester.tap(find.text('ASSIDUITÉ'));
    await tester.pumpAndSettle();
    expect(order(), ['a-2', 'a-3', 'a-1']);
  });

  testWidgets('l\'année : une case par mois, vide si rien n\'est pointé ; '
      'une case ouvre son mois, l\'œil l\'année', (tester) async {
    await pump(tester);
    when(() => h.profiles(any())).thenAnswer((_) async => Right(yearOf()));
    await tester.tap(find.text('Annuelle'));
    await tester.pumpAndSettle();
    expect(find.text('Année scolaire 2026–2027'), findsOneWidget);
    expect(find.byType(FicheHeatCell), findsNWidgets(12));
    expect(find.text('98'), findsNWidgets(2));

    await tester.tap(find.text('98').first);
    await tester.pumpAndSettle();
    verify(() => h.month(any(), month: '2026-09')).called(1);
    await tester.tap(find.byTooltip('Fermer').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ouvrir la fiche de MWAMBA'));
    await tester.pumpAndSettle();
    verify(() => h.year('a-1')).called(1);
  });

  testWidgets(
    'sous 900, des cartes et « Trier par » ; cinq mois sur l\'année',
    (tester) async {
      await pump(tester, size: const Size(800, 1600));
      expect(find.byType(FicheMonthTable), findsNothing);
      expect(find.byTooltip('Inverser l’ordre du tri'), findsOneWidget);
      when(() => h.profiles(any())).thenAnswer((_) async => Right(yearOf()));
      await tester.tap(find.text('Annuelle'));
      await tester.pumpAndSettle();
      expect(find.byType(FicheHeatCell), findsNWidgets(10));
      // La fenêtre de cinq mois contient le mois en cours.
      expect(find.text('Oct.'), findsOneWidget);
    },
  );

  testWidgets('chargement, puis chaque erreur', (tester) async {
    final pending = Completer<Either<Failure, HrAttendanceProfiles>>();
    when(() => h.profiles(any())).thenAnswer((_) => pending.future);
    await pumpFileApp(tester, const HrPresenceFichePage());
    expect(find.byType(FicheRowShell), findsNothing);
    expect(find.text('Fiche individuelle'), findsWidgets);
    pending.complete(const Left(NetworkFailure('—')));
    await tester.pumpAndSettle();
    expect(find.text('Réessayer'), findsOneWidget);

    for (final (failure, retry) in [
      // 401 (se reconnecter), 403 (jamais « Réessayer »), 500.
      (const InvalidCredentialsFailure('—') as Failure, false),
      (const UnauthorizedFailure('—'), false),
      (const ServerFailure('—'), true),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, failure: failure);
      expect(find.byType(FicheTiles), findsNothing);
      expect(
        find.text('Réessayer'),
        retry ? findsOneWidget : findsNothing,
        reason: '$failure',
      );
      expect(
        find.text('Se reconnecter'),
        failure is InvalidCredentialsFailure ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets('vacances, fichier vide, aucun résultat', (tester) async {
    await pump(tester, answer: profilesOf(classDays: 0));
    expect(find.byType(FicheTiles), findsNothing);
    expect(find.byType(FicheRowShell), findsNothing);
    expect(find.textContaining('Aucun jour de classe'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, answer: profilesOf(staff: const []));
    expect(find.text('Le fichier du personnel est vide.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun agent ne correspond'), findsOneWidget);
    await tester.tap(find.text('Tout afficher'));
    await tester.pumpAndSettle();
    expect(find.byType(FicheRowShell), findsNWidgets(3));
  });

  testWidgets('les chiffres de la tablette se disent', (tester) async {
    await pump(tester, answer: profilesOf(source: HrPresenceSource.tablet));
    expect(find.byType(HrPresenceTabletNote), findsOneWidget);
  });

  testWidgets('le PDF part sur la question de l\'écran', (tester) async {
    await pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(FicheTiles),
        matching: find.text('Absentéiste'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('PDF'));
    await tester.pumpAndSettle();
    verify(
      () => h.profilesReport(
        const HrProfileScope.month('2026-10'),
        search: '',
        category: null,
        profile: PresenceProfile.absentee,
      ),
    ).called(1);
  });

  final long = [
    profileRow(
      'a',
      lastName: 'KABASELE-TSHIMANGA',
      firstName: 'Marie-Béatrice',
      jobTitle: 'Professeure principale de mathématiques et de physique',
      lateCount: 12,
      lateMinutes: 340,
      unjustified: 4,
      profile: PresenceProfile.absentee,
      months: months,
    ),
    profileRow(
      'b',
      lastName: 'MAYALA',
      firstName: 'Ruth',
      presence: null,
      late: null,
      absent: null,
      profile: PresenceProfile.notEvaluated,
      months: months,
    ),
  ];

  testAtReferenceFormats('le mois tient', (tester, format) async {
    await pump(tester, size: null, answer: profilesOf(staff: long));
    expect(find.byType(FicheTiles), findsOneWidget);
  });

  testAtReferenceFormats('l\'année tient', (tester, format) async {
    await pump(tester, size: null, answer: profilesOf(staff: long));
    await tester.tap(find.text('Annuelle'));
    await tester.pumpAndSettle();
    expect(find.byType(FicheTiles), findsOneWidget);
  });
}
