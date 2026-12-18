import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Derniers encaissements : les 5 plus récents ; l'œil ouvre la fiche (I6),
/// « Ouvrir le journal » l'onglet.
class FinDashLatestPanel extends StatelessWidget {
  final List<FinJournalLine> lines;
  final double width;
  final VoidCallback onJournal;
  final ValueChanged<FinJournalLine> onLine;

  const FinDashLatestPanel({
    super.key,
    required this.lines,
    required this.width,
    required this.onJournal,
    required this.onLine,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = width < AppBreakpoints.detailCompactMax;
    final open = EteeloButton.secondary(
      label: l10n.finDashOpenJournal,
      icon: Icons.arrow_forward_rounded,
      onPressed: onJournal,
      fullWidth: false,
    );
    return ResultsPanel(
      icon: Icons.receipt_long_outlined,
      tone: AppColors.finDashPartialInk,
      toneSoft: AppColors.finDashPartialFill,
      title: l10n.finDashLatestTitle,
      subtitle: l10n.finDashLatestSubtitle,
      action: narrow ? null : open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (narrow) ...[
            Align(alignment: AlignmentDirectional.centerStart, child: open),
            const SizedBox(height: AppSpacing.sm),
          ],
          for (final (i, line) in lines.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _Row(line: line, narrow: narrow, onOpen: () => onLine(line)),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final FinJournalLine line;
  final bool narrow;
  final VoidCallback onOpen;

  const _Row({required this.line, required this.narrow, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meta = [
      line.receiptNumber ?? l10n.finDashNoReceiptNumber,
      FinDashLabels.dayTime(line.paidAt, l10n, withAt: true),
      ?line.classroom,
    ].join(' · ');
    final name = line.displayName;
    return InkWell(
      onTap: onOpen,
      hoverColor: AppColors.rowHoverWarm,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            FinAvatar(name: name),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    meta,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (narrow) ...[
                    const SizedBox(height: AppSpacing.xs),
                    FinFeePills(line: line),
                  ],
                ],
              ),
            ),
            if (!narrow) ...[
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: FinFeePills(line: line, alignment: WrapAlignment.end),
              ),
            ],
            const SizedBox(width: AppSpacing.md),
            FinLineAmount(line: line),
            const SizedBox(width: AppSpacing.sm),
            FinEyeButton(
              tooltip: l10n.finDashOpenReceipt(line.receiptNumber ?? ''),
              onPressed: onOpen,
            ),
          ],
        ),
      ),
    );
  }
}
