import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/pending_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';

/// Les vecteurs partagés avec le back (`src/test/resources/boutique/`) :
/// recopiés tels quels, jamais ajustés ici pour faire passer un test.
void main() {
  List<Map<String, dynamic>> cases(String name) =>
      ((jsonDecode(
                    File(
                      'test/fixtures/boutique/$name-vectors.json',
                    ).readAsStringSync(),
                  )
                  as Map<String, dynamic>)['cases']
              as List)
          .cast<Map<String, dynamic>>();

  test('niveau : disponible et alerte', () {
    for (final c in cases('stock-level')) {
      final onHand = c['onHand'] as int;
      final level = StockLevel(
        productId: 'p',
        onHand: math.max(0, onHand),
        overdrawn: math.max(0, -onHand),
        reserved: c['reserved'] as int,
        opened: true,
      );
      expect(level.available, c['available'], reason: '$c');
      final alert = switch (level.stateFor(c['threshold'] as int)) {
        StockState.outOfStock => 'OUT_OF_STOCK',
        StockState.low => 'LOW',
        StockState.available || StockState.notOpened => 'NONE',
      };
      expect(alert, c['alert'], reason: '$c');
    }
  });

  test('statut d’une vente', () {
    for (final c in cases('sale-status')) {
      final status = SaleStatus.of(
        cancelled: c['cancelled'] as bool,
        remaining: [c['remaining'] as int],
      );
      expect(status.wire, c['status'], reason: '$c');
    }
  });

  group('comptage', () {
    int ms(Object? iso) =>
        DateTime.parse(iso! as String).millisecondsSinceEpoch;

    PendingStockFact factOf(Map<String, dynamic> m) {
      final key = ('p', m['size'] as String?);
      final at = ms(m['occurredAt']);
      final quantity = m['quantity'] as int;
      return switch (m['kind']) {
        'COUNT' => PendingCount(key, at, m['counted'] as int),
        'RECEPTION' => PendingReception(key, at, quantity),
        // Une remise négative est un retour en rayon.
        'DELIVERY' || 'RETURN' => PendingSale(
          key,
          at,
          quantity: -quantity,
          delivered: -quantity,
        ),
        final other => throw StateError('mouvement inconnu : $other'),
      };
    }

    void check(Map<StockKey, StockLevel> levels, Map<String, dynamic> c) {
      expect(levels.values.any((l) => l.opened), c['opened']);
      expect(levels, hasLength((c['levels'] as List).length));
      for (final raw in c['levels'] as List) {
        final expected = raw as Map<String, dynamic>;
        final level = levels[('p', expected['size'] as String?)]!;
        expect(level.onHand - level.overdrawn, expected['onHand']);
        final counted = expected['countedAt'];
        expect(
          level.countedAt == null ? null : ms(level.countedAt),
          counted == null ? null : ms(counted),
        );
      }
    }

    for (final c in cases('stock-count')) {
      final facts = [
        for (final m in c['movements'] as List)
          factOf(m as Map<String, dynamic>),
      ];
      test('${c['name']}', () => check(replayPendingStock({}, facts), c));

      // Le même résultat quand le serveur connaît déjà le premier comptage et
      // que le reste attend encore sur la tablette.
      if (facts.first is PendingCount) {
        test('${c['name']} — premier comptage déjà servi', () {
          final server = replayPendingStock({}, [facts.first]);
          check(replayPendingStock(server, facts.sublist(1)), c);
        });
      }
    }
  });
}
