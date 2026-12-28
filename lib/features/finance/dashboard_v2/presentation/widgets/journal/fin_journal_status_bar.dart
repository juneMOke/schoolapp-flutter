import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/components/controls/status_chips.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les statuts du journal avec leurs compteurs (R9) ; « Sans motif » n'existe
/// que s'il en compte (ou s'il est choisi).
class FinJournalStatusBar extends StatelessWidget {
  final FinJournalStatus selected;
  final Map<FinJournalStatus, int> counts;
  final ValueChanged<FinJournalStatus> onSelected;

  const FinJournalStatusBar({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final noReason = counts[FinJournalStatus.noReason] ?? 0;
    return StatusChips<FinJournalStatus>(
      semanticsLabel: l10n.finDashStatusA11y,
      selected: selected,
      counts: counts,
      onSelected: onSelected,
      fills: const {
        FinJournalStatus.cancelled: AppColors.finDashCancel,
        FinJournalStatus.noReason: AppColors.finDashCancel,
      },
      options: [
        (
          value: FinJournalStatus.all,
          label: l10n.finDashStatusAll,
          icon: null,
          alarm: false,
        ),
        (
          value: FinJournalStatus.valid,
          label: l10n.finDashStatusValid,
          icon: null,
          alarm: false,
        ),
        (
          value: FinJournalStatus.cancelled,
          label: l10n.finDashStatusCancelled,
          icon: Icons.cancel_outlined,
          alarm: true,
        ),
        if (noReason > 0 || selected == FinJournalStatus.noReason)
          (
            value: FinJournalStatus.noReason,
            label: l10n.finDashStatusNoReason,
            icon: Icons.warning_amber_rounded,
            alarm: true,
          ),
      ],
    );
  }
}
