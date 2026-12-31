import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_deduction.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_settings_history_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_settings_history_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/config/payroll_config_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_settings_page.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

import '../staff/staff_builders.dart';
import 'payroll_builders.dart';
import 'presentation/payroll_screen_harness.dart';

class MockOnlineSettings extends Mock
    implements PayrollOnlineSettingsRepository {}

class MockSettingsHistory extends Mock
    implements PayrollSettingsHistoryRepository {}

class _MockConnectivity extends Mock implements ConnectivityService {}

/// Le barème d'une école à jour : dollars seulement, tous les réglages servis.
const payrollConfigSettings = PayrollSettings(
  monthlyHoursDivisor: 173,
  overtimeMultiplierPermille: 1300,
  allowanceEligibleKinds: {StaffContractKind.permanent},
  absenceDeductionEnabled: true,
  byCurrency: {
    'USD': PayrollCurrencySettings(
      childAllowanceInCents: 0,
      defaultOvertimeRateInCents: 300,
      overtimeRateStepInCents: 50,
      iprFlatInCents: 200,
    ),
  },
  signatureBeneficiaryLabel: 'Bénéficiaire',
  signatureDirectorLabel: 'Vu et approuvé par le DG',
  signatureCashierLabel: 'Caissier(e)',
  wideSettingsServed: true,
  payments: PayrollPaymentSettings(
    isServed: true,
    payslipPlace: 'Kinshasa',
    approvalMethods: [
      PayrollChoice(code: 'WHATSAPP', label: 'Par WhatsApp'),
      PayrollChoice(code: 'ORAL', label: 'Donné de vive voix'),
      PayrollChoice(code: 'PHONE', label: 'Par téléphone'),
      PayrollChoice(code: 'MEETING', label: 'En réunion du lundi'),
    ],
    flagReasons: [
      PayrollChoice(code: 'NO_SHEET', label: 'Pas de liste d’émargement'),
      PayrollChoice(code: 'AMOUNT', label: 'Montant différent de l’accord'),
    ],
  ),
  version: 7,
);

/// Le même en dollars et en francs.
final payrollConfigTwoCurrencies = payrollConfigSettings.copyWith(
  byCurrency: {
    ...payrollConfigSettings.byCurrency,
    'CDF': const PayrollCurrencySettings(
      childAllowanceInCents: 1400000,
      defaultOvertimeRateInCents: 850000,
      overtimeRateStepInCents: 50000,
    ),
  },
);

const payrollConfigVersions = [
  PayrollSettingsVersion(
    rank: 7,
    current: true,
    at: '2026-08-29T15:40:00Z',
    authorName: 'MBUYI KALOMBO Jean-Pierre',
    changes: [
      PayrollSettingChange(field: 'onemPermille', before: 5, after: 2),
      PayrollSettingChange(field: 'loanMaxMonths', before: 3, after: 4),
      PayrollSettingChange(
        field: 'payments.reglageDeDemain',
        before: null,
        after: {'x': 1},
      ),
    ],
  ),
  PayrollSettingsVersion(
    rank: 1,
    current: false,
    at: '2025-09-01T08:00:00Z',
    authorName: null,
    changes: [],
  ),
];

PayrollSnapshot payrollConfigSnapshot([
  PayrollSettings settings = payrollConfigSettings,
]) => PayrollSnapshot(
  members: [
    member('m-1', lastName: 'Mayala', firstName: 'Ruth'),
    member('m-2', lastName: 'Kabeya', firstName: 'Jean'),
  ],
  contractsByMember: {
    'm-1': [contract('m-1', from: '2026-06-01')],
    'm-2': [contract('m-2', from: '2026-06-01')],
  },
  settings: settings,
  profiles: const {},
  headers: const {
    '2026-09': PayrollHeader(
      id: 'p-09',
      month: '2026-09',
      status: PayrollStatus.validated,
      validationGestureId: 'g-09',
    ),
  },
  variables: const {},
  frozenLines: const {},
  summaries: const {},
  gestures: const [],
  advances: const [],
  disbursements: const [],
  schoolYears: const [(start: '2026-09-01', end: '2027-07-02')],
  shareTraces: const {},
  deductionTypes: const <PayrollDeductionType>[],
  hasEverSynced: true,
);

/// L'écran entier, sur des dépôts doublés.
class PayrollConfigHarness {
  final online = MockOnlineSettings();
  final history = MockSettingsHistory();
  bool connected = true;
  int rereads = 0;
  late final PayrollConfigCubit cubit;

  PayrollConfigHarness() {
    registerFallbackValue(payrollConfigSettings);
    when(
      history.versions,
    ).thenAnswer((_) async => const Right(payrollConfigVersions));
    when(() => online.save(any())).thenAnswer(
      (call) async => Right(call.positionalArguments.first as PayrollSettings),
    );
    final connectivity = _MockConnectivity();
    when(connectivity.isOnline).thenAnswer((_) async => connected);
    cubit = PayrollConfigCubit(
      save: SavePayrollSettingsOnlineUseCase(online),
      versions: GetPayrollSettingsVersionsUseCase(history),
      connectivity: connectivity,
      reread: () async => rereads++,
    );
  }

  void refuse(Failure failure) =>
      when(() => online.save(any())).thenAnswer((_) async => Left(failure));

  Future<void> pump(
    WidgetTester tester, {
    PayrollSettings settings = payrollConfigSettings,
    List<Perm> permissions = const [
      Perm.hrPayRead,
      Perm.hrPayWrite,
      Perm.hrPayManage,
    ],
    Widget Function(Widget page)? frame,
  }) async {
    addTearDown(cubit.close);
    await cubit.loadHistory();
    const page = PayrollSettingsScreen();
    await pumpPayrollScreen(
      tester,
      snapshot: payrollConfigSnapshot(settings),
      permissions: permissions,
      child: BlocProvider.value(value: cubit, child: frame?.call(page) ?? page),
    );
    await tester.pumpAndSettle();
  }
}

/// L'écran seul, quand un test regarde autre chose que l'enregistrement.
Widget payrollConfigScreen() {
  final harness = PayrollConfigHarness()..cubit.loadHistory();
  addTearDown(harness.cubit.close);
  return BlocProvider.value(
    value: harness.cubit,
    child: const PayrollSettingsScreen(),
  );
}
