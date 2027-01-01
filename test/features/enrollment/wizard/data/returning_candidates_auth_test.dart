import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/returning/returning_candidates_api.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/returning/returning_candidates_repository_impl.dart';

/// Recette v2.2 : la recherche des élèves désactivés partait sans jeton ; le
/// serveur répondait 403 et l'assistant ne proposait jamais personne.
void main() {
  test('la recherche demande le jeton de connexion', () async {
    RequestOptions? sent;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            sent = options;
            handler.resolve(
              Response(requestOptions: options, statusCode: 200, data: []),
            );
          },
        ),
      );
    final result = await ReturningCandidatesRepositoryImpl(
      ReturningCandidatesApi(dio),
    ).find(lastName: 'KABONGO', surname: 'MWAMBA');

    expect(result.isRight(), isTrue);
    expect(sent!.extra['requiresAuth'], isTrue);
  });
}
