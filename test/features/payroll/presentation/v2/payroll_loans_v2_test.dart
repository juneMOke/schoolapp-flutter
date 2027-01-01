import 'dart:typed_data';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_advances_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_location.dart';

import '../../../../test_helpers/reference_formats.dart';
import 'payroll_v2_fixtures.dart';
import 'payroll_v2_harness.dart';

class _MockConnectivity extends Mock implements ConnectivityService {}

/// RH · Paie ▸ Avances & prêts (v2) : le circuit de dépense, le registre,
/// l'échéancier et la reconnaissance de dette.
void main() {
  const treasurer = [
    Perm.hrPayRead,
    Perm.hrPayWrite,
    Perm.expenseWrite,
    Perm.expensePay,
  ];
  const direction = [Perm.hrPayRead, Perm.hrPayManage, Perm.expenseDecide];
  const print = 'Reconnaissance de dette';

  Future<PayrollV2Bench> open(
    WidgetTester tester, {
    Either<Failure, PayrollSnapshot>? snapshot,
    String query = '',
    Size? size = const Size(1440, 2200),
    List<Perm> permissions = treasurer,
    bool online = true,
  }) async {
    if (size != null) setTestWindow(tester, size);
    final b = PayrollV2Bench(
      snapshot: snapshot ?? Right(PayrollV2School.snapshot()),
      book: Right(PayrollV2School.book()),
    );
    await b.pump(
      tester,
      const PayrollAdvancesLocation(child: PayrollAdvancesScreen()),
      subMenuId: MenuConstants.hrPayrollAdvancesId,
      query: query,
      permissions: permissions,
      online: online,
    );
    return b;
  }

  Finder named(String name) => find.textContaining(name, findRichText: true);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final (role, permissions) in [
    ('économe', treasurer),
    ('direction', direction),
  ]) {
    testAtReferenceFormats('la page tient ($role)', (tester, format) async {
      await open(tester, size: null, permissions: permissions);
      expect(find.text('Avances & prêts'), findsOneWidget);
      expect(find.text('Dans le circuit de dépense · 2'), findsOneWidget);
    });
  }

  testAtReferenceFormats('toutes, demandes refusées comprises', (
    tester,
    format,
  ) async {
    await open(tester, size: null, query: '?filtre=all');
    expect(find.text('Une avance est déjà en cours'), findsOneWidget);
  });

  testAtReferenceFormats('la nouvelle demande tient', (tester, format) async {
    await open(tester, size: null);
    await tap(tester, find.text('Nouvelle demande'));
    expect(find.text('Demander une avance sur salaire'), findsOneWidget);
    await tap(tester, find.text('Prêt'));
    expect(find.text('Demander un prêt au personnel'), findsOneWidget);
    expect(find.text('Sur 2 mois'), findsOneWidget);
    // Le virement se demande aussi (Q11).
    expect(find.text('Virement'), findsOneWidget);
  });

  testAtReferenceFormats("l'échéancier tient", (tester, format) async {
    await open(tester, size: null);
    await tap(tester, named('KALALA MUTOMBO').last);
    expect(find.text('Échéancier'), findsWidgets);
    expect(find.text('Voir dans Avances & prêts'), findsNothing);
    expect(find.text(print), findsWidgets);
  });

  testWidgets('les tuiles et les filtres disent les mêmes nombres', (
    tester,
  ) async {
    await open(tester);
    expect(find.textContaining('6 demandes'), findsOneWidget);
    expect(find.text('2 en cours de remboursement'), findsOneWidget);
    expect(find.text('1–2 sur 2'), findsOneWidget);
    expect(
      find.text('1 à valider par la direction · 1 à décaisser par la caisse'),
      findsOneWidget,
    );
  });

  testWidgets('la direction tranche, l économe décaisse', (tester) async {
    await open(tester, permissions: direction);
    expect(find.text('Approuver'), findsOneWidget);
    expect(find.text('Refuser'), findsOneWidget);
    expect(find.text('Attend la caisse'), findsOneWidget);
    expect(find.text('Nouvelle demande'), findsNothing);
  });

  testWidgets('la lecture seule attend et consulte', (tester) async {
    await open(tester, permissions: reader);
    expect(find.text('Attend la direction'), findsOneWidget);
    expect(find.text('Attend la caisse'), findsOneWidget);
    expect(find.text('Décaisser'), findsNothing);
    expect(find.text('Nouvelle demande'), findsNothing);
    // Le document se lit sous hr.pay.read.
    expect(find.text(print), findsOneWidget);
  });

  testWidgets('la recherche filtre, puis se vide', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(EditableText).first, 'zzz');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Rien dans ce filtre'), findsOneWidget);
    expect(find.textContaining('« zzz »'), findsOneWidget);
    await tap(tester, find.text('Tout afficher'));
    expect(named('KALALA MUTOMBO'), findsWidgets);
  });

  testWidgets('aucune demande : la première se dépose d ici', (tester) async {
    await open(tester, snapshot: const Right(PayrollSnapshot.empty));
    expect(find.text('Aucune avance ni prêt'), findsOneWidget);
    expect(find.text('Déposer une demande'), findsOneWidget);
  });

  testWidgets('une lecture en échec propose de réessayer', (tester) async {
    await open(tester, snapshot: const Left(StorageFailure('x')));
    expect(find.text('Avances & prêts'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  group('la reconnaissance de dette', () {
    testWidgets('une demande à valider ne s imprime pas encore', (
      tester,
    ) async {
      await open(tester);
      // Une seule : celle de la demande approuvée.
      expect(find.text(print), findsOneWidget);
    });

    testWidgets('se demande au serveur pour la dépense', (tester) async {
      final b = await open(tester);
      when(
        () => b.payslips.debtAcknowledgment('e-7'),
      ).thenAnswer((_) async => const Left(NetworkFailure('x')));
      await tap(tester, find.text(print));
      verify(() => b.payslips.debtAcknowledgment('e-7')).called(1);
      expect(
        find.text("La reconnaissance de dette s'imprime en ligne."),
        findsOneWidget,
      );
    });

    testWidgets('un refus du serveur se dit en clair', (tester) async {
      final b = await open(tester);
      when(() => b.payslips.debtAcknowledgment('e-7')).thenAnswer(
        (_) async => const Left(
          ApiValidationFailure(
            code: ApiErrorCode.unprocessable,
            detailCode: 'DEBT_ACKNOWLEDGMENT_UNAVAILABLE',
          ),
        ),
      );
      await tap(tester, find.text(print));
      expect(
        find.textContaining('une fois la demande approuvée'),
        findsOneWidget,
      );
    });

    testWidgets('s ouvre dans le lecteur', (tester) async {
      final b = await open(tester);
      when(() => b.payslips.debtAcknowledgment('e-7')).thenAnswer(
        (_) async => Right(Uint8List.fromList('%PDF-1.4'.codeUnits)),
      );
      await tester.ensureVisible(find.text(print));
      await tester.tap(find.text(print));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(print), findsWidgets);
      expect(find.textContaining('DEP-AV-0007'), findsWidgets);
    });

    testWidgets('hors réseau, elle attend', (tester) async {
      final connectivity = _MockConnectivity();
      when(connectivity.isOnline).thenAnswer((_) async => false);
      when(
        () => connectivity.onStatusChange,
      ).thenAnswer((_) => const Stream.empty());
      GetIt.instance.registerFactory<NetworkStatusCubit>(
        () => NetworkStatusCubit(connectivity),
      );
      addTearDown(() => GetIt.instance.unregister<NetworkStatusCubit>());
      final b = await open(tester, online: false);
      await tester.tap(find.text(print), warnIfMissed: false);
      await tester.pumpAndSettle();
      verifyNever(() => b.payslips.debtAcknowledgment(any()));
      expect(
        find.text("La reconnaissance de dette s'imprime en ligne."),
        findsOneWidget,
      );
    });
  });

  const pages = [
    (Size(360, 2300), 1.0),
    (Size(360, 2900), 1.3),
    (Size(800, 1400), 1.0),
    (Size(1280, 1050), 1.0),
    (Size(1440, 1050), 1.0),
  ];
  captureAt('av-page', pages, (tester) => open(tester, size: null));
  captureAt(
    'av-direction',
    const [(Size(1280, 1050), 1.0)],
    (tester) =>
        open(tester, size: null, permissions: direction, query: '?filtre=all'),
  );
  const window = [(Size(360, 740), 1.0), (Size(1280, 900), 1.0)];
  captureAt('av-demande', window, (tester) async {
    await open(tester, size: null);
    await tap(tester, find.text('Nouvelle demande'));
    await tap(tester, find.text('Prêt'));
  });
  captureAt('av-echeancier', window, (tester) async {
    await open(tester, size: null);
    await tap(tester, named('KALALA MUTOMBO').last);
  });
}
