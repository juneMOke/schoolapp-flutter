import 'package:dartz/dartz.dart';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/cash_registers_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_registers_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/registers_screen.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/register_card.dart';

class _MockRepository extends Mock implements CashRegistersRepository {}

Future<void> _pump(
  WidgetTester tester, {
  required Either<Failure, List<RegisterConfig>> list,
  bool promoter = true,
  void Function()? onCreate,
  ValueChanged<RegisterConfig>? onAdjust,
  ValueChanged<String>? onSeeDay,
  bool online = true,
}) async {
  final repo = _MockRepository();
  when(() => repo.list()).thenAnswer((_) async => list);
  await tester.pumpWidget(
    treasuryHost(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CashRegistersCubit(repo)..load()),
          BlocProvider(create: (_) => loadedOverviewCubit()),
        ],
        child: RegistersScreen(
          online: online,
          onCreate: promoter ? (onCreate ?? () {}) : null,
          onAdjust: promoter ? (onAdjust ?? (_) {}) : null,
          onSeeDay: onSeeDay,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testAtReferenceFormats('deux caisses, dont une clôturée avec écart', (
    tester,
    _,
  ) async {
    await _pump(
      tester,
      list: Right([
        usdConfig,
        configOf(
          cdfRegister,
          balanceInCents: 344500000,
          todayClosure: closedWithGap,
        ),
      ]),
    );
    expect(find.text('Configuration des caisses'), findsOneWidget);
    expect(find.text('4 820,00 \$'), findsOneWidget);
  });

  testWidgets('les montants s écrivent exacts, CDF sans décimales', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    await _pump(tester, list: Right([usdConfig, cdfConfig]));
    expect(find.text('3 450 000 FC'), findsOneWidget);
    // Montant d'ouverture de la caisse CDF : 75 000 000 centimes.
    expect(find.text('750 000 FC'), findsOneWidget);
  });

  testWidgets('les deux caisses existent : plus de « Nouvelle caisse »', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    await _pump(tester, list: Right([usdConfig, cdfConfig]));
    expect(find.text('Nouvelle caisse'), findsNothing);
  });

  testWidgets('une devise sans caisse : bouton d en-tête ET tuile « + »', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    var opened = 0;
    await _pump(tester, list: Right([usdConfig]), onCreate: () => opened++);
    expect(find.text('Nouvelle caisse'), findsNWidgets(2));
    await tester.tap(find.text('Nouvelle caisse').last);
    expect(opened, 1);
  });

  testWidgets('Ctrl+N ouvre « Nouvelle caisse » tant qu une devise reste', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    var opened = 0;
    await _pump(tester, list: Right([usdConfig]), onCreate: () => opened++);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(opened, 1);
  });

  testWidgets('les deux caisses existent : Ctrl+N ne fait rien', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    var opened = 0;
    await _pump(
      tester,
      list: Right([usdConfig, cdfConfig]),
      onCreate: () => opened++,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(opened, 0);
  });

  testWidgets('clôturée aujourd hui : l encadré remplace le bouton Ajuster', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    await _pump(
      tester,
      list: Right([
        configOf(
          cdfRegister,
          balanceInCents: 344500000,
          todayClosure: closedWithGap,
        ),
      ]),
    );
    expect(find.text('Ajuster le montant détenu'), findsNothing);
    expect(
      find.text('Clôturée aujourd\'hui : ajustement possible demain'),
      findsOneWidget,
    );
    // La sous-ligne lit l'heure de l'école et l'écart signé.
    expect(
      find.text('déclaré à la clôture de 17:45 · écart −5 000 FC'),
      findsOneWidget,
    );
  });

  testWidgets(
    'hors promoteur : aucun geste, l encadré « Consultation seule »',
    (tester) async {
      setTestWindow(tester, const Size(1280, 900));
      await _pump(tester, list: Right([usdConfig]), promoter: false);
      expect(find.text('Ajuster le montant détenu'), findsNothing);
      expect(find.text('Nouvelle caisse'), findsNothing);
      expect(
        find.textContaining('Consultation seule : seul le promoteur'),
        findsOneWidget,
      );
    },
  );

  testWidgets('aucune caisse : l état vide propose de créer', (tester) async {
    setTestWindow(tester, const Size(1280, 900));
    await _pump(tester, list: const Right([]));
    expect(find.text('Aucune caisse'), findsOneWidget);
    expect(find.text('Créer une caisse'), findsOneWidget);
  });

  testWidgets('403 : jamais « Réessayer »', (tester) async {
    setTestWindow(tester, const Size(1280, 900));
    await _pump(tester, list: const Left(UnauthorizedFailure()));
    expect(find.text('Accès refusé'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('« Nouvelle » sur une caisse de moins de 7 jours seulement', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    await _pump(tester, list: Right([usdConfig, cdfConfig]));
    expect(find.text('Nouvelle'), findsOneWidget);
  });

  testAtReferenceFormats('avec historique et lien vers la journée', (
    tester,
    _,
  ) async {
    await _pump(
      tester,
      onSeeDay: (_) {},
      list: Right([
        configOf(
          usdRegister,
          last8Days: [
            for (var i = 0; i < 8; i++)
              DayBalance(
                day: DateTime(2026, 10, 13 + i),
                balanceInCents: 470000 + i * 2000,
                closed: true,
              ),
          ],
        ),
        cdfConfig,
      ]),
    );
    expect(find.text('Voir la journée de cette caisse'), findsNWidgets(2));
  });

  testWidgets('le lien ouvre la journée de la caisse', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    final opened = <String>[];
    await _pump(tester, onSeeDay: opened.add, list: Right([usdConfig]));
    await tester.tap(find.text('Voir la journée de cette caisse'));
    expect(opened, ['reg-usd']);
  });

  testWidgets('hors ligne : tout se lit, créer et ajuster sont grisés', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    var gestures = 0;
    await _pump(
      tester,
      online: false,
      onCreate: () => gestures++,
      onAdjust: (_) => gestures++,
      list: Right([usdConfig]),
    );
    expect(find.text('Nouvelle caisse'), findsNWidgets(2));
    await tester.tap(find.text('Nouvelle caisse').last, warnIfMissed: false);
    await tester.tap(find.text('Ajuster le montant détenu'));
    expect(gestures, 0);
  });

  testWidgets('une pastille par devise, et la tuile dit celle qui manque', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, list: Right([usdConfig]));
    expect(find.text('\$ 1 caisse en dollars'), findsOneWidget);
    expect(find.text('FC 0 caisse en francs'), findsOneWidget);
    expect(find.text('en francs congolais'), findsOneWidget);
  });

  testWidgets('deux caisses gardent la largeur d une colonne sur trois', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1148, 1400));
    await _pump(tester, list: Right([usdConfig, cdfConfig]));
    expect(tester.getSize(find.byType(RegisterCard).first).width, 372);
  });
}
