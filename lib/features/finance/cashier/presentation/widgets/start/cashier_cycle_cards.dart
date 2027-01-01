import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/helpers/cashier_cycle_tone.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cycles en cartes : liseré et teinte du cycle, « 3 classes · 86
/// élèves », flèche. Trois par ligne dès 760, une par ligne au-dessous.
class CashierCycleCards extends StatelessWidget {
  final List<CashierCycle> cycles;
  final ValueChanged<CashierCycle> onCycle;

  const CashierCycleCards({
    super.key,
    required this.cycles,
    required this.onCycle,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth >= AppBreakpoints.detailCompactMax ? 3 : 1;
      final width = (box.maxWidth - AppSpacing.md * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (final cycle in cycles)
            SizedBox(
              width: width,
              child: _CycleCard(cycle: cycle, onTap: () => onCycle(cycle)),
            ),
        ],
      );
    },
  );
}

class _CycleCard extends StatelessWidget {
  final CashierCycle cycle;
  final VoidCallback onTap;

  const _CycleCard({required this.cycle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = financeCycleTone(name: cycle.name, code: cycle.code);
    final meta =
        '${l10n.finBillClasses(cycle.levels.length)} · '
        '${l10n.finBillStudents(cycle.studentCount)}';
    return Semantics(
      button: true,
      label: '${cycle.name}, $meta',
      excludeSemantics: true,
      child: EtHoverLift(
        borderRadius: AppRadius.brMd,
        builder: (context, hovered) => Material(
          color: AppColors.surfaceRaised,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.brMd,
            side: BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    DashboardTones.teinte(tone, 8),
                    AppColors.surfaceRaised,
                  ],
                ),
                border: BorderDirectional(
                  start: BorderSide(
                    color: tone,
                    width: AppDimensions.finBillCycleEdge,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg + AppSpacing.xs / 2,
                  vertical: AppSpacing.gridGap,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cycle.name,
                            style: AppTypography.titleMedium.copyWith(
                              fontFamily:
                                  AppTypography.displayMedium.fontFamily,
                              fontSize: AppDimensions.finBillStartTitle,
                              color: AppColors.bleuProfond,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            meta,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: AppDimensions.finBillStartText,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Survolée, la carte avance sa flèche.
                    AnimatedSlide(
                      duration: etDuration(context, AppMotion.medium),
                      curve: AppMotion.outCurve,
                      offset: Offset(
                        hovered ? AppDimensions.finBillArrowNudge : 0,
                        0,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: AppDimensions.finBillCycleArrow,
                        color: tone,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
