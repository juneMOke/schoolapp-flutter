import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_money_format.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'une ligne de mouvement dit (D5, R11).
abstract final class StockMovementText {
  static String kind(StockMovementKind kind, AppLocalizations l10n) =>
      switch (kind) {
        StockMovementKind.reception => l10n.boutiqueStockKindReception,
        StockMovementKind.inventory => l10n.boutiqueStockKindInventory,
        StockMovementKind.opening => l10n.boutiqueStockKindOpening,
        StockMovementKind.articleCreated => l10n.boutiqueStockKindCreated,
        StockMovementKind.articleUpdated => l10n.boutiqueStockKindUpdated,
        StockMovementKind.pricesChanged => l10n.boutiqueStockKindPrices,
        StockMovementKind.articleRetired => l10n.boutiqueStockKindRetired,
        StockMovementKind.articleRestored => l10n.boutiqueStockKindRestored,
        StockMovementKind.unknown => l10n.boutiqueStockKindOther,
      };

  static (IconData, EtTone) look(StockMovementKind kind) => switch (kind) {
    StockMovementKind.reception => (Icons.download_rounded, EtTone.ok),
    StockMovementKind.inventory ||
    StockMovementKind.opening => (Icons.checklist_rounded, EtTone.warn),
    StockMovementKind.pricesChanged => (Icons.sell_outlined, EtTone.info),
    StockMovementKind.articleRetired => (
      Icons.visibility_off_outlined,
      EtTone.neutral,
    ),
    StockMovementKind.articleRestored => (
      Icons.visibility_outlined,
      EtTone.info,
    ),
    _ => (Icons.edit_outlined, EtTone.info),
  };

  /// « Atelier Couture Gombe · 4 +6, 8 +6 (ans) · Mbala Thérèse », après le
  /// genre du mouvement.
  static String detail(
    StockMovement m, {
    required String currency,
    required Map<String, String> levelNames,
    required AppLocalizations l10n,
  }) => [
    ?m.supplier,
    ?_countedLine(m, l10n),
    for (final reason in InventoryGapReason.values)
      if (reason.wire == m.reasonCode) BoutiqueStockText.reason(reason, l10n),
    if (_sizes(m, l10n) case final sizes when sizes.isNotEmpty) sizes,
    if (_prices(m, currency, levelNames, l10n) case final prices
        when prices.isNotEmpty)
      prices,
    ?m.authorName,
    if (m.kind == StockMovementKind.inventory ||
        m.kind == StockMovementKind.opening)
      _time(m.occurredAt),
  ].join(' · ');

  static String _time(DateTime at) {
    final wall = SchoolTime.wallClock(at);
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(wall.hour)}:${two(wall.minute)}';
  }

  /// « théorique 30, compté 28 », pour un article sans taille.
  static String? _countedLine(StockMovement m, AppLocalizations l10n) {
    if (m.kind != StockMovementKind.inventory || m.sizes.length != 1) {
      return null;
    }
    final MovementSize(:size, :expected, :counted) = m.sizes.single;
    return size != null || expected == null || counted == null
        ? null
        : l10n.boutiqueStockExpectedCounted(expected, counted);
  }

  static String _sizes(StockMovement m, AppLocalizations l10n) {
    if (m.kind == StockMovementKind.opening) {
      final total = m.sizes.fold(0, (sum, s) => sum + (s.counted ?? 0));
      final bySize = [
        for (final s in m.sizes)
          if (s.size case final size?)
            '${articleSizeShort(size)} : ${s.counted ?? 0}',
      ];
      return bySize.isEmpty
          ? l10n.boutiqueStockCountedUnits(total)
          : _withUnit(bySize, m.sizeScheme, l10n);
    }
    // Sans taille, le nombre est déjà dans la pastille de droite.
    return _withUnit(
      [
        for (final s in m.sizes)
          if (s.size case final size? when (s.delta ?? 0) != 0)
            '${articleSizeShort(size)} ${BoutiqueStockText.signed(s.delta!)}',
      ],
      m.sizeScheme,
      l10n,
    );
  }

  static String _withUnit(
    List<String> parts,
    SizeScheme scheme,
    AppLocalizations l10n,
  ) {
    if (parts.isEmpty) return '';
    final text = parts.join(', ');
    return scheme == SizeScheme.age
        ? '$text ${l10n.boutiqueStockAgeUnit}'
        : text;
  }

  static String _prices(
    StockMovement m,
    String currency,
    Map<String, String> levelNames,
    AppLocalizations l10n,
  ) {
    String price(int? cents) =>
        cents == null ? '—' : BoutiqueMoneyFormat.compact(cents, currency);
    return [
      for (final p in m.prices)
        [
          if (p.levelId case final id?) levelNames[id] ?? '',
          '${price(p.oldInCents)} → ${price(p.newInCents)}',
        ].where((t) => t.isNotEmpty).join(' '),
    ].join(', ');
  }
}
