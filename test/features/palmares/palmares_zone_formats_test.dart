import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_zone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe CPL : 15 branches en deux parties, 40 élèves.
Palmares _palmares() {
  final branches = [
    for (var i = 0; i < 15; i++)
      PalmaresBranche(
        ligneId: 'l$i',
        libelle: 'Branche $i',
        libelleCourt: 'BR$i',
        max: 400,
      ),
  ];
  return Palmares(
    entete: const PalmaresEntete(
      classe: '7e A',
      anneeScolaire: '2026-2027',
      porteeLibelle: 'Année',
      effectif: 40,
      classes: 39,
    ),
    parties: [
      PalmaresPartie(
        id: 'fr',
        libelle: 'Partie française',
        branches: branches.sublist(0, 10),
      ),
      PalmaresPartie(
        id: 'en',
        libelle: 'English section',
        branches: branches.sublist(10),
      ),
    ],
    maxTotal: 6000,
    eleves: [
      for (var i = 0; i < 40; i++)
        PalmaresEleve(
          studentId: 's$i',
          nom: 'MUKENDI-KALOMBO',
          postnom: 'TSHIBANGU',
          prenom: 'JEAN-CHRISTOPHE $i',
          totaux: {for (final b in branches) b.ligneId: 312.75},
          total: 4691.25,
          pourcentage: 78.19,
          place: i + 1,
          exAequo: i.isEven,
          nonClasse: i == 39,
        ),
    ],
  );
}

class _Repo implements ResultatsEditionsRepository {
  @override
  Future<Either<Failure, Palmares>> palmares(PalmaresQuery query) async =>
      Right(_palmares());

  @override
  Future<Either<Failure, PrintableDocument>> palmaresPdf(PalmaresQuery q) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, PrintableDocument>> ficheCours(
    String coursId, {
    required bool vierge,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PrintableDocument>> fichesClasse(
    String classroomId, {
    required bool vierge,
  }) => throw UnimplementedError();
}

const _formats = <String, Size>{
  'téléphone': Size(360, 740),
  '7 pouces portrait': Size(600, 960),
  '7 pouces paysage': Size(960, 600),
  '10 pouces portrait': Size(800, 1280),
  '10 pouces paysage': Size(1280, 800),
  'poste 1440': Size(1440, 900),
  'poste 1920': Size(1920, 1080),
};

void main() {
  for (final entry in _formats.entries) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('${entry.key}, texte ×$scale : aucun débordement', (
        tester,
      ) async {
        final size = entry.value;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final cubit = PalmaresCubit(_Repo());
        await tester.runAsync(
          () => cubit.load(const PalmaresQuery(classroomId: 'c')),
        );
        await tester.pumpWidget(
          BlocProvider.value(
            value: cubit,
            child: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(scale),
                disableAnimations: true,
              ),
              child: MaterialApp(
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                locale: const Locale('fr'),
                home: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: PalmaresZone(onChangeClass: () {}),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Imprimer le palmarès'), findsOneWidget);
        await tester.runAsync(cubit.close);
      });
    }
  }
}
