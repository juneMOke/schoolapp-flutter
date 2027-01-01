import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_overview_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_overview_tab.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../dashboard_v2/enrollment_dashboard_v2_fixtures.dart';

class _Repo extends Mock implements EnrollmentDashboardRepository {}

class _Cubit extends EnrollmentOverviewCubit {
  _Cubit(EnrollmentOverviewState initial) : super(_Repo()) {
    emit(initial);
  }

  void show(EnrollmentOverviewState next) => emit(next);
}

EnrollmentOverviewState _empty() {
  final j = overviewJson();
  (j['headcount'] as Map<String, dynamic>)
    ..['total'] = 0
    ..['addedToday'] = 0
    ..['addedThisWeek'] = 0
    ..['girls'] = 0
    ..['boys'] = 0;
  return EnrollmentOverviewState(overview: EnrollmentOverviewWire.fromJson(j));
}

Future<void> _pump(
  WidgetTester tester,
  EnrollmentOverviewState state, {
  Size size = const Size(1280, 800),
  double scale = 1,
  VoidCallback? onOpenFirstRegistration,
}) async {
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
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: BlocProvider<EnrollmentOverviewCubit>(
          create: (_) => _Cubit(state),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: InsTdbOverviewTab(
                compact: size.width < 760,
                onOpen: (_) {},
                onExportClasses: (_) {},
                onPeriod: (_) {},
                onRetryRhythm: () {},
                onOpenFirstRegistration: onOpenFirstRegistration ?? () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('premier chargement : trois panneaux fantômes', (tester) async {
    await _pump(tester, const EnrollmentOverviewState(loading: true));
    expect(find.byType(EteeloSkeletonBox), findsNWidgets(3));
  });

  testWidgets('erreur sans données : rien sous le bandeau', (tester) async {
    await _pump(tester, const EnrollmentOverviewState());
    expect(find.byType(EteeloSkeletonBox), findsNothing);
  });

  // Un 403 à froid laissait les panneaux fantômes battre sous l'erreur (TNRA
  // Inscriptions).
  testWidgets('la première lecture refusée retire les fantômes', (
    tester,
  ) async {
    await _pump(tester, const EnrollmentOverviewState(loading: true));
    final cubit =
        tester
                .element(find.byType(InsTdbOverviewTab))
                .read<EnrollmentOverviewCubit>()
            as _Cubit;
    cubit.show(const EnrollmentOverviewState(failure: ServerFailure('refus')));
    // L'état, puis l'image qui le dessine.
    await tester.pump();
    await tester.pump();
    expect(find.byType(EteeloSkeletonBox), findsNothing);
  });

  for (final size in const [Size(360, 740), Size(1280, 800)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('aucun élève inscrit · ${size.width.toInt()} ×$scale', (
        tester,
      ) async {
        await _pump(tester, _empty(), size: size, scale: scale);
        expect(find.text('Aucun élève inscrit pour l’instant'), findsOneWidget);
        expect(find.textContaining('apparaîtront ici'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('« Première inscription » ouvre le module', (tester) async {
    var opened = 0;
    await _pump(tester, _empty(), onOpenFirstRegistration: () => opened++);
    await tester.tap(find.text('Ouvrir Première inscription'));
    await tester.pump();
    expect(opened, 1);
  });
}
