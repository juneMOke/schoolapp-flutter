import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/recouvrement/data/settings/recovery_settings_repository_impl.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

class _MockDio extends Mock implements Dio {}

/// PUT /schools/{id}/recovery-settings (v3, § 1.5) : l'école de la session
/// dans le chemin, la règle en clair, rangée sur l'appareil une fois acceptée.
void main() {
  late _MockDio dio;
  late List<RecoveryRuleKind> stored;
  late CurrentUserContext user;

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() {
    dio = _MockDio();
    stored = [];
    user = CurrentUserContext()..set('u-1', schoolId: 'E1');
  });

  RecoverySettingsRepositoryImpl repo() => RecoverySettingsRepositoryImpl(
    dio: dio,
    extras: const {},
    currentUser: user,
    storeLocally: (rule) async => stored.add(rule),
  );

  void answer(Object? body) =>
      when(
        () => dio.put<Object?>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/'),
          data: body,
          statusCode: 200,
        ),
      );

  test("chemin de l'école, corps en clair, règle rangée", () async {
    answer({'defaultRule': 'EXIGIBLE_SETTLED'});

    final result = await repo().saveDefaultRule(
      RecoveryRuleKind.exigibleSettled,
    );

    expect(
      result.fold((_) => null, (r) => r),
      RecoveryRuleKind.exigibleSettled,
    );
    final call = verify(
      () => dio.put<Object?>(
        captureAny(),
        data: captureAny(named: 'data'),
        options: any(named: 'options'),
      ),
    ).captured;
    expect(call[0], '/api/v1/schools/E1/recovery-settings');
    expect(call[1], {'defaultRule': 'EXIGIBLE_SETTLED'});
    expect(stored, [RecoveryRuleKind.exigibleSettled]);
  });

  test('un refus ne range rien', () async {
    when(
      () => dio.put<Object?>(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/'),
        error: const UnauthorizedFailure(),
      ),
    );

    final result = await repo().saveDefaultRule(RecoveryRuleKind.fullySettled);

    expect(result.isLeft(), isTrue);
    expect(stored, isEmpty);
  });

  test('sans école dans la session, rien ne part', () async {
    user = CurrentUserContext();

    final result = await repo().saveDefaultRule(RecoveryRuleKind.fullySettled);

    expect(result.fold((f) => f, (_) => null), isA<AuthFailure>());
    verifyNever(
      () => dio.put<Object?>(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    );
  });
}
