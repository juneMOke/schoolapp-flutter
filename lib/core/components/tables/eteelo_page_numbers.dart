import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pagination par numéros : « ← 1 2 3 → », la page courante pleine.
///
/// À côté de [DataTablePaginationBar] (« Page 1 / 3 »), pour une liste dont on
/// veut pouvoir sauter à une page précise. Les numéros qui ne tiennent pas
/// dans la largeur offerte se replient en « … » autour de la première, de la
/// courante et de la dernière page ; quand même « 1 … 5 … 9 » ne tient pas
/// (téléphone), une fenêtre de pages voisines entoure la courante. Chaque case est une cible de 48 dp.
class EteeloPageNumbers extends StatelessWidget {
  /// Page courante, à partir de 1.
  final int currentPage;
  final int totalPages;

  /// Page demandée, à partir de 1.
  final ValueChanged<int> onPageSelected;

  /// `false` pendant un chargement : les cases restent visibles mais
  /// n'acceptent plus d'appui, pour ne pas empiler les demandes.
  final bool enabled;

  const EteeloPageNumbers({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageSelected,
    this.enabled = true,
  });

  static const double _slot = AppDimensions.minTouchTarget;

  /// Les cases à montrer pour [maxSlots] places : un numéro, ou `null` pour
  /// « … ». Exposé pour être vérifié sans rendu.
  static List<int?> slotsFor(int current, int total, int maxSlots) {
    if (total <= maxSlots) return [for (var p = 1; p <= total; p++) p];
    if (maxSlots < 5) {
      // Trop étroit pour les « … » : des pages voisines, la courante au
      // milieu autant que possible, sans sortir de 1…total.
      final width = maxSlots < 1 ? 1 : maxSlots;
      final start = (current - (width - 1) ~/ 2).clamp(1, total - width + 1);
      return [for (var p = start; p < start + width; p++) p];
    }
    final head = maxSlots - 2;
    if (current <= head - 1) {
      return [for (var p = 1; p <= head; p++) p, null, total];
    }
    if (current >= total - (head - 2)) {
      return [1, null, for (var p = total - head + 1; p <= total; p++) p];
    }
    final middle = maxSlots - 4;
    final start = current - (middle - 1) ~/ 2;
    return [
      1,
      null,
      for (var p = start; p < start + middle; p++) p,
      null,
      total,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.hasBoundedWidth
            ? ((constraints.maxWidth - 2 * _slot) / _slot).floor()
            : 7;
        final slots = slotsFor(currentPage, totalPages, room.clamp(1, 9));
        return Semantics(
          container: true,
          label: l10n.paginationNavigationLabel,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PageBox(
                tooltip: l10n.previousPage,
                onTap: enabled && currentPage > 1
                    ? () => onPageSelected(currentPage - 1)
                    : null,
                child: const Icon(Icons.arrow_back_rounded, size: 18),
              ),
              for (final page in slots)
                if (page == null)
                  const SizedBox(
                    width: _slot,
                    child: Center(child: Text('…')),
                  )
                else
                  _PageBox(
                    tooltip: page == currentPage
                        ? l10n.paginationCurrentPage(page)
                        : l10n.paginationGoToPage(page),
                    selected: page == currentPage,
                    onTap: !enabled || page == currentPage
                        ? null
                        : () => onPageSelected(page),
                    child: Text('$page'),
                  ),
              _PageBox(
                tooltip: l10n.nextPage,
                onTap: enabled && currentPage < totalPages
                    ? () => onPageSelected(currentPage + 1)
                    : null,
                child: const Icon(Icons.arrow_forward_rounded, size: 18),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PageBox extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onTap;
  final bool selected;
  final Widget child;

  const _PageBox({
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null || selected;
    final foreground = selected
        ? AppColors.blancCasse
        : (enabled ? AppColors.textPrimary : AppColors.textMuted);
    return Semantics(
      button: !selected,
      selected: selected,
      enabled: enabled,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brSm,
          child: SizedBox.square(
            dimension: EteeloPageNumbers._slot,
            child: Center(
              child: AnimatedContainer(
                duration: AppMotion.fast,
                width: AppDimensions.pageNumberBoxSize,
                height: AppDimensions.pageNumberBoxSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.bleuArdoise : AppColors.surface,
                  borderRadius: AppRadius.brSm,
                  border: Border.all(
                    color: selected ? AppColors.bleuArdoise : AppColors.border,
                  ),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: DefaultTextStyle.merge(
                    style: AppTypography.labelMedium.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
