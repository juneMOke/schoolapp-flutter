import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_text_link.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_chips.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les filtres posés, chacun effaçable, puis « Tout effacer ».
class InsTdbStudentsChipsBar extends StatelessWidget {
  final List<InsTdbChip> chips;
  final ValueChanged<InsTdbStudentFilter> onChanged;

  const InsTdbStudentsChipsBar({
    super.key,
    required this.chips,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final chip in chips)
          ResultsFilterChip(
            label: chip.label,
            clearLabel: l10n.insTdbRemoveFilter,
            onClear: () => onChanged(chip.without),
          ),
        EteeloTextLink(
          label: l10n.insTdbClearAll,
          underline: true,
          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
          onPressed: () => onChanged(InsTdbStudentFilter.none),
        ),
      ],
    );
  }
}
