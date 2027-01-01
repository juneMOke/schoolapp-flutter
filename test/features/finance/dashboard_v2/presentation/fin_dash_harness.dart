import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_dashboard_model.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_journal_models.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_dashboard_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_page.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_catalog_cubit.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class FinYears
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class FinCatalog extends MockCubit<RecoveryCatalogState>
    implements RecoveryCatalogCubit {}

Map<String, dynamic> finFixture(String name) =>
    jsonDecode(
          File('test/fixtures/finance/dashboard_v2/$name').readAsStringSync(),
        )
        as Map<String, dynamic>;

FinDashboard finDashboardFixture() => FinDashboardModel.fromJson(
  finFixture('fin_dashboard_response.json'),
).toEntity();

FinJournalPage finJournalFixture() => FinJournalPageModel.fromJson(
  finFixture('fin_journal_page_response.json'),
).toEntity();

/// Un dépôt qui répond tout de suite, ou par l'échec qu'on lui donne.
class FinFakeRepository implements FinDashboardRepository {
  Either<Failure, FinDashboard> Function() dashboardAnswer = () =>
      Right(finDashboardFixture());
  Either<Failure, FinJournalPage> Function() journalAnswer = () =>
      Right(finJournalFixture());
  final dashboardCalls = <(String, FinDashWindow)>[];
  final journalCalls = <(FinDashWindow, FinJournalFilter, int)>[];

  @override
  Future<Either<Failure, FinDashboard>> dashboard(
    String academicYearId,
    FinDashWindow window,
  ) async {
    dashboardCalls.add((academicYearId, window));
    return dashboardAnswer();
  }

  @override
  Future<Either<Failure, FinJournalPage>> journal(
    String academicYearId,
    FinDashWindow window,
    FinJournalFilter filter, {
    required int page,
    required int size,
  }) async {
    journalCalls.add((window, filter, page));
    return journalAnswer();
  }

  @override
  Future<Either<Failure, CashReportFile>> export(
    FinDashWindow window,
    FinJournalFilter filter,
    CashReportFormat format,
  ) async => const Left(NetworkFailure('hors ligne'));
}

const finYearState = AcademicYearContextState(
  status: AcademicYearContextLoadStatus.success,
  context: AcademicYearContext(
    academicYear: AcademicYear(id: 'y1', name: '2026-2027', current: true),
    schoolLevelGroups: [],
  ),
);

/// Monte la page SANS année posée : elle doit la demander elle-même.
class FinDashHarness {
  final FinYears years = FinYears();
  final FinCatalog catalog = FinCatalog();
  final FinFakeRepository repository = FinFakeRepository();
  late final FinDashboardCubit dashboard = FinDashboardCubit(repository);
  late final FinJournalCubit journal = FinJournalCubit(repository);
  final StreamController<AcademicYearContextState> yearStream =
      StreamController.broadcast();

  FinDashHarness() {
    const initial = AcademicYearContextState(
      status: AcademicYearContextLoadStatus.initial,
    );
    whenListen(years, yearStream.stream, initialState: initial);
    when(() => catalog.state).thenReturn(const RecoveryCatalogState());
    when(() => catalog.load(any())).thenAnswer((_) async {});
  }

  /// La réponse du contexte d'année à la demande de la page.
  void answerYear() {
    when(() => years.state).thenReturn(finYearState);
    yearStream.add(finYearState);
  }

  Widget app({Widget child = const FinDashPage()}) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: MultiBlocProvider(
        providers: [
          BlocProvider<AcademicYearContextBloc>.value(value: years),
          BlocProvider<RecoveryCatalogCubit>.value(value: catalog),
          BlocProvider.value(value: dashboard),
          BlocProvider.value(value: journal),
        ],
        child: TightTextTheme(child: child),
      ),
    ),
  );

  Future<void> dispose() async {
    await yearStream.close();
    await dashboard.close();
    await journal.close();
  }
}
