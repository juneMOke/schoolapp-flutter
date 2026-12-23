import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/ticket_print_trace_use_cases.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_status_cubit.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_student_charges_usecase.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_target.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/search_payment_correction_targets_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_target_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/correct_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/finance_offline_bloc.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/finance_offline_event.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/finance_offline_state.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_create_payment_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_payment_correction_context.dart';
import 'package:school_app_flutter/features/finance/presentation/pages/facturation_create_payment_page.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_create_payment_charge_allocation_line.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _MockFinanceOfflineBloc
    extends MockBloc<FinanceOfflineEvent, FinanceOfflineState>
    implements FinanceOfflineBloc {}

class _MockCorrect extends Mock implements CorrectPaymentUseCase {}

class _MockPrintedAt extends Mock implements TicketPrintedAtUseCase {}

class _MockSearch extends Mock
    implements SearchPaymentCorrectionTargetsUseCase {}

class _MockCharges extends Mock
    implements GetStudentChargesByAcademicYearUseCase {}

const _sibling = PaymentCorrectionTarget(
  studentId: 'stu-2',
  lastName: 'Tshiala',
  surname: 'Kanku',
  firstName: 'Grâce',
  levelName: '4e B',
);

/// « Corriger » réutilise la page d'encaissement : pré-remplie avec l'origine,
/// tranches rouvertes, un motif obligatoire, et un seul geste.
void main() {
  late _MockFinanceOfflineBloc offline;
  late _MockCorrect correct;
  late _MockSearch search;
  late _MockCharges charges;

  setUpAll(() {
    registerFallbackValue(
      const GetStudentChargesByAcademicYearParams(
        studentId: 'x',
        academicYearId: 'x',
      ),
    );
    registerFallbackValue(
      const PaymentCorrectionDraft(
        paymentId: 'x',
        reason: PaymentCorrectionReason.other,
      ),
    );
  });

  setUp(() {
    offline = _MockFinanceOfflineBloc();
    when(() => offline.state).thenReturn(const FinanceOfflineInitial());
    correct = _MockCorrect();
    when(() => correct(any())).thenAnswer(
      (_) async => const Right(
        PaymentCorrectionOutcome(
          correctionId: 'pc-1',
          replacementPaymentId: 'p-2',
        ),
      ),
    );
    search = _MockSearch();
    when(
      () => search(
        query: any(named: 'query'),
        academicYearId: any(named: 'academicYearId'),
        excludeStudentId: any(named: 'excludeStudentId'),
      ),
    ).thenAnswer((_) async => const Right([_sibling]));
    charges = _MockCharges();
    when(() => charges(any())).thenAnswer(
      (_) async => const Right([
        StudentCharge(
          id: 'S1',
          studentId: 'stu-2',
          academicYearId: 'ay-1',
          schoolLevelId: 'lvl-2',
          schoolLevelGroupId: 'grp-1',
          feeTariffId: 'tar-2',
          feeCode: 'SCOLARITE',
          label: 'Scolarité S1',
          expectedAmountInCents: 15000,
          amountPaidInCents: 0,
          currency: 'USD',
          status: StudentChargeStatus.due,
        ),
      ]),
    );
    // Le résultat propose le ticket du remplaçant.
    final printedAt = _MockPrintedAt();
    when(() => printedAt(any())).thenAnswer((_) async => null);
    getIt.registerFactory<TicketPrintStatusCubit>(
      () => TicketPrintStatusCubit(printedAt),
    );
  });

  tearDown(() async => getIt.reset());

  // L'origine a soldé cette tranche ; elle arrive ici rouverte, comme le
  // parcours de la fiche la prépare.
  const charge = StudentCharge(
    id: 'T1',
    studentId: 'stu-1',
    academicYearId: 'ay-1',
    schoolLevelId: 'lvl-1',
    schoolLevelGroupId: 'grp-1',
    feeTariffId: 'tar-1',
    feeCode: 'SCOLARITE',
    label: 'Scolarité T1',
    expectedAmountInCents: 15000,
    amountPaidInCents: 0,
    currency: 'USD',
    status: StudentChargeStatus.due,
  );

  final correction = FacturationPaymentCorrectionContext(
    origin: const PaymentCorrectionOrigin(
      paymentId: 'p-1',
      studentId: 'stu-1',
      academicYearId: 'ay-1',
      paidAt: '2026-09-25T12:11:41Z',
      payerFirstName: 'Marie',
      payerLastName: 'Tshiala',
      allocations: [
        PaymentCorrectionOriginAllocation(
          studentChargeId: 'T1',
          feeCode: 'SCOLARITE',
          amountInCents: 15000,
          currency: 'USD',
        ),
      ],
    ),
    originAmounts: MoneyBag.of([Money.parse(15000, 'USD')]),
    originPaidAt: DateTime.utc(2026, 9, 25, 12, 11, 41),
  );

  Future<void> open(
    WidgetTester tester, {
    VoidCallback? onWritten,
    FacturationPaymentCorrectionContext? context,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<FinanceOfflineBloc>.value(value: offline),
          BlocProvider(create: (_) => PaymentCorrectionCubit(correct)),
          BlocProvider(
            create: (_) => PaymentCorrectionTargetCubit(search, charges),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // Empilée sur une page, comme sur la fiche : elle se referme au
          // succès.
          home: Navigator(
            onGenerateInitialRoutes: (_, _) => [
              MaterialPageRoute<void>(builder: (_) => const Text('fiche')),
              MaterialPageRoute<void>(
                builder: (_) => FacturationCreatePaymentView(
                  now: DateTime.utc(2026, 9, 26, 8),
                  intent: FacturationCreatePaymentIntent(
                    studentId: 'stu-1',
                    academicYearId: 'ay-1',
                    firstName: 'Gloredi',
                    lastName: 'Tshiala',
                    surname: 'Mbuyi',
                    levelName: '6e A',
                    levelGroupName: 'Secondaire',
                    studentCharges: const [charge],
                    correction: context ?? correction,
                    onWritten: onWritten,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  EteeloButton cta(WidgetTester tester) => tester
      .widgetList<EteeloButton>(find.byType(EteeloButton))
      .singleWhere((b) => b.icon == Icons.repeat_rounded);

  Finder amountField() => find
      .descendant(
        of: find.byType(FacturationCreatePaymentChargeAllocationLine),
        matching: find.byType(TextField),
      )
      .first;

  /// « Annuler et remplacer » ouvre le récapitulatif, qui seul écrit.
  Future<void> submitAndConfirm(WidgetTester tester) async {
    await tester.tap(find.byWidget(cta(tester)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Annuler et remplacer'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, PaymentCorrectionReason r) async {
    final chip = find.byKey(ValueKey('payment-correction-reason-${r.code}'));
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();
  }

  testWidgets('l origine est pré-remplie : payeur, montant, bouton', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Tshiala'), findsWidgets);
    expect(tester.widget<TextField>(amountField()).controller!.text, '150');
    expect(cta(tester).label, 'Annuler et remplacer');
  });

  // Finances v2 : le motif choisi dans la fiche du reçu arrive coché, même
  // hors de la liste v1 du geste (liste unique, contrat §3.4).
  testWidgets('le motif de la fiche du reçu arrive coché', (tester) async {
    await open(
      tester,
      context: FacturationPaymentCorrectionContext(
        origin: correction.origin,
        originAmounts: correction.originAmounts,
        originPaidAt: correction.originPaidAt,
        initialReason: PaymentCorrectionReason.wrongCurrency,
        initialReasonDetail: 'Payé en francs',
      ),
    );

    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('payment-correction-reason-WRONG_CURRENCY')),
    );
    expect(chip.selected, isTrue);
    expect(find.text('Payé en francs'), findsOneWidget);
  });

  // Lot C : aucune date ne se choisit, mais une correction montre le jour de
  // l'origine — celui que garde le remplaçant, donc la pile où il atterrit.
  testWidgets('le jour de l origine s affiche, en lecture seule', (
    tester,
  ) async {
    await open(tester);

    final date = tester.widget<EteeloDateInput>(find.byType(EteeloDateInput));
    expect(date.readOnly, isTrue);
    expect(date.value, DateTime(2026, 9, 25));
  });

  // D1 : le frère au lieu de la sœur. Le versement part sur l'autre élève,
  // ses créances à lui, et le motif se pose seul.
  testWidgets('changer d élève : le remplaçant va à l élève retenu', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(
      find.byKey(const ValueKey('payment-correction-change-student')),
    );
    await tester.pump();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('payment-correction-student-search')),
        matching: find.byType(TextField),
      ),
      'grace',
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('payment-correction-target-stu-2')),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Tshiala Kanku Grâce'), findsOneWidget);
    expect(find.textContaining('sera déplacé depuis'), findsOneWidget);
    // Les créances de l'élève retenu, sans rien de pré-saisi.
    expect(find.text('Scolarité S1'), findsWidgets);
    expect(cta(tester).onPressed, isNull);

    // Rien n'est coché chez lui : le caissier coche la tranche, puis saisit.
    final coche = find
        .descendant(
          of: find.byType(FacturationCreatePaymentChargeAllocationLine),
          matching: find.byType(InkWell),
        )
        .first;
    await tester.ensureVisible(coche);
    await tester.tap(coche);
    await tester.pump();
    await tester.enterText(amountField(), '50');
    await tester.pump();
    expect(cta(tester).onPressed, isNotNull);
    await submitAndConfirm(tester);

    final draft =
        verify(() => correct(captureAny())).captured.single
            as PaymentCorrectionDraft;
    expect(draft.reason, PaymentCorrectionReason.wrongStudent);
    expect(draft.replacement!.studentId, 'stu-2');
    expect(draft.replacement!.allocations.single.studentChargeId, 'S1');
  });

  testWidgets('rétablir ramène l origine, montant compris', (tester) async {
    await open(tester);
    await tester.tap(
      find.byKey(const ValueKey('payment-correction-change-student')),
    );
    await tester.pump();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('payment-correction-student-search')),
        matching: find.byType(TextField),
      ),
      'grace',
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('payment-correction-target-stu-2')),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(
      find.byKey(const ValueKey('payment-correction-restore-student')),
    );
    await tester.pump();

    expect(find.text('Tshiala Mbuyi Gloredi'), findsWidgets);
    expect(tester.widget<TextField>(amountField()).controller!.text, '150');
  });

  testWidgets('sans changement, c est Annuler le bon geste', (tester) async {
    await open(tester);
    await choose(tester, PaymentCorrectionReason.wrongAmount);

    expect(cta(tester).onPressed, isNull);
    expect(find.textContaining('Modifiez au moins un élément'), findsOneWidget);
  });

  testWidgets('le cas Gloredi : 150 \$ saisis, 50 \$ reçus', (tester) async {
    await open(tester);
    await tester.enterText(amountField(), '50');
    await tester.pump();
    await choose(tester, PaymentCorrectionReason.wrongAmount);

    // L'écart se dit, neutre.
    expect(
      find.byKey(const ValueKey('payment-correction-gap')),
      findsOneWidget,
    );
    expect(cta(tester).onPressed, isNotNull);

    await submitAndConfirm(tester);

    final draft =
        verify(() => correct(captureAny())).captured.single
            as PaymentCorrectionDraft;
    expect(draft.paymentId, 'p-1');
    expect(draft.reason, PaymentCorrectionReason.wrongAmount);
    final replacement = draft.replacement!;
    expect(replacement.allocations.single.amountInCents, 5000);
    expect(replacement.allocations.single.studentChargeId, 'T1');
    // Même jour : l'instant d'origine est repris (D2).
    expect(replacement.paidAt, '2026-09-25T12:11:41Z');
    expect(replacement.payerLastName, 'TSHIALA');

    // Un succès LOCAL, et le ticket du remplaçant à imprimer.
    await tester.pump();
    expect(find.text('Versement corrigé'), findsOneWidget);
  });

  testWidgets('le récapitulatif s ouvre, et rien ne part sans confirmation', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(amountField(), '50');
    await tester.pump();
    await choose(tester, PaymentCorrectionReason.wrongAmount);

    await tester.tap(find.byWidget(cta(tester)));
    await tester.pumpAndSettle();

    expect(find.textContaining('Remplacer par'), findsOneWidget);
    expect(
      find.text(
        'Le versement d\'origine sera annulé, et celui-ci le remplacera.',
      ),
      findsOneWidget,
    );
    verifyNever(() => correct(any()));

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();

    verifyNever(() => correct(any()));
    expect(cta(tester).onPressed, isNotNull);
  });

  testWidgets('écrite, la correction prévient la fiche avant de se fermer', (
    tester,
  ) async {
    var written = 0;
    await open(tester, onWritten: () => written++);
    await tester.enterText(amountField(), '50');
    await tester.pump();
    await choose(tester, PaymentCorrectionReason.wrongAmount);
    await submitAndConfirm(tester);
    await tester.pump();
    expect(written, 0);

    await tester.tap(
      find.byKey(const ValueKey('payment-correction-corrected-close')),
    );
    await tester.pumpAndSettle();

    // Pas le résultat de `push` : un rafraîchissement du routeur peut l'avoir
    // orphelin (go_router #128122).
    expect(written, 1);
    expect(find.text('fiche'), findsOneWidget);
  });
}
