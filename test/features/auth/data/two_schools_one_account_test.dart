import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/database/database_key_service.dart';
import 'package:school_app_flutter/core/database/tenant/offline_database_files.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_database.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_session.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/core/offline/school_access.dart';
import 'package:school_app_flutter/features/auth/data/interceptors/auth_refresh_interceptor.dart';
import 'package:school_app_flutter/features/auth/data/interceptors/session_token_interceptor.dart';
import 'package:school_app_flutter/features/auth/data/jwt_claims.dart';
import 'package:school_app_flutter/features/auth/data/local/auth_local_dao.dart';
import 'package:school_app_flutter/features/auth/data/models/login_response_model.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/auth/data/services/password_verifier_service.dart';
import 'package:school_app_flutter/features/auth/data/services/school_switcher.dart';
import 'package:school_app_flutter/features/auth/data/services/token_refresher.dart';
import 'package:school_app_flutter/features/auth/data/services/token_storage_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

/// La contre-épreuve de la bascule (MULTI_ECOLE_COMPTE_PLAN.md, S0) : UN compte,
/// DEUX écoles, de vraies bases, et un serveur qui note l'école du jeton de
/// chaque requête. `multi_school_isolation_test.dart` s'arrête aux bases.
class _MockConnectivity extends Mock implements ConnectivityService {}

class _Hit {
  final String path;
  final String? tokenSchool;
  final String? headerSchool;
  _Hit(this.path, this.tokenSchool, this.headerSchool);
}

typedef _Answer = Future<ResponseBody> Function(RequestOptions options);

class _FakeServer implements HttpClientAdapter {
  final List<_Hit> hits = [];
  final Map<String, _Answer> answers = {};
  int _serial = 0;

  String jwt(String school) {
    String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o)));
    return '${part({})}.${part({'uid': 'u1', 'schoolId': school, 'n': _serial++, 'exp': 4102444800})}.x';
  }

  Map<String, dynamic> login(String school) => {
    'accessToken': jwt(school),
    'refreshToken': jwt(school),
    'expiresIn': 3600,
    'refreshExpiresIn': 7776000,
    'userVersion': 1,
    'permissions': ['droit.$school'],
    'user': {
      'id': 'u1',
      'email': 'promoteur@ecole.test',
      'firstName': 'P',
      'lastName': 'T',
      'role': 'ROLE_$school',
      'schoolId': school,
    },
  };

  static ResponseBody json(
    Object body, {
    int status = 200,
    Map<String, List<String>> headers = const {},
  }) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      ...headers,
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bearer = options.headers['Authorization'] as String?;
    final refresh = options.headers['X-Refresh-Token'] as String?;
    final token = bearer?.substring(7) ?? refresh;
    hits.add(
      _Hit(
        options.path,
        token == null ? null : JwtClaims.schoolId(token),
        options.headers[SessionTokenInterceptor.schoolHeader] as String?,
      ),
    );
    final answer = answers[options.path];
    if (answer != null) return answer(options);
    if (options.path.endsWith('/switch-school')) {
      return json(login((options.data as Map)['schoolId'] as String));
    }
    if (options.path.endsWith('/refresh')) {
      return json(login(JwtClaims.schoolId(refresh!)!));
    }
    return json({'ok': true});
  }

  @override
  void close({bool force = false}) {}
}

class _Pull extends PullHandler {
  final Future<PullOutcome> Function() body;
  _Pull(this.body);

  @override
  String get resource => 'essai';

  @override
  List<Perm> get requiredPermissions => const [];

  @override
  Future<PullOutcome> pull() => body();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  const refreshPath = '/api/v1/auth/refresh';
  const switchPath = '/api/v1/auth/switch-school';
  const write = '/write';

  late Directory dir;
  late List<Database> opened;
  late _FakeServer server;
  late TenantDatabase tenant;
  late AuthLocalDao dao;
  late TokenStorageService tokens;
  late CurrentUserContext ctx;
  late CurrentPermissions permissions;
  late SchoolAccess access;
  late AuthSessionManager manager;
  late SchoolSwitcher switcher;
  late Dio api;
  late bool online;

  final auth = Options(extra: {'requiresAuth': true});

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('deux_ecoles_');
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    opened = [];
    online = true;
    server = _FakeServer();
    final files = OfflineDatabaseFiles(
      directory: dir.path,
      keys: const DatabaseKeyService(FlutterSecureStorage(), Uuid()),
      open:
          (
            path, {
            required key,
            required version,
            required onCreate,
            required onUpgrade,
          }) async {
            final db = await databaseFactoryFfi.openDatabase(
              path,
              options: OpenDatabaseOptions(
                version: version,
                onCreate: onCreate,
                onUpgrade: onUpgrade,
                singleInstance: false,
              ),
            );
            opened.add(db);
            return db;
          },
    );
    final device = await files.openDevice();
    tenant = TenantDatabase();
    dao = AuthLocalDao(device);
    tokens = TokenStorageService(const FlutterSecureStorage());
    ctx = CurrentUserContext();
    permissions = CurrentPermissions();
    access = SchoolAccess();
    manager = AuthSessionManager(
      tokenStorage: tokens,
      authLocalDao: dao,
      verifier: const PasswordVerifierService(),
      currentUser: ctx,
      currentPermissions: permissions,
      schoolAccess: access,
      tenants: TenantSession(tenant: tenant, files: files, device: device),
    );
    final bare = Dio(BaseOptions(baseUrl: 'https://x'))
      ..httpClientAdapter = server;
    final refresher = TokenRefresher(
      bareDio: bare,
      tokenStorage: tokens,
      sessionManager: manager,
      schoolAccess: access,
    );
    api = Dio(BaseOptions(baseUrl: 'https://x'))..httpClientAdapter = server;
    api.interceptors.addAll([
      AuthRefreshInterceptor(
        refresher: refresher,
        retryDio: bare,
        currentUser: ctx,
      ),
      SessionTokenInterceptor(
        tokenStorage: tokens,
        refresher: refresher,
        currentUser: ctx,
        scope: tenant,
        schoolAccess: access,
      ),
    ]);
    final connectivity = _MockConnectivity();
    when(connectivity.isOnline).thenAnswer((_) async => online);
    switcher = SchoolSwitcher(
      tokens: refresher,
      sessions: manager,
      connectivity: connectivity,
    );

    final session = LoginResponseModel.fromJson(
      server.login('A'),
    ).toAuthSession(nowMs: DateTime.now().millisecondsSinceEpoch);
    await tokens.saveAuthSession(session);
    await manager.persistOnlineLogin(session, 'MotDePasse123');
  });

  tearDown(() async {
    for (final db in opened) {
      if (db.isOpen) await db.close();
    }
    await dir.delete(recursive: true);
  });

  Future<Failure?> go(String school) async {
    final prepared = await switcher.prepare(school);
    return prepared.fold((f) async => f, (entry) async {
      final entered = await switcher.enter(entry);
      return entered.fold((f) => f, (_) => null);
    });
  }

  Future<void> expectOpen(String school) async {
    expect(tenant.schoolId, school);
    expect(ctx.schoolId, school);
    expect(permissions.permissions, ['droit.$school']);
    final user = await dao.getSessionUser();
    expect(user?.schoolId, school);
    expect(user?.role, 'ROLE_$school');
  }

  Future<String?> tokenSchool() async =>
      JwtClaims.schoolId((await tokens.readAuthSession())!.accessToken);

  /// Rend 401 sur `/write` au moment où le test le décide.
  Completer<void> hold401() {
    final gate = Completer<void>();
    server.answers[write] = (_) async {
      await gate.future;
      return _FakeServer.json({'message': 'expiré'}, status: 401);
    };
    return gate;
  }

  Future<void> until(bool Function() ready) async {
    for (var i = 0; i < 500 && !ready(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(ready(), isTrue);
  }

  int hitsOn(String path) => server.hits.where((h) => h.path == path).length;

  Object? errorOf(Object? e) => e is DioException ? e.error : e;

  test('A → B → A : base, rôle, droits et jetons suivent ensemble', () async {
    expect(await go('B'), isNull);
    await expectOpen('B');
    expect(await tokenSchool(), 'B');
    await api.post<dynamic>(write, options: auth);
    expect(server.hits.last.tokenSchool, 'B');
    expect(server.hits.last.headerSchool, 'B');

    expect(await go('A'), isNull);
    await expectOpen('A');
    expect(await tokenSchool(), 'A');
  });

  test('« Entrer » appelle le serveur même vers l école du jeton', () async {
    expect(await go('A'), isNull);
    expect(hitsOn(switchPath), 1);
  });

  test('D1 — une écriture de A refusée en 401 pendant la bascule n est jamais '
      'rejouée chez B', () async {
    final gate = hold401();
    final sent = api
        .post<dynamic>(write, options: auth)
        .then<Object?>((_) => null, onError: (Object e) => e);
    await until(() => hitsOn(write) == 1);
    await go('B');
    gate.complete();

    expect(errorOf(await sent), isA<SchoolChangedFailure>());
    expect(hitsOn(write), 1);
    expect(server.hits.where((h) => h.path == refreshPath), isEmpty);
    await expectOpen('B');
  });

  for (final late401 in [false, true]) {
    test('${late401 ? 'D4 — un refus tardif' : 'D2, D3 — une réponse tardive'} '
        'du renouvellement de A laisse B intacte', () async {
      final gate = Completer<void>();
      server.answers[write] = (_) async =>
          _FakeServer.json({'message': 'expiré'}, status: 401);
      server.answers[refreshPath] = (_) async {
        await gate.future;
        return late401
            ? _FakeServer.json({'message': 'révoqué'}, status: 401)
            : _FakeServer.json(server.login('A'));
      };
      // B déjà connue de l'appareil : elle s'ouvre sans attendre le réseau.
      await go('B');
      await go('A');
      final sent = api
          .post<dynamic>(write, options: auth)
          .then<Object?>((_) => null, onError: (Object e) => e);
      await until(() => hitsOn(refreshPath) == 1);
      online = false;
      expect(await go('B'), isNull);
      gate.complete();

      expect(errorOf(await sent), isA<SchoolChangedFailure>());
      expect(hitsOn(write), 1);
      await expectOpen('B');
      expect(await tokens.readRefreshToken(), isNotNull);
    });
  }

  test('D10 — une lecture demandée chez A et rendue après la bascule n est '
      'remise à personne', () async {
    for (final (method, next, expected) in [
      ('GET', 'B', isA<SchoolChangedFailure>()),
      // L'école d'avant l'a reçue : l'écran ne peut pas dire « pas envoyé ».
      ('POST', 'A', isA<UncertainOutcomeFailure>()),
    ]) {
      final gate = Completer<void>();
      server.answers['/$method'] = (_) async {
        await gate.future;
        return _FakeServer.json({'eleve': 'de l école quittée'});
      };
      final sent = api
          .request<dynamic>('/$method', options: auth.copyWith(method: method))
          .then<Object?>((r) => r, onError: (Object e) => e);
      await until(() => hitsOn('/$method') == 1);
      await go(next);
      gate.complete();
      expect(errorOf(await sent), expected);
    }
  });

  test(
    'D9 — un cycle de A encore en vol ne fait pas sauter celui de B',
    () async {
      final gate = Completer<void>();
      var pulls = 0;
      final connectivity = _MockConnectivity();
      when(connectivity.isOnline).thenAnswer((_) async => true);
      final coordinator =
          PullCoordinator(connectivity: connectivity, scope: tenant)
            ..registerHandler(
              _Pull(() async {
                if (pulls++ == 0) await gate.future;
                await tenant.query('outbox');
                return const PullOutcome.updated();
              }),
            );
      final fromA = coordinator.pullAll();
      await until(() => pulls == 1);
      await go('B');
      final fromB = await coordinator.pullAll();
      expect(fromB.updated, 1);
      gate.complete();
      expect((await fromA).skipped, isTrue);
    },
  );

  test('D6 — un tic de fraîcheur commencé sous A ne rouvre pas A', () async {
    final entry = (await switcher.prepare('B')).getOrElse(() => throw 'x');
    final tick = manager.evaluateFreshness();
    final entered = switcher.enter(entry);
    final lateTick = manager.evaluateFreshness();
    await Future.wait([tick, entered, lateTick]);
    await expectOpen('B');
  });

  test('D8 — B ouverte hors ligne : le jeton s aligne AVANT le premier '
      'envoi', () async {
    await go('B');
    await go('A');
    online = false;
    expect(await go('B'), isNull);
    await expectOpen('B');
    expect(await tokenSchool(), 'A');
    server.hits.clear();

    online = true;
    await Future.wait([
      for (var i = 0; i < 3; i++) api.post<dynamic>(write, options: auth),
    ]);
    expect(server.hits.first.path, switchPath);
    expect(hitsOn(switchPath), 1);
    expect(
      server.hits.where((h) => h.path == write).map((h) => h.tokenSchool),
      everyElement('B'),
    );
  });

  test('sans alignement possible, rien ne part', () async {
    await go('B');
    await go('A');
    online = false;
    await go('B');
    server.answers[switchPath] = (_) async =>
        _FakeServer.json({'message': 'panne'}, status: 503);
    server.hits.clear();

    final error = await api
        .post<dynamic>(write, options: auth)
        .then<Object?>((_) => null, onError: (Object e) => e);
    expect((error! as DioException).response, isNull);
    expect(errorOf(error), isA<NetworkFailure>());
    expect(hitsOn(write), 0);
  });

  test('hors ligne, une école jamais ouverte ici reste fermée', () async {
    online = false;
    expect(await go('C'), isA<SchoolNotOnDeviceFailure>());
    await expectOpen('A');
  });

  test(
    'bascule en 503 : on reste chez A, puis le second essai aboutit',
    () async {
      server.answers[switchPath] = (_) async =>
          _FakeServer.json({'message': 'panne'}, status: 503);
      expect(await go('B'), isA<ServerFailure>());
      await expectOpen('A');
      server.answers.remove(switchPath);
      expect(await go('B'), isNull);
      await expectOpen('B');
    },
  );

  test('accès retiré : on reste chez A, session et jetons gardés', () async {
    server.answers[switchPath] = (_) async => _FakeServer.json({
      'message': 'fermée',
      'code': 'FORBIDDEN',
      'detailCode': 'SCHOOL_NOT_ALLOWED',
    }, status: 403);
    expect(await go('B'), isA<SchoolAccessRevokedFailure>());
    await expectOpen('A');
    expect(access.isRevoked('B'), isTrue);
    expect(await manager.canAuthenticate(), isTrue);
  });

  test(
    'X-School-Access: REVOKED arrête la synchro de l école ouverte',
    () async {
      server.answers[write] = (_) async => _FakeServer.json(
        {'message': 'retiré', 'code': 'FORBIDDEN'},
        status: 403,
        headers: {
          'X-School-Access': ['REVOKED'],
        },
      );
      await expectLater(
        api.post<dynamic>(write, options: auth),
        throwsA(isA<DioException>()),
      );
      expect(await manager.canAuthenticate(), isFalse);
      expect(await dao.getSession(), isNotNull);
    },
  );

  test('compte désactivé : la session se ferme', () async {
    server.answers[switchPath] = (_) async =>
        _FakeServer.json({'message': 'désactivé'}, status: 401);
    expect(await go('B'), isA<AuthFailure>());
    expect(await dao.getSession(), isNull);
    expect(tenant.isAttached, isFalse);
  });

  test('SCHOOL_MISMATCH : une seule nouvelle tentative, jamais un conflit '
      'définitif', () async {
    server.answers[write] = (_) async => _FakeServer.json({
      'message': 'désaccord',
      'code': 'DUPLICATE',
      'detailCode': 'SCHOOL_MISMATCH',
    }, status: 409);
    final error = await api
        .post<dynamic>(write, options: auth)
        .then<Object?>((_) => null, onError: (Object e) => e);
    expect(hitsOn(write), 2);
    expect((error! as DioException).response, isNull);
  });

  test('arrêt net après la session locale, avant les jetons : on redémarre '
      'chez B', () async {
    await go('B');
    await go('A');
    online = false;
    await go('B');
    // Le stockage porte encore le profil et les jetons de A.
    final stored = (await tokens.readAuthSession())!;
    expect(stored.user.schoolId, 'A');
    final restored = await manager.withOpenSchool(stored);
    expect(restored.user.schoolId, 'B');
    expect(restored.permissions, ['droit.B']);
  });

  test(
    'connexion hors ligne : la dernière école ouverte sur l appareil',
    () async {
      await go('B');
      await manager.wipeSession();
      final result = await manager.loginOffline(
        email: 'promoteur@ecole.test',
        password: 'MotDePasse123',
      );
      expect(result.isRight(), isTrue);
      await expectOpen('B');
    },
  );
}
