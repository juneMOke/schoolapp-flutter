import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_follow_up_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/follow_up/recovery_follow_up_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/contracts/fee_control_contracts.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/fee_control_follow_up_actions.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../offline_full_db.dart';
import '../../../data/follow_up/follow_up_test_support.dart';

class _Settings implements RecoverySettingsReader {
  @override
  Future<RecoveryRuleKind?> defaultRecoveryRule() async =>
      RecoveryRuleKind.exigibleSettled;
}

void main() {
  group('la question que fige une marque du contrôle', () {
    FeeControlQuery query(FeeControlPaymentFilter filter, {Money? threshold}) =>
        FeeControlQuery(
          academicYearId: kYear,
          classroomId: 'c',
          feeCodes: const ['TUITION'],
          statusFilter: filter,
          threshold: threshold,
          page: 0,
          size: 10,
        );

    test('« a payé au moins » : AT_LEAST au plancher résolu', () {
      final q = feeControlMarkQuestion(
        query(
          FeeControlPaymentFilter.threshold,
          threshold: Money.parse(5000, 'USD'),
        ),
      );
      expect(q.rule, RecoveryRuleKind.atLeast);
      expect(q.threshold, Money.parse(5000, 'USD'));
      expect(q.feeCodes, ['TUITION']);
    });

    test('« À jour » : EXIGIBLE_SETTLED ; « Rien payé » : SOME_PAYMENT', () {
      expect(
        feeControlMarkQuestion(query(FeeControlPaymentFilter.upToDate)).rule,
        RecoveryRuleKind.exigibleSettled,
      );
      expect(
        feeControlMarkQuestion(query(FeeControlPaymentFilter.none)).rule,
        RecoveryRuleKind.somePayment,
      );
    });

    test('une vue sans règle prend celle de l\'école, à défaut tout soldé', () {
      expect(
        feeControlMarkQuestion(
          query(FeeControlPaymentFilter.partial),
          schoolRule: RecoveryRuleKind.exigibleSettled,
        ).rule,
        RecoveryRuleKind.exigibleSettled,
      );
      expect(
        feeControlMarkQuestion(query(FeeControlPaymentFilter.all)).rule,
        RecoveryRuleKind.fullySettled,
      );
      // Sans montant, « au moins » ne fige rien de lisible.
      final q = feeControlMarkQuestion(
        query(FeeControlPaymentFilter.threshold),
      );
      expect(q.rule, RecoveryRuleKind.fullySettled);
      expect(q.threshold, isNull);
    });
  });

  group('le cubit', () {
    late Database db;
    setUp(() async => db = await openFullOfflineDb());
    tearDown(() => db.close());

    test('marquer : le carnet se relit sur l\'annonce, la règle de l\'école '
        'est lue', () async {
      final repo = followUpRepository(
        db,
        lines: [tuitionLine(kStudent, paid: 0)],
      );
      final cubit = RecoveryFollowUpCubit(repo, settings: _Settings());
      await cubit.load(kYear);
      expect(cubit.state.schoolRule, RecoveryRuleKind.exigibleSettled);
      expect(cubit.state.isMarked(kStudent), isFalse);

      final done = await cubit.mark(
        [kStudent],
        question: const RecoveryMarkQuestion(
          feeCodes: ['TUITION'],
          rule: RecoveryRuleKind.fullySettled,
        ),
      );
      expect(done, isTrue);
      expect(cubit.state.done, RecoveryFollowUpGesture.marked);
      // Le relu passe par la base : on attend l'état, pas la file d'événements.
      final marked = cubit.state.isMarked(kStudent)
          ? cubit.state
          : await cubit.stream
                .firstWhere((s) => s.isMarked(kStudent))
                .timeout(const Duration(seconds: 5));
      expect(marked.isMarked(kStudent), isTrue);
      await cubit.close();
    });

    test('un geste refusé dit pourquoi, sans rien marquer', () async {
      final cubit = RecoveryFollowUpCubit(followUpRepository(db));
      await cubit.load(kYear);

      final done = await cubit.promise(
        studentId: kStudent,
        promisedFor: DateTime(2026, 12, 1),
      );

      expect(done, isFalse);
      expect(cubit.state.failure, const PromisedForInPastFailure());
      await cubit.close();
    });
  });
}
