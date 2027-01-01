import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les crans du zoom d'un lecteur, en pour cent.
abstract final class ReaderZoom {
  static const int min = 50;
  static const int max = 200;
  static const int step = 25;
  static const int fit = 100;

  static int clamp(int value) => value.clamp(min, max);
}

/// La barre au-dessus du papier : ce qu'on lit ([lead]), et son zoom.
/// [onZoom] nul : rien à agrandir (attente, feuille Excel), pas de boutons.
class ReaderBar extends StatelessWidget {
  final Widget lead;
  final int zoom;
  final ValueChanged<int>? onZoom;

  const ReaderBar({
    super.key,
    required this.lead,
    this.zoom = ReaderZoom.fit,
    this.onZoom,
  });

  /// L'encre des mots de la barre.
  static TextStyle get label => AppTypography.labelSmall.copyWith(
    fontWeight: FontWeight.w600,
    color: AppColors.financeBodyInk,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onZoom = this.onZoom;
    return ColoredBox(
      color: AppColors.finReceiptBar,
      child: Padding(
        padding: const EdgeInsets.only(left: AppDimensions.finReceiptGap),
        child: Row(
          children: [
            Expanded(child: lead),
            if (onZoom != null) ...[
              ReaderSquareButton(
                icon: Icons.remove_rounded,
                tooltip: l10n.finReceiptZoomOut,
                onPressed: zoom > ReaderZoom.min
                    ? () => onZoom(zoom - ReaderZoom.step)
                    : null,
              ),
              Text(
                l10n.finReceiptZoomValue(zoom),
                style: label.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.financeInk,
                ),
              ),
              ReaderSquareButton(
                icon: Icons.add_rounded,
                tooltip: l10n.finReceiptZoomIn,
                onPressed: zoom < ReaderZoom.max
                    ? () => onZoom(zoom + ReaderZoom.step)
                    : null,
              ),
              TextButton(
                onPressed: zoom == ReaderZoom.fit
                    ? null
                    : () => onZoom(ReaderZoom.fit),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.financeInk,
                  minimumSize: const Size(
                    0,
                    AppDimensions.finReceiptZoomButton,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  visualDensity: VisualDensity.standard,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  textStyle: label,
                  side: const BorderSide(color: AppColors.finReceiptBorder),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brSm,
                  ),
                ),
                child: Text(l10n.finReceiptZoomFit),
              ),
            ] else
              const SizedBox(height: AppDimensions.minTouchTarget),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

/// Un petit bouton carré (− / +) : 27 dp à l'œil, 48 dp sous le doigt.
class ReaderSquareButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const ReaderSquareButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, size: AppDimensions.finReceiptButtonIcon),
    style: IconButton.styleFrom(
      foregroundColor: AppColors.financeInk,
      backgroundColor: AppColors.surfaceRaised,
      padding: EdgeInsets.zero,
      minimumSize: const Size.square(AppDimensions.finReceiptZoomButton),
      fixedSize: const Size.square(AppDimensions.finReceiptZoomButton),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.padded,
      side: const BorderSide(color: AppColors.finReceiptBorder),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
    ),
  );
}

/// Le « bureau » gris-bleu à points sur lequel le papier est posé.
class ReaderDeskPainter extends CustomPainter {
  const ReaderDeskPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.finReceiptDesk,
    );
    final dot = Paint()..color = AppColors.finReceiptDeskDot;
    const step = AppDimensions.finReceiptDotStep;
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), AppDimensions.finReceiptDotSize, dot);
      }
    }
  }

  @override
  bool shouldRepaint(ReaderDeskPainter old) => false;
}
