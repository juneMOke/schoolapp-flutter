import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_address.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux onglets du bandeau ; un trait d'or glisse sous le choisi (M2).
class SchoolsTabs extends StatelessWidget {
  final SchoolsTab selected;
  final int count;

  /// « Écoles clientes » au lieu de « Mes écoles ».
  final bool isTeam;

  /// « Écoles » tout court, au téléphone.
  final bool shortLabel;
  final ValueChanged<SchoolsTab> onSelected;

  const SchoolsTabs({
    super.key,
    required this.selected,
    required this.count,
    required this.isTeam,
    required this.shortLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Les deux onglets ont la même largeur : le trait n'a qu'à glisser.
    return Align(
      alignment: Alignment.centerLeft,
      child: IntrinsicWidth(
        child: Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: _tab(
                    SchoolsTab.schools,
                    Icons.domain_rounded,
                    shortLabel
                        ? l10n.msSchoolsShort
                        : isTeam
                        ? l10n.msClientSchools
                        : l10n.msTitle,
                    count,
                  ),
                ),
                Expanded(
                  child: _tab(
                    SchoolsTab.dashboard,
                    Icons.grid_view_outlined,
                    l10n.msDashboard,
                    null,
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedAlign(
                duration: etDuration(context, AppMotion.modeSwitch),
                curve: AppMotion.glide,
                alignment: selected == SchoolsTab.schools
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  child: Container(
                    height: MySchoolsDimensions.tabUnderline,
                    decoration: const BoxDecoration(
                      color: AppColors.orDoux,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(SchoolsTab tab, IconData icon, String label, int? count) {
    final isOn = tab == selected;
    final color = AppColors.textOnDark.withValues(alpha: isOn ? 1 : 0.72);
    return Semantics(
      button: true,
      selected: isOn,
      inMutuallyExclusiveGroup: true,
      label: count == null ? label : '$label, $count',
      excludeSemantics: true,
      onTap: () => onSelected(tab),
      child: InkWell(
        onTap: () => onSelected(tab),
        focusColor: AppColors.stateFocusOnDark,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: shortLabel ? AppSpacing.sm : AppSpacing.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: isOn ? AppColors.orDoux : color),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.action.copyWith(
                      fontSize: shortLabel ? 13.5 : 14.5,
                      letterSpacing: 0,
                      fontWeight: isOn ? FontWeight.w600 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: isOn
                          ? AppColors.orDoux.withValues(alpha: 0.24)
                          : AppColors.textOnDark.withValues(alpha: 0.14),
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: Text(
                        '$count',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isOn ? AppColors.orDoux : color,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
