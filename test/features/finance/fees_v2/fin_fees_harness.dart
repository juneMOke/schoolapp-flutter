import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_request.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/pages/fin_fees_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'fake_fee_schedule_repository.dart';
import 'fee_schedule_fixture.dart';

/// L'année, servie seulement quand la page la demande.
class _YearRepository implements AcademicYearContextRepository {
  int requests = 0;

  @override
  Future<Either<Failure, AcademicYearContext>> loadCurrentContext() async {
    requests++;
    return Right(
      AcademicYearContext(
        academicYear: demoYear,
        schoolLevelGroups: demoCycles,
      ),
    );
  }

  @override
  Future<Either<Failure, AcademicYearContext?>> loadPreviousContext() async =>
      const Right(null);

  @override
  Future<void> markSchoolLevelSplit(String schoolLevelId) async {}
}

/// La page entière sur un dépôt en mémoire. L'année n'est PAS préchargée :
/// le bloc part « initial » et ne répond qu'à la demande de la page.
class FinFeesHarness {
  final years = _YearRepository();
  late final year = AcademicYearContextBloc(repository: years);
  final repo = FakeFeeScheduleRepository();

  FinFeesHarness() {
    final getIt = GetIt.instance;
    getIt.registerFactory<FinFeesCubit>(
      () => FinFeesCubit(repo, now: () => DateTime.utc(2026, 9, 5, 9)),
    );
    getIt.registerFactoryParam<FeeEditorCubit, FeeEditorRequest, void>(
      (r, _) => FeeEditorCubit(repo, r, newId: () => 'fi-new'),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required Size window,
    double textScale = 1,
    bool motion = false,
    double keyboard = 0,
  }) async {
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        // Au-dessus du navigateur : la fenêtre d'un frais (route racine)
        // voit la même taille, le même texte et le même clavier.
        builder: (context, child) => MediaQuery(
          data: MediaQueryData(
            size: window,
            disableAnimations: !motion,
            textScaler: TextScaler.linear(textScale),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: BlocProvider<AcademicYearContextBloc>.value(
            value: year,
            child: const TightTextTheme(child: FinFeesPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    final getIt = GetIt.instance;
    await getIt.unregister<FinFeesCubit>();
    await getIt.unregister<FeeEditorCubit>();
    await year.close();
  }
}
