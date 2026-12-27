import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une pastille d'état de la trésorerie : une icône et un mot, au ton de
/// l'état.
class TreasuryBadge extends StatelessWidget {
  final String label;
  final Color ink;
  final Color fill;
  final Color? border;
  final IconData? icon;

  /// Collée à une ligne de texte secondaire : sans marge verticale.
  final bool dense;

  const TreasuryBadge({
    super.key,
    required this.label,
    required this.ink,
    required this.fill,
    this.border,
    this.icon,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final glyph = icon;
    final border = this.border;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: dense ? 0 : AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: fill,
        border: border == null ? null : Border.all(color: border),
        borderRadius: AppRadius.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            Icon(glyph, size: AppSpacing.md, color: ink),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
