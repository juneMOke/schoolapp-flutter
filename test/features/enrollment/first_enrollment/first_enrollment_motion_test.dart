import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/usecases/load_first_enrollment_use_case.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';

class _MockLoad extends Mock implements LoadFirstEnrollmentUseCase {}

/// Le mouvement de la liste Première inscription (spec v2.1 §6.2, A14-A16).
void main() {
  Widget app(Widget child, {bool reduced = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  Color? veil(WidgetTester tester) {
    final boxes = tester.widgetList<ColoredBox>(
      find.descendant(
        of: find.byType(EteeloRowFlash),
        matching: find.byType(ColoredBox),
      ),
    );
    return boxes.isEmpty ? null : boxes.first.color;
  }

  group('éclat d’une ligne (M6, M7)', () {
    testWidgets('s’allume, attend la sortie de la popin, puis s’estompe', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const EteeloRowFlash(
            color: AppColors.info,
            trigger: 1,
            child: SizedBox(width: 100, height: 40),
          ),
        ),
      );
      expect(veil(tester)!.a, closeTo(AppDimensions.rowFlashOpacity, 0.01));

      await tester.pump(AppMotion.entrance);
      await tester.pump(AppMotion.rowFlash ~/ 2);
      final mid = veil(tester)!.a;
      expect(mid, greaterThan(0));
      expect(mid, lessThan(AppDimensions.rowFlashOpacity));

      await tester.pump(AppMotion.rowFlash);
      expect(veil(tester), isNull);
    });

    testWidgets('mouvement réduit : aucun éclat (A16)', (tester) async {
      await tester.pumpWidget(
        app(
          const EteeloRowFlash(
            color: AppColors.error,
            trigger: 1,
            child: SizedBox(width: 100, height: 40),
          ),
          reduced: true,
        ),
      );
      expect(veil(tester), isNull);
    });
  });

  testWidgets('une ligne qui sort glisse de 28 px et ne reçoit plus de clic', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      app(
        EteeloRowLeave(
          leaving: true,
          child: TextButton(onPressed: () => taps++, child: const Text('x')),
        ),
      ),
    );
    await tester.pump(AppMotion.rowLeave);
    final shift = tester.widget<Transform>(
      find.descendant(
        of: find.byType(EteeloRowLeave),
        matching: find.byType(Transform),
      ),
    );
    expect(
      shift.transform.getTranslation().x,
      closeTo(AppDimensions.rowLeaveSlide, 0.01),
    );
    await tester.tap(find.text('x'), warnIfMissed: false);
    expect(taps, 0);
  });

  group('cascade des lignes (M1, A15)', () {
    double rise(WidgetTester tester) => tester
        .widget<Transform>(
          find.descendant(
            of: find.byType(ResultsCascade),
            matching: find.byType(Transform),
          ),
        )
        .transform
        .getTranslation()
        .y;

    testWidgets('16 px, posée en 600 ms ; une nouvelle question la rejoue', (
      tester,
    ) async {
      Widget line(Object key) => app(
        ResultsCascade.list(
          index: 0,
          replayKey: key,
          child: const SizedBox(width: 10, height: 10),
        ),
      );
      await tester.pumpWidget(line('a'));
      await tester.pump();
      expect(rise(tester), closeTo(AppDimensions.listCascadeRise, 0.01));
      // Le départ : la minuterie du rang 0 part à la première avance de
      // l'horloge, l'animation à l'image suivante.
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      await tester.pump(AppMotion.listCascade ~/ 2);
      expect(rise(tester), greaterThan(0));
      await tester.pump(AppMotion.listCascade ~/ 2);
      expect(rise(tester), 0);

      await tester.pumpWidget(line('b'));
      await tester.pump();
      expect(rise(tester), closeTo(AppDimensions.listCascadeRise, 0.01));
      await tester.pumpAndSettle();
      expect(rise(tester), 0);
    });

    testWidgets('mouvement réduit : en place aussitôt (A16)', (tester) async {
      await tester.pumpWidget(
        app(
          const ResultsCascade.list(
            index: 3,
            child: SizedBox(width: 10, height: 10),
          ),
          reduced: true,
        ),
      );
      expect(rise(tester), 0);
    });
  });

  group('FirstEnrollmentHighlight', () {
    testWidgets('un éclat bleu par défaut, qui s’éteint seul', (tester) async {
      final h = FirstEnrollmentHighlight();
      h.light(['e1']);
      expect(h.colorOf('e1'), AppColors.info);
      expect(h.colorOf('e2'), isNull);
      await tester.pump(AppMotion.entrance + AppMotion.rowFlash);
      expect(h.colorOf('e1'), isNull);
      h.dispose();
    });

    test('chaque éclat change de génération', () {
      final h = FirstEnrollmentHighlight();
      final before = h.generation;
      h.light(['e1'], color: AppColors.error);
      h.light(['e1'], color: AppColors.error);
      expect(h.generation, before + 2);
      expect(h.color, AppColors.error);
      h.dispose();
    });

    testWidgets('leave : en rouge pendant 500 ms, puis libère la liste', (
      tester,
    ) async {
      final h = FirstEnrollmentHighlight();
      final pending = h.leave({'e1'}, animate: true);
      expect(h.leaving, {'e1'});
      expect(h.colorOf('e1'), AppColors.error);
      await tester.pump(AppMotion.rowLeave);
      await pending;
      expect(h.leaving, isEmpty);

      // Mouvement réduit : rien n'attend.
      await h.leave({'e2'}, animate: false);
      expect(h.leaving, isEmpty);
      h.dispose();
    });
  });

  test('la relecture montre la page à venir avant de la poser (Q12)', () async {
    final load = _MockLoad();
    final cubit = FirstEnrollmentListCubit(
      load,
      schoolToday: () => DateTime(2026, 9, 5),
    );
    FirstEnrollmentRow row(String id) => FirstEnrollmentRow(
      enrollmentId: id,
      studentId: 's$id',
      enrollmentType: 'NEW_ENROLLMENT',
      lastName: 'MBALA',
      surname: '',
      firstName: 'ERIC',
      isFemale: false,
      enrollmentDate: '2026-09-05',
    );
    var rows = [row('1'), row('2')];
    when(
      () => load('ay'),
    ).thenAnswer((_) async => Right(FirstEnrollmentSnapshot(rows: rows)));
    await cubit.load('ay');

    rows = [row('1')];
    Set<String>? shownDuringSwap;
    FirstEnrollmentViewData? next;
    await cubit.refresh(
      beforeSwap: (view) async {
        next = view;
        shownDuringSwap = cubit.state.view!.shownIds;
      },
    );

    expect(shownDuringSwap, {'1', '2'});
    expect(next!.shownIds, {'1'});
    expect(cubit.state.view!.shownIds, {'1'});
    await cubit.close();
  });
}
