import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablets_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../test_helpers/reference_formats.dart';

class _Registry implements SchoolTabletsRepository {
  Either<Failure, List<SchoolTablet>> listed = Right([
    SchoolTablet(
      id: 'd1',
      code: 'C1',
      label: 'Caisse du hall',
      enrolledAt: DateTime.utc(2026, 12, 3, 9),
    ),
    SchoolTablet(
      id: 'd2',
      code: 'C2',
      label: 'Bureau de la direction',
      enrolledAt: DateTime.utc(2026, 12, 3, 9),
    ),
    SchoolTablet(
      id: 'd0',
      code: 'C3',
      label: 'Ancienne caisse',
      enrolledAt: DateTime.utc(2026, 11, 3, 9),
      revokedAt: DateTime.utc(2026, 11, 20, 9),
    ),
  ]);
  String? revokedReason;

  @override
  Future<Either<Failure, List<SchoolTablet>>> list() async => listed;

  @override
  Future<Either<Failure, SchoolTablet>> revoke(String id, String reason) async {
    revokedReason = reason;
    return Right(
      SchoolTablet(
        id: id,
        code: 'C1',
        label: 'Caisse du hall',
        revokedAt: DateTime.utc(2026, 12, 4, 10),
      ),
    );
  }
}

class _Own implements TabletEnrollmentRepository {
  @override
  Future<TabletEnrollment?> current() async => const TabletEnrollment(
    deviceId: 'd2',
    code: 'C2',
    label: 'Bureau de la direction',
    generation: 0,
  );
  @override
  Future<void> markRevoked(DateTime at) async {}
  @override
  Future<Either<Failure, TabletEnrollment>> enroll(String label) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, TabletEnrollment>> reenroll(String label) =>
      throw UnimplementedError();
  @override
  Future<List<int>?> sign(List<int> message) async => null;
}

void main() {
  Future<void> pump(WidgetTester tester, _Registry registry) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider(
              create: (_) => SchoolTabletsCubit(registry, _Own())..load(),
              child: const SchoolTabletsSection(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testAtReferenceFormats('le registre tient sur le format', (
    tester,
    format,
  ) async {
    await pump(tester, _Registry());
    expect(find.text('C1 · Caisse du hall'), findsOneWidget);
    expect(find.byKey(const ValueKey('school-tablet-own')), findsOneWidget);
    // Deux en service, une révoquée : deux gestes « Révoquer ».
    expect(find.text('Révoquer'), findsNWidgets(2));
    expect(find.text('Révoquée'), findsOneWidget);
  });

  testWidgets('révoquer : motif exigé, puis la ligne passe révoquée', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1600));
    final registry = _Registry();
    await pump(tester, registry);
    await tester.tap(find.text('Révoquer').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('revoke-own-warning')), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'Tablette perdue');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Révoquer').last);
    await tester.pumpAndSettle();
    expect(registry.revokedReason, 'Tablette perdue');
    expect(find.text('Révoquée'), findsNWidgets(2));
    expect(find.text('Révoquer'), findsOneWidget);
  });

  testWidgets('cette tablette : la modale prévient', (tester) async {
    setTestWindow(tester, const Size(1280, 1600));
    await pump(tester, _Registry());
    await tester.tap(find.text('Révoquer').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('revoke-own-warning')), findsOneWidget);
  });

  testWidgets('403 : jamais « Réessayer »', (tester) async {
    setTestWindow(tester, const Size(1280, 1600));
    final registry = _Registry()
      ..listed = const Left(UnauthorizedFailure('refusé'));
    await pump(tester, registry);
    expect(find.text('Réessayer'), findsNothing);
    expect(find.textContaining('direction'), findsOneWidget);
  });
}
