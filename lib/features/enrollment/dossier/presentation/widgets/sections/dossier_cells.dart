import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_text.dart';

/// Une case en lecture (`PdCell`) : libellé, valeur. [missing] dit
/// « À compléter » en ocre au lieu de « — » (R4).
class DossierCell {
  final String label;
  final String value;
  final bool missing;

  const DossierCell(this.label, this.value, {this.missing = false});
}

/// La grille des cases : 3 colonnes, 2 dès 560 de carte, une en dessous
/// (Q10).
class DossierCellGrid extends StatelessWidget {
  final List<DossierCell> cells;

  const DossierCellGrid({super.key, required this.cells});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = dossierFieldColumns(box.maxWidth);
      final width = (box.maxWidth - PdDim.cellGap * (columns - 1)) / columns;
      return Wrap(
        spacing: PdDim.cellGap,
        runSpacing: AppSpacing.md,
        children: [
          for (final cell in cells) SizedBox(width: width, child: _Cell(cell)),
        ],
      );
    },
  );
}

class _Cell extends StatelessWidget {
  final DossierCell cell;

  const _Cell(this.cell);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        cell.label,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        cell.value,
        style: cell.missing
            ? PdText.value.copyWith(color: AppColors.warningInk)
            : PdText.value,
      ),
    ],
  );
}

/// Le vide en pointillé d'une section (R4) : « Ajouter la commune et le
/// quartier », « Ajouter un tuteur »… Un appui ouvre la section (I4) quand
/// [onTap] est donné.
class DossierDashedEmpty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? hint;
  final Color tone;
  final VoidCallback? onTap;

  /// Centré (adresse, tuteurs) ou en ligne (première scolarisation).
  final bool centered;

  const DossierDashedEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.tone,
    this.hint,
    this.onTap,
    this.centered = true,
  });

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;
    final text = [
      Text(
        title,
        textAlign: centered ? TextAlign.center : TextAlign.start,
        style: AppTypography.bodyMedium.copyWith(
          color: centered ? tone : AppColors.textPrimary,
          fontWeight: centered ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      if (hint != null)
        Text(
          hint,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ];
    final glyph = Icon(icon, size: PdDim.sectionGlyph, color: tone);
    final inner = centered
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              glyph,
              const SizedBox(height: AppSpacing.xs),
              ...text,
            ],
          )
        : Row(
            children: [
              glyph,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: text,
                ),
              ),
            ],
          );
    // Le pointillé se peint PAR-DESSUS le fond teinté (sinon il le cache).
    final box = CustomPaint(
      foregroundPainter: DashedRRectPainter(
        color: PdTones.line(tone),
        borderRadius: AppRadius.brMd,
        dash: PdDim.dashWidth,
        gap: PdDim.dashGap,
      ),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: PdTones.faint(tone),
          borderRadius: AppRadius.brMd,
        ),
        alignment: centered ? Alignment.center : Alignment.centerLeft,
        child: inner,
      ),
    );
    final tap = onTap;
    if (tap == null) return box;
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: tap, borderRadius: AppRadius.brMd, child: box),
      ),
    );
  }
}
