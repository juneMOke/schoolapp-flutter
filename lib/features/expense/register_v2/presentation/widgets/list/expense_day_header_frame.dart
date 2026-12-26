import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_split_wrap.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'un jour, commun au Registre et à Validations : flèche, date,
/// nombre, rubriques (5 au plus, replié), puis ce que l'écran en dit.
class ExpenseDayHeaderFrame extends StatelessWidget {
  static const int maxTypes = 5;

  final DateTime day;
  final int count;
  final List<String> typeIds;
  final Map<String, ExpenseType> types;
  final bool open;
  final VoidCallback onToggle;
  final Widget middle;
  final Widget amounts;

  /// [middle] se touche : il garde 48 sans grandir la ligne.
  final bool tappable;

  const ExpenseDayHeaderFrame({
    super.key,
    required this.day,
    required this.count,
    required this.typeIds,
    required this.types,
    required this.open,
    required this.onToggle,
    required this.middle,
    required this.amounts,
    this.tappable = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final full = dates.formatFullDate(day);
    final date = full.isEmpty
        ? full
        : '${full[0].toUpperCase()}${full.substring(1)}';
    Widget title({bool shrink = false}) => Row(
      mainAxisSize: shrink ? MainAxisSize.min : MainAxisSize.max,
      children: [
        _Chevron(open: open),
        const SizedBox(width: AppSpacing.sm + 2),
        ExpenseDateTile(day: day),
        const SizedBox(width: AppSpacing.sm + 2),
        Flexible(
          fit: shrink ? FlexFit.loose : FlexFit.tight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: AppTypography.depAction.copyWith(
                  fontSize: 13.5,
                  color: AppColors.financeInk,
                ),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.expenseDayCount(count),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                  if (!open)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final id in typeIds.take(maxTypes))
                          ExpenseTypeMedallion(
                            type: types[id],
                            size: AppDimensions.depDayTypeIcon,
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      expanded: open,
      label: l10n.depRegDayA11y(date, count),
      child: Material(
        color: open ? AppColors.depDayOpen : AppColors.surfaceRaised,
        child: InkWell(
          onTap: onToggle,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            constraints: const BoxConstraints(
              minHeight: AppDimensions.depDayRow,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth < AppDimensions.depHeroBeside) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.tight),
                      title(),
                      if (!tappable) const SizedBox(height: AppSpacing.sm),
                      ExpenseSplitWrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.tight,
                        start: middle,
                        end: amounts,
                      ),
                      if (!tappable) const SizedBox(height: AppSpacing.tight),
                    ],
                  );
                }
                return ExpenseSplitWrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.tight,
                  start: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: title(shrink: true)),
                      const SizedBox(width: AppSpacing.sm + 2),
                      middle,
                    ],
                  ),
                  end: amounts,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  final bool open;

  const _Chevron({required this.open});

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.chevronTurn;
    return AnimatedContainer(
      duration: duration,
      width: AppDimensions.depDayChevron,
      height: AppDimensions.depDayChevron,
      decoration: BoxDecoration(
        color: open ? AppColors.bleuArdoise : AppColors.depDayTrack,
        borderRadius: AppRadius.brSm,
      ),
      child: AnimatedRotation(
        turns: open ? 0.25 : 0,
        duration: duration,
        child: Icon(
          Icons.chevron_right_rounded,
          size: AppDimensions.kubaBannerActionIcon,
          color: open ? AppColors.kubaBannerOn : AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// La pastille d'un jour : son chiffre, son mois court.
class ExpenseDateTile extends StatelessWidget {
  final DateTime day;

  const ExpenseDateTile({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    // « 5 sept. » : le mois court de la langue, sans le jour.
    final month = MaterialLocalizations.of(context)
        .formatShortMonthDay(day)
        .replaceAll(RegExp(r'\d+'), '')
        .replaceAll(',', '')
        .trim();
    return ExcludeSemantics(
      child: Container(
        width: AppDimensions.depDayTile,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs - 1),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brSm,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${day.day}',
              style: AppTypography.depAction.copyWith(
                height: 1.2,
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                month.toUpperCase(),
                style: AppTypography.depMonth.copyWith(
                  color: AppColors.terreCuiteDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
