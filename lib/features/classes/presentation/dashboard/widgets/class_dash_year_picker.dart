import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_years.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Année [2026-2027 (en cours)] », dans sa capsule du bandeau.
class ClassDashYearPicker extends StatelessWidget {
  final String currentName;
  final List<ClassDashYear> pastYears;

  /// `null` : l'année en cours.
  final String? selected;
  final ValueChanged<String?> onSelected;

  const ClassDashYearPicker({
    super.key,
    required this.currentName,
    required this.pastYears,
    required this.selected,
    required this.onSelected,
  });

  static const _current = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: AppDimensions.clsDashIcon,
              color: AppColors.kubaBannerOn,
            ),
            ExcludeSemantics(
              child: Text(
                l10n.clsDashYear,
                style: AppTypography.finance.copyWith(
                  color: AppColors.kubaBannerOn,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Flexible(
              child: SizedBox(
                width: MediaQuery.textScalerOf(
                  context,
                ).scale(AppDimensions.clsDashYearMin),
                child: EteeloSelectInput<String>(
                  label: l10n.clsDashYear,
                  hideLabel: true,
                  density: EteeloSelectDensity.compact,
                  searchable: false,
                  minWidth: 0,
                  value: selected ?? _current,
                  items: [
                    EteeloSelectItem(
                      value: _current,
                      label: l10n.clsDashYearCurrent(currentName),
                    ),
                    for (final year in pastYears)
                      EteeloSelectItem(value: year.id, label: year.name),
                  ],
                  onChanged: (id) {
                    if (id != null) onSelected(id == _current ? null : id);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
