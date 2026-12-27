import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_page_size_picker.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_columns.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_row.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_total.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_footer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une page d'agents, le total du mois, la pagination et la règle.
class RecapTable extends StatefulWidget {
  final HrPresenceRecapState state;
  final HrAttendanceRecap recap;
  final double width;
  final ValueChanged<String> onOpen;

  const RecapTable({
    super.key,
    required this.state,
    required this.recap,
    required this.width,
    required this.onOpen,
  });

  @override
  State<RecapTable> createState() => _RecapTableState();
}

class _RecapTableState extends State<RecapTable> {
  int _page = 1;
  int _size = HrPageSizePicker.sizes.first;

  @override
  void didUpdateWidget(RecapTable old) {
    super.didUpdateWidget(old);
    final before = old.state;
    final now = widget.state;
    if (before.month != now.month ||
        before.contract != now.contract ||
        before.text != now.text ||
        before.deductedFilter != now.deductedFilter) {
      _page = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recap = widget.recap;
    final rows = widget.state.visibleRows;
    final pages = (rows.length / _size).ceil().clamp(1, rows.length + 1);
    final page = _page.clamp(1, pages);
    final first = (page - 1) * _size;
    final shown = rows.skip(first).take(_size).toList();
    final stacked = widget.width < AppBreakpoints.hrRecapStackedMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
            boxShadow: AppElevation.shadowCard,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: AppRadius.brCard,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!stacked) RecapTableHeader(money: recap.hasPay),
                for (final (index, row) in shown.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.border),
                  DashboardArrival(
                    key: ValueKey(row.agent.staffMemberId),
                    index: index,
                    child: RecapRow(
                      row: row,
                      recap: recap,
                      unsynced:
                          widget.state.unsyncedOf(row.agent.staffMemberId) > 0,
                      stacked: stacked,
                      onOpen: () => widget.onOpen(row.agent.staffMemberId),
                    ),
                  ),
                ],
                // Filtré, le tableau n'est plus le mois entier : pas de total,
                // plutôt qu'un total qui ne s'additionne pas.
                if (!widget.state.hasFilters) ...[
                  const Divider(height: 1, color: AppColors.border),
                  RecapTotal(recap: recap, stacked: stacked),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegisterListFooter(
          range: l10n.hrDashRange(first + 1, first + shown.length, rows.length),
          size: _size,
          page: page,
          pages: pages,
          onSize: (size) => setState(() {
            _size = size;
            _page = 1;
          }),
          onPage: (value) => setState(() => _page = value),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          [
            // J est la règle de la Paie, pas le nombre de jours de classe.
            if (recap.showsDeduction && recap.workingDays > 0)
              l10n.hrPresRecapRule(recap.workingDays),
            l10n.hrPresRecapLegend,
          ].join(' · '),
          textAlign: TextAlign.end,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
      ],
    );
  }
}
