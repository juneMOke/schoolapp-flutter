import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_book_refusal.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _Repo implements TabletEnrollmentRepository {
  TabletEnrollment? stored;
  Either<Failure, TabletEnrollment> next = Left(
    ReceiptBookRefusalFailure(ReceiptBookRefusal.deviceIdConflict),
  );

  @override
  Future<TabletEnrollment?> current() async => stored;

  @override
  Future<Either<Failure, TabletEnrollment>> enroll(String label) async => next;

  int reenrolled = 0;

  @override
  Future<Either<Failure, TabletEnrollment>> reenroll(String label) async {
    reenrolled++;
    stored = null;
    return next;
  }

  @override
  Future<void> markRevoked(DateTime at) async {}

  @override
  Future<List<int>?> sign(List<int> message) async => null;
}

void main() {
  Future<void> pump(WidgetTester tester, _Repo repo) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider(
              create: (_) => TabletEnrollmentCubit(repo)..load(),
              child: const TabletEnrollmentSection(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('enregistrée : la caisse et son code', (tester) async {
    final repo = _Repo()
      ..stored = const TabletEnrollment(
        deviceId: 'd',
        code: 'C2',
        label: 'Caisse du hall',
        generation: 0,
      );
    await pump(tester, repo);
    expect(find.textContaining('C2'), findsOneWidget);
    expect(find.text('Enregistrer cette tablette'), findsNothing);
  });

  testWidgets('refus nommé : la cause est dite', (tester) async {
    final repo = _Repo();
    await pump(tester, repo);
    await tester.enterText(find.byType(TextField), 'Caisse du hall');
    await tester.pump();
    await tester.tap(find.text('Enregistrer cette tablette'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('tablet-enrollment-failure')),
      findsOneWidget,
    );
    expect(find.textContaining('nouveau code de caisse'), findsOneWidget);
  });

  testWidgets('succès : la tablette passe enregistrée', (tester) async {
    final repo = _Repo()
      ..next = const Right(
        TabletEnrollment(
          deviceId: 'd',
          code: 'C3',
          label: 'Bureau',
          generation: 0,
        ),
      );
    await pump(tester, repo);
    await tester.enterText(find.byType(TextField), 'Bureau');
    await tester.pump();
    await tester.tap(find.text('Enregistrer cette tablette'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tablet-enrolled')), findsOneWidget);
  });

  testWidgets('révoquée : dit-le, et la direction la réenregistre', (
    tester,
  ) async {
    final repo = _Repo()
      ..stored = TabletEnrollment(
        deviceId: 'd',
        code: 'C2',
        label: 'Caisse du hall',
        generation: 0,
        revokedAt: DateTime.utc(2026, 12, 4, 9),
      )
      ..next = const Right(
        TabletEnrollment(
          deviceId: 'd2',
          code: 'C5',
          label: 'Caisse du hall',
          generation: 1,
        ),
      );
    await pump(tester, repo);
    expect(find.byKey(const ValueKey('tablet-revoked')), findsOneWidget);
    expect(find.byKey(const ValueKey('tablet-enrolled')), findsNothing);
    await tester.enterText(find.byType(TextField), 'Caisse du hall');
    await tester.pump();
    await tester.tap(find.text('Réenregistrer cette tablette'));
    await tester.pumpAndSettle();
    expect(repo.reenrolled, 1);
    expect(find.textContaining('C5'), findsOneWidget);
  });

  testWidgets('id déjà pris : le geste devient « Réenregistrer »', (
    tester,
  ) async {
    final repo = _Repo();
    await pump(tester, repo);
    await tester.enterText(find.byType(TextField), 'Caisse du hall');
    await tester.pump();
    await tester.tap(find.text('Enregistrer cette tablette'));
    await tester.pumpAndSettle();
    expect(find.text('Réenregistrer cette tablette'), findsOneWidget);
  });
}
