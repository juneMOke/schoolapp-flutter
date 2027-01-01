import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_card_edge.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/recurrence/expense_recurrence_reminder_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les échéances à préparer, en tête du Registre : la plus ancienne d'abord,
/// trois au plus avant « Voir les autres ».
class ExpenseRecurrenceReminders extends StatefulWidget {
  final List<ExpenseRecurrenceSeries> series;
  final Map<String, ExpenseType> types;
  final DateTime today;
  final void Function(ExpenseRecurrenceSeries series) onPrepare;
  final void Function(ExpenseRecurrenceSeries series) onSkip;

  /// `null` pour une série que ce compte ne peut pas arrêter.
  final VoidCallback? Function(ExpenseRecurrenceSeries series) stopOf;

  const ExpenseRecurrenceReminders({
    super.key,
    required this.series,
    required this.today,
    required this.onPrepare,
    required this.onSkip,
    required this.stopOf,
    this.types = const {},
  });

  static const int _shown = 3;

  @override
  State<ExpenseRecurrenceReminders> createState() =>
      _ExpenseRecurrenceRemindersState();
}

class _ExpenseRecurrenceRemindersState
    extends State<ExpenseRecurrenceReminders> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final series = widget.series;
    final hidden = series.length - ExpenseRecurrenceReminders._shown;
    final shown = _all
        ? series
        : series.take(ExpenseRecurrenceReminders._shown).toList();
    return CustomPaint(
      foregroundPainter: const ExpenseCardEdge(
        color: AppColors.bleuArdoise,
        radius: AppRadius.brCard,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ExpenseLayout.isNarrow(context)
              ? AppSpacing.gridGap
              : AppDimensions.depTilePadH,
          vertical: AppSpacing.gridGap,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.depReminderWash, AppColors.surfaceRaised],
            stops: [0, 0.6],
          ),
          borderRadius: AppRadius.brCard,
          border: Border.all(color: AppColors.depReminderBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(l10n, series.length),
            for (final item in shown) ...[
              const SizedBox(height: AppSpacing.sm + 2),
              ExpenseRecurrenceReminderRow(
                series: item,
                type: widget.types[item.model.typeId],
                today: widget.today,
                onPrepare: () => widget.onPrepare(item),
                onSkip: () => widget.onSkip(item),
                onStop: widget.stopOf(item),
              ),
            ],
            if (hidden > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _all = !_all),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    foregroundColor: AppColors.bleuArdoise,
                  ),
                  child: Text(_all ? l10n.depRecLess : l10n.depRecMore(hidden)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, int count) => Row(
    children: [
      Container(
        width: AppDimensions.depReminderTile,
        height: AppDimensions.depReminderTile,
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brSm,
          border: Border.all(color: AppColors.depReminderBorder),
        ),
        child: const Icon(
          Icons.repeat_rounded,
          size: AppDimensions.detailMiniIconSize,
          color: AppColors.bleuArdoise,
        ),
      ),
      const SizedBox(width: AppSpacing.sm + 2),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs / 2,
          children: [
            Text(
              l10n.depRecDueTitle(count),
              style: AppTypography.depAction.copyWith(
                color: AppColors.bleuProfond,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.depRecDueHint,
              style: AppTypography.depControl.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
