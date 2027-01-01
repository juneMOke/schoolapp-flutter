import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/start/cashier_cycle_cards.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/start/cashier_level_chips.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B avant la liste (R1) : « Quel élève encaissez-vous ? » et les
/// cycles ; un cycle choisi, « Quelle classe en primaire ? » et ses classes,
/// avec « ← Cycles ».
class CashierStartPanel extends StatelessWidget {
  final List<CashierCycle> cycles;
  final CashierCycle? cycle;
  final ValueChanged<CashierCycle> onCycle;
  final ValueChanged<CashierLevel> onLevel;
  final VoidCallback onBackToCycles;

  const CashierStartPanel({
    super.key,
    required this.cycles,
    required this.cycle,
    required this.onCycle,
    required this.onLevel,
    required this.onBackToCycles,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cycle = this.cycle;
    return CashierPanel(
      child: Padding(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax
              ? AppSpacing.lg
              : AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloSectionHead(
              icon: Icons.groups_outlined,
              tone: AppColors.terreCuite,
              soft: AppColors.rowHoverWarm,
              serif: true,
              badgeSize: AppDimensions.finBillStartBadge,
              titleSize: AppDimensions.finBillStartTitle,
              subtitleSize: AppDimensions.finBillStartText,
              title: cycle == null
                  ? l10n.finBillStartTitle
                  : l10n.finBillLevelsTitle(cycle.name.toLowerCase()),
              subtitle: cycle == null
                  ? l10n.finBillStartHint
                  : l10n.finBillLevelsHint,
              trailing: cycle == null
                  ? null
                  : OutlinedButton.icon(
                      // Sans plancher, le thème l'étire sur toute la ligne.
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          0,
                          AppDimensions.minTouchTarget,
                        ),
                      ),
                      onPressed: onBackToCycles,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: Text(l10n.finBillBackToCycles),
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Cycles puis classes : chaque étape monte à sa place (M2).
            EtRiseIn(
              key: ValueKey(cycle?.id),
              offset: const Offset(0, AppDimensions.finBillRise),
              child: cycle == null
                  ? CashierCycleCards(cycles: cycles, onCycle: onCycle)
                  : CashierLevelChips(cycle: cycle, onLevel: onLevel),
            ),
          ],
        ),
      ),
    );
  }
}
