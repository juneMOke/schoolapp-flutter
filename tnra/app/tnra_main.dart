// Point d'entrée du TNRA : la vraie application, pilotée en HTTP depuis ce
// poste seulement (127.0.0.1). Il n'est compilé que par `tnra/tnra.sh` ; rien
// dans `lib/` ne l'importe, il ne part donc jamais dans une version livrée.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_gateway.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/auth/data/services/token_storage_service.dart';
import 'package:school_app_flutter/main.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

final _size = ValueNotifier<Size>(const Size(1440, 900));
final _scale = ValueNotifier<double>(1);
final _boundary = GlobalKey();
final _errors = <String>[];
int _pointer = 9000;

/// Une souris à part : celle du poste peut passer au-dessus de la fenêtre.
const _mouse = 9001;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    // L'élément en cause, que Flutter nomme à la fin de son rapport.
    final report = d.toString();
    final cause = report.indexOf('error-causing');
    _errors.add(
      '${d.exceptionAsString()} | ${d.context}'
      '${cause < 0 ? '' : ' | ${report.substring(cause).split('\n').take(3).join(' ')}'}',
    );
    previous?.call(d);
  };
  await configureDependencies();
  // Le sélecteur de fichiers est une fenêtre du système : personne ne peut y
  // cliquer ici. Tout le reste de la capture est celui de l'application.
  await getIt.unregister<DocumentCaptureGateway>();
  getIt.registerLazySingleton<DocumentCaptureGateway>(_GivenFile.new);
  UrlLauncherPlatform.instance = _NotedLinks();
  // Couper le relais ne change pas l'interface du poste : l'application se
  // croirait en ligne. `/reseau?on=0` la dit coupée, pour de vrai.
  await getIt.unregister<ConnectivityService>();
  getIt.registerSingleton<ConnectivityService>(_SwitchedNetwork());
  runApp(const _Harness());
  final server = await HttpServer.bind(
    InternetAddress.loopbackIPv4,
    int.parse(Platform.environment['TNRA_PORT'] ?? '8798'),
  );
  server.listen((r) async {
    try {
      final out = await _handle(r.uri.path, r.uri.queryParameters);
      r.response.headers.contentType = ContentType.text;
      r.response.add(utf8.encode('$out\n'));
    } catch (e, s) {
      r.response.statusCode = 500;
      r.response.add(
        utf8.encode('$e\n${s.toString().split('\n').take(6).join('\n')}\n'),
      );
    }
    await r.response.close();
  });
}

/// Le fichier que le scénario a posé (`/fichier?path=…`), à la place de la
/// photo ou du choix ; sans fichier, un faux bon de caisse.
class _GivenFile implements DocumentCaptureGateway {
  static String? path;

  @override
  Future<RawCapture?> acquire(
    DocumentCaptureMode mode, {
    DocumentCapturePolicy policy = DocumentCapturePolicy.staffDocument,
  }) async {
    final given = path;
    if (given != null) {
      return RawCapture(
        bytes: await File(given).readAsBytes(),
        fileName: given.split('/').last,
      );
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(const Color(0xFFFDFBF5), BlendMode.src);
    for (var y = 60.0; y < 330; y += 40) {
      canvas.drawRect(
        Rect.fromLTWH(50, y, 200 - y % 60, 8),
        Paint()..color = const Color(0xFF6B7B8A),
      );
    }
    final image = await recorder.endRecording().toImage(300, 400);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return RawCapture(bytes: data!.buffer.asUint8List(), fileName: 'bon.png');
  }
}

/// Le réseau du poste, qu'un scénario coupe et rend.
class _SwitchedNetwork implements ConnectivityService {
  static final _changes = StreamController<bool>.broadcast();
  static bool _online = true;

  static void turn({required bool on}) {
    _online = on;
    _changes.add(on);
  }

  @override
  Future<bool> isOnline() async => _online;

  @override
  Stream<bool> get onStatusChange => _changes.stream;
}

/// Un lien externe (WhatsApp, téléphone) se note au lieu de s'ouvrir : aucun
/// message ne part du poste. Le scénario le relit par `/lien`.
class _NotedLinks extends UrlLauncherPlatform {
  static String? last;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    last = url;
    return true;
  }
}

class _Harness extends StatelessWidget {
  const _Harness();
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_size, _scale]),
    builder: (context, _) => Directionality(
      textDirection: TextDirection.ltr,
      child: FittedBox(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: _boundary,
          child: SizedBox.fromSize(
            size: _size.value,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: _size.value,
                textScaler: TextScaler.linear(_scale.value),
                // Des captures stables, quel que soit le réglage du poste.
                disableAnimations: true,
              ),
              child: const MyApp(),
            ),
          ),
        ),
      ),
    ),
  );
}

RenderRepaintBoundary get _root =>
    _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;

Iterable<Element> _all() sync* {
  final stack = <Element>[_boundary.currentContext! as Element];
  while (stack.isNotEmpty) {
    final e = stack.removeLast();
    yield e;
    final kids = <Element>[];
    e.debugVisitOnstageChildren(kids.add);
    stack.addAll(kids.reversed);
  }
}

typedef _Hit = ({String text, Rect rect, RenderBox box});

List<_Hit> _texts() => [
  for (final e in _all())
    if (e.renderObject case final RenderParagraph p
        when e is RenderObjectElement && p.hasSize && p.attached)
      (
        text: p.text.toPlainText(includePlaceholders: false),
        rect: MatrixUtils.transformRect(
          p.getTransformTo(_root),
          Offset.zero & p.size,
        ),
        box: p,
      ),
];

Future<void> _tapAt(Offset local) async {
  final g = _root.localToGlobal(local);
  final id = _pointer++;
  final b = GestureBinding.instance;
  b.handlePointerEvent(
    PointerDownEvent(
      pointer: id,
      position: g,
      device: _mouse,
      kind: PointerDeviceKind.mouse,
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 60));
  b.handlePointerEvent(
    PointerUpEvent(
      pointer: id,
      position: g,
      device: _mouse,
      kind: PointerDeviceKind.mouse,
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 500));
}

/// Le compte et l'école que porte un jeton, ou rien.
Map<String, Object?>? _claims(String? token) {
  final parts = (token ?? '').split('.');
  if (parts.length != 3) return null;
  final json =
      jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))))
          as Map<String, dynamic>;
  return {'uid': json['uid'], 'ecole': json['schoolId']};
}

String _r(Rect r) =>
    '${r.left.round()},${r.top.round()} ${r.width.round()}x${r.height.round()}';

Future<String> _handle(String path, Map<String, String> q) async {
  double d(String k, [double v = 0]) => double.tryParse(q[k] ?? '') ?? v;
  switch (path) {
    case '/size':
      _size.value = Size(d('w', 1440), d('h', 900));
      _scale.value = d('ts', 1);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return 'ok';
    case '/go' || '/where' || '/pop':
      final ctx = _all().firstWhere((e) => GoRouter.maybeOf(e) != null);
      final router = GoRouter.of(ctx);
      if (path == '/go') router.go(q['to']!);
      if (path == '/pop') {
        final nav = _all().whereType<StatefulElement>().firstWhere(
          (e) => e.state is NavigatorState,
        );
        await (nav.state as NavigatorState).maybePop();
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return '${router.routerDelegate.currentConfiguration.uri}';
    case '/lien':
      final link = _NotedLinks.last;
      _NotedLinks.last = null;
      return link ?? '';
    case '/fichier':
      _GivenFile.path = q['path'];
      return 'ok';
    // Referme fenêtres et menus sans leur demander : un scénario repart net.
    // Les popins v2 ne sont pas des PopupRoute : tout ce qui n'est pas une page
    // du routeur s'en va.
    case '/fermer':
      final nav = _all().whereType<StatefulElement>().firstWhere(
        (e) => e.state is NavigatorState,
      );
      (nav.state as NavigatorState).popUntil(
        (r) => r.isFirst || r.settings is Page,
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return 'ok';
    case '/texts':
      return _texts()
          .where((t) => t.text.trim().isNotEmpty)
          .map((t) => '${_r(t.rect)} | ${t.text.replaceAll('\n', ' ⏎ ')}')
          .join('\n');
    // Ce que contiennent les champs de saisie, dans l'ordre de `/type`.
    case '/champs':
      return [
        for (final e in _all())
          if (e is StatefulElement && e.state is EditableTextState)
            (e.state as EditableTextState).textEditingValue.text.replaceAll(
              '\n',
              ' ⏎ ',
            ),
      ].map((text) => '=$text').join('\n');
    case '/tap':
      if (q.containsKey('x')) {
        await _tapAt(Offset(d('x'), d('y')));
        return 'ok';
      }
      final w = q['text']!;
      final exact = _texts().where((t) => t.text.trim() == w).toList();
      final hits = exact.isNotEmpty
          ? exact
          : _texts().where((t) => t.text.contains(w)).toList();
      if (hits.isEmpty) return 'INTROUVABLE $w';
      final h = hits[d('n').toInt().clamp(0, hits.length - 1)];
      h.box.showOnScreen();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final p = h.box;
      await _tapAt(
        MatrixUtils.transformRect(
          p.getTransformTo(_root),
          Offset.zero & p.size,
        ).center,
      );
      return 'tap ${_r(h.rect)} (${hits.length} trouvés)';
    case '/type':
      final fields = [
        for (final e in _all())
          if (e is StatefulElement && e.state is EditableTextState)
            e.state as EditableTextState,
      ];
      final f = q.containsKey('n')
          ? fields[d('n').toInt()]
          : fields.firstWhere((s) => s.widget.focusNode.hasFocus);
      f.widget.focusNode.requestFocus();
      final v = q['text'] ?? '';
      f.userUpdateTextEditingValue(
        TextEditingValue(
          text: v,
          selection: TextSelection.collapsed(offset: v.length),
        ),
        SelectionChangedCause.keyboard,
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return 'ok (${fields.length} champs)';
    case '/scroll':
      GestureBinding.instance.handlePointerEvent(
        PointerScrollEvent(
          device: _mouse,
          position: _root.localToGlobal(
            Offset(
              d('x', _size.value.width / 2),
              d('y', _size.value.height / 2),
            ),
          ),
          scrollDelta: Offset(d('dx'), d('dy')),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return 'ok';
    case '/shot':
      final img = await _root.toImage(pixelRatio: d('r', 1));
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      await File(q['path']!).writeAsBytes(bytes!.buffer.asUint8List());
      return '${img.width}x${img.height}';
    // Glisser d'un point à un autre, à la souris ou au doigt (`touch=1`, après
    // un appui long).
    case '/glisser':
      final touch = q['touch'] == '1';
      final kind = touch ? PointerDeviceKind.touch : PointerDeviceKind.mouse;
      final id = _pointer++;
      final device = touch ? 0 : _mouse;
      final from = _root.localToGlobal(Offset(d('x'), d('y')));
      final to = _root.localToGlobal(Offset(d('x2'), d('y2')));
      final b = GestureBinding.instance;
      b.handlePointerEvent(
        PointerDownEvent(
          pointer: id,
          position: from,
          device: device,
          kind: kind,
        ),
      );
      await Future<void>.delayed(Duration(milliseconds: touch ? 800 : 80));
      var last = from;
      for (var i = 1; i <= 12; i++) {
        final next = Offset.lerp(from, to, i / 12)!;
        b.handlePointerEvent(
          PointerMoveEvent(
            pointer: id,
            position: next,
            delta: next - last,
            device: device,
            kind: kind,
          ),
        );
        last = next;
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
      b.handlePointerEvent(
        PointerUpEvent(pointer: id, position: to, device: device, kind: kind),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return 'ok';
    case '/reseau':
      _SwitchedNetwork.turn(on: q['on'] != '0');
      return 'ok';
    // Une souris qui passe sans appuyer : survols de carte et de grille.
    case '/survol':
      GestureBinding.instance.handlePointerEvent(
        PointerHoverEvent(
          device: _mouse,
          kind: PointerDeviceKind.mouse,
          position: _root.localToGlobal(Offset(d('x'), d('y'))),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return 'ok';
    // Qui travaille, dans quelle école, avec le jeton de quelle école : la base
    // de l'appareil est chiffrée. Le jeton lui-même ne sort pas.
    case '/session':
      final manager = getIt<AuthSessionManager>();
      final session = await getIt<TokenStorageService>().readAuthSession();
      final open = manager.openSchoolId;
      return jsonEncode({
        'ecole': open,
        'jeton': _claims(session?.accessToken),
        'attente': open == null ? 0 : await getIt<OutboxDao>().pendingCount(),
        'erreurs': open == null ? 0 : await getIt<OutboxDao>().errorCount(),
      });
    // Les squelettes ne bougent pas, animations coupées : seul l'arbre les
    // distingue d'une page finie.
    case '/skeletons':
      return '${_all().where((e) => '${e.widget.runtimeType}'.contains('Skeleton')).length}';
    case '/errors':
      final out = _errors.join('\n---\n');
      _errors.clear();
      return out.isEmpty ? 'aucune' : out;
  }
  return 'inconnu $path';
}
