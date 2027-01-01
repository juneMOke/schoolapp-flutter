import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 1–10 sur 536 reçus » et les numéros de page ; inactifs pendant une
/// relecture (règle v1).
class FinJournalFooter extends StatelessWidget {
  final FinJournalPage page;
  final bool enabled;
  final ValueChanged<int> onPage;

  const FinJournalFooter({
    super.key,
    required this.page,
    required this.enabled,
    required this.onPage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final from = page.page * page.size + 1;
    final to = from + page.lines.length - 1;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        Text(
          l10n.finDashJournalRange(
            formatCount(from),
            formatCount(to),
            formatCount(page.totalElements),
          ),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (page.totalPages > 1)
          EteeloPageNumbers(
            currentPage: page.page + 1,
            totalPages: page.totalPages,
            enabled: enabled,
            onPageSelected: (p) => onPage(p - 1),
          ),
      ],
    );
  }
}
