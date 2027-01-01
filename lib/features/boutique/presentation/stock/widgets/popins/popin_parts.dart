import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une fenêtre de saisie : un appui à côté ne perd pas ce qui est tapé.
Future<T?> showStockForm<T>(BuildContext context, Widget popin) =>
    etShowPopin<T>(
      context,
      (_) => popin,
      blurred: true,
      overShell: true,
      barrierDismissible: false,
    );

/// La phrase sous le titre, dans la tête bleue.
class PopinIntro extends StatelessWidget {
  final String text;

  const PopinIntro(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Text(
      text,
      style: AppTypography.finance.copyWith(color: AppColors.kubaBannerOnMuted),
    ),
  );
}

/// Le titre d'une carte de popin : icône et libellé gras.
class PopinCardTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color color;

  const PopinCardTitle({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor = AppColors.bleuArdoise,
    this.color = AppColors.financeInk,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: AppDimensions.finFeesEditIcon, color: iconColor),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: Text(
          label,
          style: AppTypography.titleSmall.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

/// Un bloc qui dépend du choix de l'article : il descend de 6 dp (M4).
class PopinDrop extends StatelessWidget {
  final Widget child;

  const PopinDrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => EtRiseIn(
    duration: AppMotion.entrance,
    offset: const Offset(0, -AppDimensions.boutiqueStockDropBlock),
    child: child,
  );
}

/// L'enregistrement refusé, dit dans la fenêtre : la saisie reste.
class PopinFailure extends StatelessWidget {
  final Failure failure;

  const PopinFailure(this.failure, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: StockNote.tone(
      EtTone.danger,
      text: BoutiqueStockText.failure(failure, AppLocalizations.of(context)!),
    ),
  );
}
