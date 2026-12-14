import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_overview_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_address.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_head.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../dashboard_v2/enrollment_dashboard_v2_fixtures.dart';

class _MockRepo extends Mock implements EnrollmentDashboardRepository {}

Future<EnrollmentOverviewCubit> _cubit({
  bool cached = false,
  Failure? failure,
}) async {
  final repo = _MockRepo();
  final overview = EnrollmentOverviewWire.fromJson(overviewJson());
  when(() => repo.overview(any())).thenAnswer(
    (_) async => failure != null
        ? Left(failure)
        : Right(cached ? overview.cached() : overview),
  );
  when(() => repo.deviceDrafts(any())).thenAnswer((_) async => 2);
  final cubit = EnrollmentOverviewCubit(repo);
  await cubit.load('ay-26');
  return cubit;
}

Future<void> _pump(
  WidgetTester tester,
  EnrollmentOverviewCubit cubit, {
  required Size size,
  double textScale = 1,
  InsTdbView view = InsTdbView.overview,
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
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, c) => InsTdbHead(
                  layout: InsTdbBannerLayout.of(
                    receivedWidth: c.maxWidth,
                    windowHeight: size.height,
                  ),
                  narrow: c.maxWidth < 760,
                  view: view,
                  onView: (_) {},
                  onRetry: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => registerFallbackValue(''));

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

  for (final size in formats) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient à ${size.width.toInt()}×${size.height.toInt()}, '
          'texte ×$scale', (tester) async {
        await _pump(tester, await _cubit(), size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        // L'effectif, et le compteur de l'onglet Élèves dès 760.
        expect(find.text('203'), findsWidgets);
      });
    }
  }

  testWidgets('les jauges et les pastilles disent les chiffres du serveur', (
    tester,
  ) async {
    await _pump(tester, await _cubit(), size: const Size(1440, 900));
    expect(find.text('48 %'), findsOneWidget);
    expect(find.text('32 %'), findsOneWidget);
    expect(find.text('88 %'), findsOneWidget);
    expect(find.text('25 dossiers à compléter'), findsOneWidget);
    expect(find.textContaining('aujourd’hui'), findsOneWidget);
    // Le module de réinscription : trois onglets, le compteur dès 760.
    expect(find.text('Réinscription'), findsOneWidget);
    expect(find.text('Vue d’ensemble'), findsOneWidget);
  });

  testWidgets('en étroit : « Ensemble », sans compteur', (tester) async {
    await _pump(tester, await _cubit(), size: const Size(360, 740));
    expect(find.text('Ensemble'), findsOneWidget);
    expect(find.text('Vue d’ensemble'), findsNothing);
  });

  testWidgets('la photo hors ligne est datée', (tester) async {
    await _pump(
      tester,
      await _cubit(cached: true),
      size: const Size(1440, 900),
    );
    expect(find.textContaining('Hors ligne · chiffres du'), findsOneWidget);
  });

  testWidgets('sans chiffres, l’erreur partagée', (tester) async {
    await _pump(
      tester,
      await _cubit(failure: const ServerFailure('500')),
      size: const Size(1440, 900),
    );
    expect(find.text('203'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('le lecteur d’écran entend un résumé et les onglets', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, await _cubit(), size: const Size(1440, 900));
    expect(
      find.bySemanticsLabel(RegExp(r'^203 élèves inscrits pour l’année')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Élèves, 203'), findsOneWidget);
    handle.dispose();
  });
}
