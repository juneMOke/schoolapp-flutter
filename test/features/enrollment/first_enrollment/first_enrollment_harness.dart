import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/usecases/load_first_enrollment_use_case.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_selection_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_rights.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/pages/first_enrollment_body.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_row_actions.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_search_fields.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'first_enrollment_fixtures.dart';

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockLoad extends Mock implements LoadFirstEnrollmentUseCase {}

/// Le corps de la page (A → E) sur des lignes simulées, à une largeur de
/// page donnée. Sans `AuthBloc`, tous les droits sont accordés.
class FirstEnrollmentHarness {
  final year = _MockYear();
  final load = _MockLoad();
  late FirstEnrollmentListCubit cubit;
  final selection = FirstEnrollmentSelectionCubit();
  final highlight = FirstEnrollmentHighlight();
  final controllers = FeSearchControllers();
  final opened = <FirstEnrollmentRow>[];
  final discarded = <FirstEnrollmentRow>[];

  FirstEnrollmentHarness() {
    whenListen(
      year,
      const Stream<AcademicYearContextState>.empty(),
      initialState: AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: const AcademicYear(
            id: 'ay',
            name: '2026–2027',
            current: true,
          ),
          schoolLevelGroups: demoGroups,
        ),
      ),
    );
    cubit = FirstEnrollmentListCubit(
      load,
      schoolToday: () => DateTime(2026, 9, 5),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required Size window,
    double received = 0,
    double textScale = 1,
    List<FirstEnrollmentRow>? rows,
    FirstEnrollmentQuery query = const FirstEnrollmentQuery(),
    FirstEnrollmentRights rights = FirstEnrollmentRights.all,
    bool motion = false,
  }) async {
    when(() => load('ay')).thenAnswer(
      (_) async => Right(FirstEnrollmentSnapshot(rows: rows ?? demoRows())),
    );
    cubit.apply(query);
    await tester.runAsync(() => cubit.load('ay'));
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final width = received == 0 ? window.width : received;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: MediaQuery(
          data: MediaQueryData(
            size: window,
            disableAnimations: !motion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<AcademicYearContextBloc>.value(value: year),
                BlocProvider.value(value: cubit),
                BlocProvider.value(value: selection),
              ],
              child: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: FirstEnrollmentBody(
                      rights: rights,
                      controllers: controllers,
                      onQuery: cubit.apply,
                      onNewEnrollment: rights.canEnroll ? () {} : null,
                      onEnrollThis: rights.canEnroll ? () {} : null,
                      highlight: highlight,
                      today: DateTime(2026, 9, 5),
                      callbacks: FeRowCallbacks(
                        onOpen: opened.add,
                        onPrint: rights.canPrint ? (_) {} : null,
                        onDeactivate: rights.canSuspend ? (_) {} : null,
                        onDiscard: rights.canEnroll ? discarded.add : null,
                        canResume: rights.canEnroll,
                      ),
                    ),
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

  Future<void> dispose() async {
    await cubit.close();
    await selection.close();
    highlight.dispose();
    controllers.dispose();
  }
}
