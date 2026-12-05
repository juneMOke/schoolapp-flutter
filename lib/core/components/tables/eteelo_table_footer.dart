import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Pied d'une liste paginée : la plage affichée et les pages numérotées côte
/// à côte (empilées à l'étroit), puis, s'il y en a une, une note (ce que
/// reprend l'export…).
class EteeloTableFooter extends StatelessWidget {
  final String range;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageSelected;
  final String? note;

  /// `false` pendant un chargement : les numéros restent visibles, désarmés.
  final bool enabled;

  const EteeloTableFooter({
    super.key,
    required this.range,
    required this.currentPage,
    required this.totalPages,
    required this.onPageSelected,
    this.note,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final rangeText = Text(
      range,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
    final pages = totalPages > 1
        ? EteeloPageNumbers(
            currentPage: currentPage,
            totalPages: totalPages,
            onPageSelected: onPageSelected,
            enabled: enabled,
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < AppBreakpoints.tableFooterStackMax) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  rangeText,
                  if (pages != null) Center(child: pages),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: rangeText),
                if (pages != null)
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: pages,
                    ),
                  ),
              ],
            );
          },
        ),
        if (note case final note?) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            note,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}
