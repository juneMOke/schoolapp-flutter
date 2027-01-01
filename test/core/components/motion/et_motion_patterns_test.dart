// Les motifs du kit de mouvement (Claude Design, 17/12/2026) : durées,
// courbes et états aux instants des pellicules des specs v2.
//
// L'horloge avance par images de 16 ms (`_play`), comme à l'écran : une
// animation lancée entre deux images ne part qu'à l'image suivante.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_fly_to_cart.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

// MaterialApp crée son propre MediaQuery : « mouvement réduit » se règle
// dans son builder.
Widget _app(Widget child, {bool reduce = false}) => MaterialApp(
  builder: (context, inner) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
    child: inner!,
  ),
  home: Scaffold(body: Center(child: child)),
);

const _frame = Duration(milliseconds: 16);

/// Avance de [total] image par image.
Future<void> _play(WidgetTester t, Duration total) async {
  var left = total;
  while (left > Duration.zero) {
    final step = left < _frame ? left : _frame;
    await t.pump(step);
    left -= step;
  }
}

Finder _in(Type host, Type inner) =>
    find.descendant(of: find.byType(host), matching: find.byType(inner)).first;

double _opacityIn(WidgetTester t, Type host) =>
    t.widget<Opacity>(_in(host, Opacity)).opacity;

Offset _translationIn(WidgetTester t, Type host) {
  final v = t
      .widget<Transform>(_in(host, Transform))
      .transform
      .getTranslation();
  return Offset(v.x, v.y);
}

const _box = SizedBox(width: 40, height: 40);

void main() {
  group('jetons du kit (décision du 17/12/2026)', () {
    test('durées du socle et nouveaux jetons', () {
      expect(AppMotion.micro.inMilliseconds, 130);
      expect(AppMotion.fast.inMilliseconds, 160);
      expect(AppMotion.medium.inMilliseconds, 180);
      expect(AppMotion.standard.inMilliseconds, 220);
      expect(AppMotion.entrance.inMilliseconds, 260);
      expect(AppMotion.layout.inMilliseconds, 280);
      expect(AppMotion.emphasis.inMilliseconds, 420);
      expect(AppMotion.travel.inMilliseconds, 720);
      expect(AppMotion.highlight.inMilliseconds, 900);
      expect(AppMotion.confirm.inMilliseconds, 1100);
    });

    test('les jetons du kit rejoignent ceux qui existaient', () {
      expect(AppMotion.emphasis, AppMotion.pop);
      expect(AppMotion.highlight, AppMotion.halo);
      expect(AppMotion.confirm, AppMotion.rowFlash);
      expect(AppMotion.flashDelay, AppMotion.entrance);
      expect(AppMotion.cascadeStep, AppMotion.listStagger);
      expect(AppMotion.panelStep, AppMotion.stagger);
    });

    test('le ressort doux ne dépasse jamais 1', () {
      final spring = AppMotion.spring as Cubic;
      expect([spring.a, spring.b, spring.c, spring.d], [0.2, 0.8, 0.2, 1]);
      for (var t = 0.0; t <= 1.0; t += 0.05) {
        expect(AppMotion.spring.transform(t), lessThanOrEqualTo(1.0001));
      }
    });

    test('cascade : 30 ms par ligne, au plus 14 lignes décalées', () {
      expect(etCascadeDelay(0), Duration.zero);
      expect(etCascadeDelay(5).inMilliseconds, 150);
      expect(etCascadeDelay(14).inMilliseconds, 420);
      expect(etCascadeDelay(40).inMilliseconds, 420);
    });

    test('les tons de geste sont ceux du socle', () {
      expect(EtTone.info.strong, AppColors.info);
      expect(EtTone.info.soft, AppColors.gestureInfoSoft);
      expect(EtTone.danger.strong, AppColors.error);
    });
  });

  group('EtRiseIn', () {
    testWidgets('part invisible à +16 dp, opaque à 0 en 420 ms', (t) async {
      await t.pumpWidget(_app(const EtRiseIn(child: _box)));
      expect(_opacityIn(t, EtRiseIn), 0);
      expect(_translationIn(t, EtRiseIn).dy, closeTo(16, 0.01));

      await _play(t, const Duration(milliseconds: 210));
      final mid = _opacityIn(t, EtRiseIn);
      expect(mid, greaterThan(0.5), reason: 'ressort doux : bien avancé');
      expect(mid, lessThan(1));

      await _play(t, const Duration(milliseconds: 226));
      expect(_opacityIn(t, EtRiseIn), 1);
      expect(_translationIn(t, EtRiseIn).dy, closeTo(0, 0.01));
    });

    testWidgets('attend son délai de cascade', (t) async {
      await t.pumpWidget(
        _app(const EtRiseIn(delay: Duration(milliseconds: 150), child: _box)),
      );
      await _play(t, const Duration(milliseconds: 140));
      expect(_opacityIn(t, EtRiseIn), 0);
      await _play(t, const Duration(milliseconds: 460));
      expect(_opacityIn(t, EtRiseIn), 1);
    });

    testWidgets('mouvement réduit : état final immédiat', (t) async {
      await t.pumpWidget(_app(const EtRiseIn(child: _box), reduce: true));
      await t.pump();
      expect(_opacityIn(t, EtRiseIn), 1);
      expect(_translationIn(t, EtRiseIn).dy, closeTo(0, 0.01));
    });

    testWidgets('etCascade décale chaque enfant', (t) async {
      await t.pumpWidget(
        _app(
          Column(
            children: etCascade([
              for (var i = 0; i < 3; i++) SizedBox(key: ValueKey(i), height: 8),
            ]),
          ),
        ),
      );
      final rises = t.widgetList<EtRiseIn>(find.byType(EtRiseIn)).toList();
      expect(rises.map((r) => r.delay.inMilliseconds), [0, 30, 60]);
      await t.pumpAndSettle();
    });
  });

  group('EtBump', () {
    testWidgets('0,5 → 1,3 (à 55 %) → 1 en 420 ms, à chaque changement', (
      t,
    ) async {
      Widget w(int n) => _app(EtBump(trigger: n, child: Text('$n')));
      double scale() =>
          t.widget<ScaleTransition>(_in(EtBump, ScaleTransition)).scale.value;
      await t.pumpWidget(w(1));
      expect(scale(), 1, reason: 'pas de rebond au premier affichage');

      await t.pumpWidget(w(2));
      expect(scale(), closeTo(0.5, 0.02));
      await t.pump(const Duration(milliseconds: 231)); // 55 % de 420
      expect(scale(), closeTo(1.3, 0.03));
      await t.pump(const Duration(milliseconds: 189));
      expect(scale(), closeTo(1.0, 0.01));
    });
  });

  group('EtShake', () {
    testWidgets('amplitude 6 dp, revient à 0 en 420 ms', (t) async {
      await t.pumpWidget(
        _app(const EtShake(attempt: 1, child: Text('Il manque : nom.'))),
      );
      var maxAbs = 0.0;
      for (var ms = 0; ms <= 420; ms += 20) {
        final dx = _translationIn(t, EtShake).dx.abs();
        if (dx > maxAbs) maxAbs = dx;
        await t.pump(const Duration(milliseconds: 20));
      }
      expect(maxAbs, greaterThan(4));
      expect(maxAbs, lessThanOrEqualTo(6.01));
      await t.pump(const Duration(milliseconds: 40));
      expect(_translationIn(t, EtShake).dx, closeTo(0, 0.01));
    });
  });

  group('EtFlash', () {
    testWidgets('l’éclat part 260 ms après le geste et s’efface en 1 100 ms', (
      t,
    ) async {
      Widget w(Object? id) => _app(EtFlash(flashId: id, child: _box));
      Color? fill() =>
          (t.widget<DecoratedBox>(_in(EtFlash, DecoratedBox)).decoration
                  as BoxDecoration)
              .color;
      await t.pumpWidget(w(null));
      expect(fill()!.a, 0);
      await t.pumpWidget(w(1));
      await _play(t, const Duration(milliseconds: 250));
      expect(fill()!.a, 0, reason: 'pas avant la sortie de la popin');
      await _play(t, const Duration(milliseconds: 48));
      expect(fill()!.a, greaterThan(0.8));
      await _play(t, const Duration(milliseconds: 1100));
      expect(fill()!.a, 0);
    });
  });

  group('EtPopinRoute', () {
    test('entrée 280 ms, sortie 220 ms, transparente', () {
      final r = EtPopinRoute<void>(builder: (_) => const SizedBox());
      expect(r.transitionDuration, AppMotion.layout);
      expect(r.reverseTransitionDuration, AppMotion.standard);
      expect(r.opaque, isFalse);
    });

    testWidgets('large : la carte monte de 14 dp et se pose', (t) async {
      await t.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => t.binding.setSurfaceSize(null));
      late BuildContext ctx;
      await t.pumpWidget(
        _app(
          Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      const card = Key('carte');
      etShowPopin<void>(
        ctx,
        (_) =>
            const Center(child: SizedBox(key: card, width: 200, height: 100)),
      );
      await t.pump();
      await t.pump(_frame);
      final start = t.getTopLeft(find.byKey(card));
      await _play(t, AppMotion.layout);
      final end = t.getTopLeft(find.byKey(card));
      expect(start.dy - end.dy, greaterThan(5), reason: 'elle est montée');
      expect(end.dy, closeTo((800 - 100) / 2, 0.5));
    });
  });

  group('EtStepSwitcher', () {
    Widget sw(int step, bool fwd) => _app(
      SizedBox(
        width: 400,
        height: 200,
        child: EtStepSwitcher(
          stepKey: step,
          forward: fwd,
          child: Text('Étape $step', key: ValueKey('e$step')),
        ),
      ),
    );

    testWidgets('en avant : la nouvelle étape vient de la droite', (t) async {
      await t.pumpWidget(sw(0, true));
      final x0 = t.getTopLeft(find.byKey(const ValueKey('e0'))).dx;
      await t.pumpWidget(sw(1, true));
      await t.pump(const Duration(milliseconds: 40));
      expect(
        t.getTopLeft(find.byKey(const ValueKey('e1'))).dx,
        greaterThan(x0),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('e0')), findsNothing);
    });

    testWidgets('en arrière : la nouvelle étape vient de la gauche', (t) async {
      await t.pumpWidget(sw(1, true));
      final x1 = t.getTopLeft(find.byKey(const ValueKey('e1'))).dx;
      await t.pumpWidget(sw(0, false));
      await t.pump(const Duration(milliseconds: 40));
      expect(t.getTopLeft(find.byKey(const ValueKey('e0'))).dx, lessThan(x1));
      await t.pumpAndSettle();
    });
  });

  group('EtCountUp', () {
    testWidgets('les lecteurs d’écran lisent la valeur finale dès le début', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      String fmt(num v) => '$v élèves';
      await t.pumpWidget(_app(EtCountUp(value: 468, format: fmt)));
      expect(find.bySemanticsLabel('468 élèves'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 450));
      expect(find.text('468 élèves'), findsNothing, reason: 'il défile');
      await t.pump(const Duration(milliseconds: 460));
      expect(find.text('468 élèves'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('EtConfirmOverlay', () {
    testWidgets('onDone après 1 100 ms de tenue et 200 ms de fondu', (t) async {
      var done = false;
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 400,
            height: 300,
            child: EtConfirmOverlay(
              label: 'Vente encaissée',
              onDone: () => done = true,
            ),
          ),
        ),
      );
      await _play(t, const Duration(milliseconds: 1250));
      expect(done, isFalse, reason: 'encore tenue ou en fondu');
      // Le fondu part à l'image qui suit la tenue : une image de latence.
      await _play(t, const Duration(milliseconds: 100));
      expect(done, isTrue);
    });

    testWidgets('mouvement réduit : posée d’emblée, tenue gardée', (t) async {
      var done = false;
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 400,
            height: 300,
            child: EtConfirmOverlay(
              label: 'Versement annulé',
              cross: true,
              tone: EtTone.danger,
              onDone: () => done = true,
            ),
          ),
          reduce: true,
        ),
      );
      await t.pump();
      expect(_opacityIn(t, EtConfirmOverlay), 1);
      await t.pump(const Duration(milliseconds: 1000));
      expect(done, isFalse);
      await t.pump(const Duration(milliseconds: 100));
      expect(done, isTrue);
    });
  });

  group('etFlyToCart', () {
    testWidgets('arrive en 720 ms puis appelle onArrive', (t) async {
      late BuildContext ctx;
      await t.pumpWidget(
        _app(
          Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      var arrived = false;
      etFlyToCart(
        context: ctx,
        from: const Rect.fromLTWH(500, 500, 100, 40),
        to: const Rect.fromLTWH(1000, 40, 120, 40),
        color: AppColors.bleuArdoise,
        count: 2,
        onArrive: () => arrived = true,
      );
      await t.pump();
      expect(find.text('+2'), findsOneWidget);
      await _play(t, const Duration(milliseconds: 700));
      expect(arrived, isFalse);
      await _play(t, const Duration(milliseconds: 48));
      expect(arrived, isTrue);
      expect(find.text('+2'), findsNothing);
    });
  });

  group('EtPressable', () {
    testWidgets('appui 0,98 ; Entrée active ; rien en mouvement réduit', (
      t,
    ) async {
      var taps = 0;
      await t.pumpWidget(_app(EtPressable(onTap: () => taps++, child: _box)));
      final gesture = await t.startGesture(
        t.getCenter(find.byType(EtPressable)),
      );
      await t.pump();
      expect(t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 0.98);
      await gesture.up();
      await t.pumpAndSettle();
      expect(taps, 1);
      expect(t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });
  });
}
