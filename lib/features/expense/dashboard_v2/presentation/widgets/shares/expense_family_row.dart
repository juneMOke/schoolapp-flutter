import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_family_look.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/shares/expense_family_type_line.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une famille : elle s'ouvre sur ses rubriques ; « Salaires » mène aux
/// Dépenses salariales.
class ExpenseFamilyRow extends StatefulWidget {
  final int index;
  final ExpenseOverviewFamily family;
  final String currency;

  /// Contre la plus grosse famille de la devise.
  final double fraction;

  /// La part de « Divers », quand elle dépasse le seuil.
  final int? miscPercent;
  final Map<String, ExpenseType> types;
  final VoidCallback? onSalaries;
  final void Function(ExpenseStatsTypeShare type, String label) onType;

  const ExpenseFamilyRow({
    super.key,
    required this.index,
    required this.family,
    required this.currency,
    required this.fraction,
    required this.miscPercent,
    required this.types,
    required this.onSalaries,
    required this.onType,
  });

  @override
  State<ExpenseFamilyRow> createState() => _ExpenseFamilyRowState();
}

class _ExpenseFamilyRowState extends State<ExpenseFamilyRow> {
  static const _miscCode = 'DIVERS';

  bool _open = false;

  ExpenseOverviewFamily get _family => widget.family;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final still = MediaQuery.disableAnimationsOf(context);
    final family = _family;
    final ink = ExpenseFamilyLook.ink(family.code);
    final folds = family.types.isNotEmpty;
    final onTap = folds
        ? () => setState(() => _open = !_open)
        : family.isSalaries
        ? widget.onSalaries
        : null;
    final misc =
        widget.miscPercent != null &&
        family.types.any((t) => t.code == _miscCode);
    return AnimatedContainer(
      duration: still ? Duration.zero : AppMotion.medium,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: _open ? AppColors.depDayOpen : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: onTap != null,
            expanded: folds ? _open : null,
            child: EtPressable(
              onTap: onTap,
              borderRadius: AppRadius.brMd,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm + 2),
                child: Row(
                  children: [
                    Container(
                      width: AppDimensions.depTdbFamilyIcon,
                      height: AppDimensions.depTdbFamilyIcon,
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: AppRadius.brSm,
                      ),
                      child: Icon(
                        ExpenseFamilyLook.icon(family.code),
                        size: AppDimensions.depRowActionIcon,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final name = _name(l10n, ink, misc);
                          return box.maxWidth < AppBreakpoints.reasonDonutRowMin
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    name,
                                    const SizedBox(height: AppSpacing.xs),
                                    _amount(l10n, inline: true),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(child: name),
                                    const SizedBox(width: AppSpacing.sm),
                                    _amount(l10n),
                                  ],
                                );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: still ? Duration.zero : AppMotion.medium,
                      child: Icon(
                        folds
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.arrow_forward_rounded,
                        size: AppDimensions.depRowActionIcon,
                        color: onTap == null
                            ? Colors.transparent
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (folds)
            EteeloDisclosure(
              open: _open,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppDimensions.depRowActionFace,
                  0,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final type in family.types)
                      ExpenseFamilyTypeLine(
                        type: type,
                        local: widget.types[type.typeId],
                        currency: widget.currency,
                        ink: ink,
                        onTap: (label) => widget.onType(type, label),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _name(AppLocalizations l10n, Color ink, bool misc) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            _family.label,
            style: AppTypography.depTdbTitle.copyWith(
              fontSize: 13.5,
              color: AppColors.financeInk,
            ),
          ),
          Text(
            [
              if (_family.accounts case final accounts?)
                l10n.depTdbAccounts(accounts),
              l10n.depTdbTileOutDetail(_family.tally.count),
            ].join(' · '),
            style: AppTypography.depMicro.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
          if (misc)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
              decoration: const BoxDecoration(
                color: AppColors.finDashPointOcreSoft,
                borderRadius: AppRadius.brPill,
              ),
              child: Text(
                l10n.depTdbMiscBadge(widget.miscPercent!),
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.feeStatusPartialInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      ChartEntrance(
        builder: (context, motion) => ClipRRect(
          borderRadius: AppRadius.brPill,
          child: LinearProgressIndicator(
            value: motion.lerpValue(widget.fraction.clamp(0, 1)),
            minHeight: AppDimensions.depTdbShareBar,
            color: ink,
            backgroundColor: AppColors.depDayTrack,
          ),
        ),
      ),
    ],
  );

  Widget _amount(AppLocalizations l10n, {bool inline = false}) => Flex(
    direction: inline ? Axis.horizontal : Axis.vertical,
    mainAxisSize: inline ? MainAxisSize.max : MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: inline
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.end,
    children: [
      Text(
        ExpenseRegisterLabels.amount(_family.tally.amount, widget.currency),
        style: AppTypography.depTdbTitle.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      Text(
        l10n.depTdbPercent(_family.sharePercent),
        style: AppTypography.depMicro.copyWith(
          height: 1.2,
          color: AppColors.textMutedAa,
        ),
      ),
    ],
  );
}
