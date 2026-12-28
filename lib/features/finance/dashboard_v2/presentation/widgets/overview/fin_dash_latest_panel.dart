import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/fin_dash_pill_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Derniers encaissements : les 5 plus récents ; l'œil ouvre la fiche (I6),
/// « Ouvrir le journal » l'onglet. Comme le journal (maquette 08) : les
/// étiquettes collées au montant, le montant dans une colonne fixe alignée à
/// droite, l'œil au bord ; survol chaud et éclat au retour du reçu.
class FinDashLatestPanel extends StatelessWidget {
  final List<FinJournalLine> lines;
  final double width;
  final VoidCallback onJournal;
  final ValueChanged<FinJournalLine> onLine;
  final Map<String, Color> feeColors;
  final FinLineFlash? flash;

  const FinDashLatestPanel({
    super.key,
    required this.lines,
    required this.width,
    required this.onJournal,
    required this.onLine,
    this.feeColors = const {},
    this.flash,
  });

  static const List<double?> _widths = [
    null,
    AppDimensions.finDashLatestAmountWidth,
    AppDimensions.insTdbColEye,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = width < AppBreakpoints.detailCompactMax;
    final open = FinDashPillButton(
      label: l10n.finDashOpenJournal,
      icon: Icons.arrow_forward_rounded,
      iconTrailing: true,
      onPressed: onJournal,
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
          for (final line in lines) _row(context, line, narrow: narrow),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    FinJournalLine line, {
    required bool narrow,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final lit = flash?.colorFor(line);
    void open() => onLine(line);
    final cells = narrow
        ? [FinJournalCard(line: line, feeColors: feeColors, onOpen: open)]
        : [
            _Lead(line: line, feeColors: feeColors),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FinLineAmount(line: line),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: EteeloRowEyeButton(
                tooltip: l10n.finDashOpenReceipt(line.receiptNumber ?? ''),
                onPressed: open,
              ),
            ),
          ];
    return EteeloColumnTableRow(
      widths: narrow ? const [null] : _widths,
      onTap: open,
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      flash: lit,
      flashTrigger: lit == null ? null : flash,
      cells: cells,
    );
  }
}

/// L'élève (avatar, nom, reçu · instant · classe), puis ses étiquettes
/// poussées contre le montant.
class _Lead extends StatelessWidget {
  final FinJournalLine line;
  final Map<String, Color> feeColors;

  const _Lead({required this.line, required this.feeColors});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meta = [
      line.receiptNumber ?? l10n.finDashNoReceiptNumber,
      FinDashLabels.dayTime(line.paidAt, l10n, withAt: true),
      ?line.classroom,
    ].join(' · ');
    return Row(
      children: [
        FinLineAvatar(line: line),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinLineName(line: line),
              Text(
                meta,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FinFeePills(
            line: line,
            colors: feeColors,
            alignment: WrapAlignment.end,
          ),
        ),
      ],
    );
  }
}
