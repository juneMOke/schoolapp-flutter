import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_fiche_dialog.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/fiche_centralisatrice_cubit.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _Repo implements ResultatsEditionsRepository {
  final calls = <String>[];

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

  testWidgets('vierge ou remplie, la classe ou un cours ; un refus se dit', (
    tester,
  ) async {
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
              classe: _classe,
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();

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
