import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/boutique/data/ticket/sale_ticket_composer.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_sale_detail_use_case.dart';
import 'package:school_app_flutter/features/boutique/presentation/bloc/sale_receipt_watch_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_student_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/pages/boutique_pos_page.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_list_item.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_local_enrollments_use_case.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'pos_harness.dart';

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockAuth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSearch extends Mock implements SearchLocalEnrollmentsUseCase {}

class _MockDetail extends Mock implements GetBoutiqueSaleDetailUseCase {}

LocalEnrollmentListItem _student(int i, String classroom, String level) =>
    LocalEnrollmentListItem(
      enrollmentId: 'enr-$i',
      studentId: 'elv-$i',
      firstName: const ['Daniel', 'Grâce', 'Éric'][i % 3],
      lastName: const ['Kabongo', 'Mwepu', 'Ilunga', 'Banza'][i % 4],
      surname: 'Mwamba',
      dateOfBirth: '2015-01-01',
      gender: OfflineGender.male,
      enrollmentType: EnrollmentType.newEnrollment,
      status: OfflineEnrollmentStatus.completed,
      enrollmentDate: '2026-09-01',
      syncState: SyncState.synced,
      schoolLevelId: level,
      schoolLevelName: level == 'lvl-6' ? '6e année' : '7e CTEB',
      classroomName: classroom,
    );

/// La page entière, sans routeur, sur les dépendances de [PosHarness].
class PosPageHarness {
  final pos = PosHarness();
  final _year = _MockYear();
  final _years = StreamController<AcademicYearContextState>.broadcast();
  final _auth = _MockAuth();
  final _search = _MockSearch();
  final _detail = _MockDetail();

  /// [permissions] : les droits du compte, tels que le jeton les porte.
  PosPageHarness({
    required Database db,
    List<String> permissions = const ['boutique.sale.write', 'editique.write'],
  }) {
    whenListen(
      _year,
      _years.stream,
      initialState: const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: AcademicYear(
            id: 'ay-1',
            name: '2026–2027',
            current: true,
          ),
          schoolLevelGroups: [
            SchoolLevelGroupBundle(
              group: SchoolLevelGroup(id: 'g', name: 'Primaire', code: 'P'),
              levels: [
                SchoolLevel(
                  id: 'lvl-6',
                  name: '6e année',
                  code: 'P6',
                  displayOrder: 6,
                  splitIntoClassrooms: true,
                ),
                SchoolLevel(
                  id: 'lvl-7',
                  name: '7e CTEB',
                  code: 'C7',
                  displayOrder: 7,
                  splitIntoClassrooms: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
    whenListen(
      _auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState(
        status: AuthStatus.authenticated,
        permissions: permissions,
      ),
    );
    when(() => _search.currentYearEnrolled(academicYearId: 'ay-1')).thenAnswer(
      (_) async => Right([
        _student(0, '6e A', 'lvl-6'),
        _student(1, '6e B', 'lvl-6'),
        _student(2, '7e CTEB', 'lvl-7'),
      ]),
    );
    when(() => _detail(any())).thenAnswer(
      (_) async => const Left(StorageFailure('pas encore numérotée')),
    );
    _set<PosCubit>(() => getIt.registerFactory<PosCubit>(pos.cubit));
    _set<PosStudentCubit>(
      () => getIt.registerFactoryParam<PosStudentCubit, String, void>(
        (year, _) => PosStudentCubit(search: _search, academicYearId: year),
      ),
    );
    _set<SaleReceiptWatchCubit>(
      () => getIt.registerFactory<SaleReceiptWatchCubit>(
        () => SaleReceiptWatchCubit(_detail),
      ),
    );
    _set<SaleTicketComposer>(
      () => getIt.registerFactory<SaleTicketComposer>(
        () => SaleTicketComposer(db),
      ),
    );
  }

  /// Le retour du réseau redemande l'année : elle repasse par `loading`.
  Future<void> reloadYear(WidgetTester tester) async {
    _years.add(
      _year.state.copyWith(status: AcademicYearContextLoadStatus.loading),
    );
    await tester.pump();
    await tester.pump();
  }

  static void _set<T extends Object>(void Function() register) {
    if (getIt.isRegistered<T>()) getIt.unregister<T>();
    register();
  }

  Future<void> pump(
    WidgetTester tester, {
    required Size window,
    double textScale = 1,
    bool still = true,
  }) async {
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AcademicYearContextBloc>.value(value: _year),
          BlocProvider<AuthBloc>.value(value: _auth),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          // Au-dessus du navigateur : les popins suivent le même réglage.
          builder: (context, child) => MediaQuery(
            data: MediaQueryData(
              size: window,
              disableAnimations: still,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: const Scaffold(body: BoutiquePosPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void dispose() {
    getIt.unregister<PosCubit>();
    getIt.unregister<PosStudentCubit>();
    getIt.unregister<SaleReceiptWatchCubit>();
    getIt.unregister<SaleTicketComposer>();
  }
}
