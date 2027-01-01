import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_pill.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut de la page d'un bulletin (R14) : revenir à la classe, passer au
/// voisin, l'élève, sa remise et l'impression.
class BulletinsDocumentHead extends StatelessWidget {
  final String classe;
  final String? niveau;
  final String etape;
  final List<BulletinRow> rows;
  final BulletinRow row;
  final VoidCallback onBack;
  final ValueChanged<BulletinRow> onGo;

  /// `null` : une impression se prépare déjà.
  final VoidCallback? onPrint;
  final VoidCallback? onDeliver;
  final VoidCallback? onCancelDelivery;

  const BulletinsDocumentHead({
    super.key,
    required this.classe,
    required this.niveau,
    required this.etape,
    required this.rows,
    required this.row,
    required this.onBack,
    required this.onGo,
    required this.onPrint,
    required this.onDeliver,
    required this.onCancelDelivery,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.resultsBannerText.copyWith(
      color: AppColors.textSecondary,
    );
    final index = rows.indexWhere((r) => r.key == row.key);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          row.fullName,
          style: AppTypography.rdSerif.copyWith(color: AppColors.bleuProfond),
        ),
        Text(
          [
            row.scelle ? l10n.bulletinsOfficial : l10n.bulletinsProvisional,
            ?niveau,
            l10n.bulletinsClassLabel(classe),
          ].join(' · '),
          style: muted,
        ),
      ],
    );
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        row.scelle
            ? BulletinsPill.of(l10n, row)
            : BulletinsPill.missing(
                icon: Icons.schedule_rounded,
                label: l10n.bulletinsDocumentProvisional,
              ),
        if (onDeliver != null)
          ResultsBoardButton(
            icon: Icons.check_rounded,
            label: l10n.bulletinsMarkDelivered,
            height: AppDimensions.rdHeroButton,
            onPressed: onDeliver,
          ),
        if (onCancelDelivery != null)
          ResultsBoardButton(
            icon: Icons.undo_rounded,
            label: l10n.bulletinsCancelDelivery,
            height: AppDimensions.rdHeroButton,
            onPressed: onCancelDelivery,
          ),
        ResultsBoardButton(
          primary: true,
          icon: Icons.print_outlined,
          label: l10n.bulletinsPrintOne,
          height: AppDimensions.rdHeroButton,
          onPressed: onPrint,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              children: [
                ResultsBoardButton(
                  icon: Icons.arrow_back_rounded,
                  label: l10n.bulletinsDocumentBack(classe),
                  height: AppDimensions.rdHeroButton,
                  onPressed: onBack,
                ),
                Text(etape, style: muted),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _NavButton(
                  icon: Icons.chevron_left_rounded,
                  label: l10n.bulletinsPrevious,
                  onPressed: index > 0 ? () => onGo(rows[index - 1]) : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Text(
                    l10n.bulletinsPosition(index + 1, rows.length),
                    style: muted.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                _NavButton(
                  icon: Icons.chevron_right_rounded,
                  label: l10n.bulletinsNext,
                  onPressed: index >= 0 && index < rows.length - 1
                      ? () => onGo(rows[index + 1])
                      : null,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth < AppBreakpoints.bulletinsNumberMin
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [heading, actions],
                )
              : Row(
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: AppSpacing.md),
                    actions,
                  ],
                ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final size = pointerTarget(context, AppDimensions.buNavButton);
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon, size: AppSpacing.sectionGap),
      style: IconButton.styleFrom(
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: AppColors.surfaceRaised,
        foregroundColor: AppColors.bleuArdoise,
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
    );
  }
}
