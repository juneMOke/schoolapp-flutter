import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_fiche_dialog.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/fiche_centralisatrice_cubit.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../cotes/presentation/cote_demo.dart';

class _Repo implements ResultatsEditionsRepository {
  final calls = <String>[];

  Failure etapeFailure = const ApiValidationFailure(
    code: ApiErrorCode.unprocessable,
    detailCode: 'NO_EXAM',
  );

  @override
  Future<Either<Failure, PrintableDocument>> ficheCours(
    String coursId, {
    required bool vierge,
  }) async {
    calls.add('cours $coursId vierge=$vierge');
    return const Left(
      ApiValidationFailure(
        code: ApiErrorCode.unprocessable,
        detailCode: 'NO_COURSE',
      ),
    );
  }

  @override
  Future<Either<Failure, PrintableDocument>> ficheEtape(
    String classroomId, {
    required String colonneId,
    required bool examen,
  }) async {
    calls.add('etape $classroomId $colonneId examen=$examen');
    return Left(etapeFailure);
  }

  @override
  Future<Either<Failure, PrintableDocument>> fichesClasse(
    String classroomId, {
    required bool vierge,
  }) async {
    calls.add('classe $classroomId vierge=$vierge');
    return const Left(ServerFailure('x'));
  }

  @override
  Future<Either<Failure, Palmares>> palmares(PalmaresQuery query) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, PrintableDocument>> palmaresPdf(PalmaresQuery q) =>
      throw UnimplementedError();
}

const _classe = CoteClasse(
  classroomId: 'c1',
  decoupage: Decoupage.semestre,
  periodes: [],
  rubriques: [
    CoteRubrique(
      id: 'r',
      cours: [
        CoteCours(
          coursId: 'math',
          branche: 'Mathématiques',
          maxJournalier: 100,
          maxExamen: 0,
        ),
      ],
    ),
  ],
  eleves: [],
);

void main() {
  late _Repo repo;

  setUp(() {
    repo = _Repo();
    GetIt.instance.registerFactory<FicheCentralisatriceCubit>(
      () => FicheCentralisatriceCubit(repo),
    );
  });

  tearDown(() => GetIt.instance.reset());

  Future<void> open(
    WidgetTester tester, {
    CoteClasse classe = _classe,
    CoteStep? step,
    bool unsent = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showCoteFicheDialog(
              context,
              classroomId: 'c1',
              classe: classe,
              step: step,
              unsent: unsent,
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  CoteStep demoStep(String id) => CoteStepBoard.of(
    classe: coteDemoClasse,
    year: yearColumns(coteDemoClasse),
    eleves: coteDemoClasse.eleves,
    cours: coteDemoClasse.allCours,
    cells: CoteCellTable.of(coteDemoCells),
  ).stepOf(id)!;

  testWidgets('la fiche de l\'étape affichée vient en premier', (tester) async {
    await open(
      tester,
      classe: coteDemoClasse,
      step: demoStep('P3'),
      unsent: true,
    );
    expect(find.textContaining('ne sont pas encore envoyées'), findsOneWidget);

    await tester.tap(find.text('Toute la classe · 3ème période'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['etape c1 P3 examen=false']);
  });

  testWidgets('l\'examen se demande par sa période ; son refus se dit', (
    tester,
  ) async {
    await open(tester, classe: coteDemoClasse, step: demoStep('T2'));

    await tester.tap(find.textContaining('Toute la classe · Examen'));
    await tester.pumpAndSettle();

    expect(repo.calls, ['etape c1 T2 examen=true']);
    expect(
      find.textContaining('n\'a d\'examen sur cette période'),
      findsOneWidget,
    );
  });

  testWidgets('sans barème, ou un autre rendu en cours : chacun sa phrase', (
    tester,
  ) async {
    await open(tester, classe: coteDemoClasse, step: demoStep('P3'));
    final tile = find.text('Toute la classe · 3ème période');

    repo.etapeFailure = const ApiValidationFailure(
      code: ApiErrorCode.unprocessable,
      detailCode: 'GRID_NOT_ASSIGNED',
    );
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.textContaining('n\'a pas encore de barème'), findsOneWidget);

    repo.etapeFailure = const TooManyRequestsFailure();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.textContaining('n\'a pas encore de barème'), findsNothing);
    final l10n = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(find.text(l10n.resultatsDocumentBusy), findsOneWidget);
  });

  testWidgets('vierge ou remplie, la classe ou un cours ; un refus se dit', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('Toutes les fiches vierges de la classe'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['classe c1 vierge=true']);
    expect(
      find.text("La fiche centralisatrice n'a pas pu être obtenue. Réessayez."),
      findsOneWidget,
    );

    await tester.tap(find.text('Remplie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mathématiques'));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'cours math vierge=false');
    expect(
      find.text(
        "Aucune fiche à imprimer : aucun cours n'est noté sur cette grille.",
      ),
      findsOneWidget,
    );
  });
}
