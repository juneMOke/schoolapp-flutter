import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les onglets (I3) : une rangée qui passe à la ligne au téléphone plutôt
/// que de rogner. « Meilleurs élèves » n'existe que pour qui a
/// `academics.stats.read` (PD3).
class PalmaresTabs extends StatelessWidget {
  final PalmaresTab value;
  final bool showLeaders;
  final ValueChanged<PalmaresTab> onChanged;

  const PalmaresTabs({
    super.key,
    required this.value,
    required this.showLeaders,
    required this.onChanged,
  });

  static String label(AppLocalizations l10n, PalmaresTab tab) => switch (tab) {
    PalmaresTab.byClass => l10n.rplTabByClass,
    PalmaresTab.grid => l10n.rplTabGrid,
    PalmaresTab.leaders => l10n.rplTabLeaders,
    PalmaresTab.branches => l10n.rplTabBranches,
  };

  static IconData _icon(PalmaresTab tab) => switch (tab) {
    PalmaresTab.byClass => Icons.format_list_numbered,
    PalmaresTab.grid => Icons.grid_on_outlined,
    PalmaresTab.leaders => Icons.emoji_events_outlined,
    PalmaresTab.branches => Icons.bar_chart_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppDimensions.spacingS,
      runSpacing: AppDimensions.spacingS,
      children: [
        for (final tab in PalmaresTab.values)
          if (tab != PalmaresTab.leaders || showLeaders)
            ChoiceChip(
              selected: tab == value,
              onSelected: (_) => onChanged(tab),
              avatar: Icon(
                _icon(tab),
                size: AppDimensions.detailMiniIconSize,
                color: tab == value
                    ? AppColors.textOnDark
                    : AppColors.bleuProfond,
              ),
              showCheckmark: false,
              label: Text(label(l10n, tab)),
              labelStyle: AppTextStyles.action.copyWith(
                color: tab == value
                    ? AppColors.textOnDark
                    : AppColors.bleuProfond,
              ),
              selectedColor: AppColors.bleuProfond,
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.rtbOutlineButton),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
      ],
    );
  }
}
