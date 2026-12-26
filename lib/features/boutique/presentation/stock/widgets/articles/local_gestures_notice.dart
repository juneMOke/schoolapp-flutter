import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/local_stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les réceptions et comptages de ce poste que le serveur n'a pas pris : ceux
/// qui attendent, et ceux qu'il a refusés, chacun avec sa raison. Rien ne
/// disparaît en silence.
class LocalGesturesNotice extends StatelessWidget {
  final List<LocalStockGesture> gestures;

  const LocalGesturesNotice({super.key, required this.gestures});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final refused = [
      for (final g in gestures)
        if (g.refused) g,
    ];
    final waiting = gestures.length - refused.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (refused.isNotEmpty)
          StockNote.tone(
            EtTone.danger,
            lead: '${l10n.boutiqueStockLocalRefused(refused.length)}.',
            text: [
              for (final g in refused) _line(g, l10n),
              l10n.boutiqueStockLocalRefusedHint,
            ].join('\n'),
          ),
        if (waiting > 0)
          StockNote.tone(
            EtTone.warn,
            icon: Icons.cloud_upload_outlined,
            text: '${l10n.boutiqueStockLocalPending(waiting)}.',
          ),
      ],
    );
  }

  static String _line(LocalStockGesture g, AppLocalizations l10n) {
    final kind = switch (g.kind) {
      StockGestureKind.reception => l10n.boutiqueStockKindReception,
      StockGestureKind.inventory => l10n.boutiqueStockKindInventory,
      StockGestureKind.opening => l10n.boutiqueStockKindOpening,
    };
    return '$kind · ${g.articleLabel} (${g.units}) : '
        '${BoutiqueStockText.refusal(g.refusedBecause, l10n)}.';
  }
}
