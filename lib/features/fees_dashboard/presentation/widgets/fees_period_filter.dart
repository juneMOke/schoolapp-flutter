import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_pickers.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_period.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Aujourd'hui · Cette semaine · Ce mois · Année · Période, puis la légende :
/// la fenêtre comptée et, quand le serveur en rend une, contre quoi la
/// tendance compare (« comparé à samedi 29 août 2026 »).
class FeesPeriodFilter extends StatelessWidget {
  final TillWindow window;

  /// Les bornes comptées par le serveur, `null` tant qu'elles ne sont pas là.
  final String? countedLabel;

  final String? comparedLabel;
  final ValueChanged<TillWindow> onChanged;

  const FeesPeriodFilter({
    super.key,
    required this.window,
    required this.onChanged,
    this.countedLabel,
    this.comparedLabel,
  });

  static const List<TillPeriod> _offered = [
    TillPeriod.day,
    TillPeriod.week,
    TillPeriod.month,
    TillPeriod.year,
    TillPeriod.custom,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = [?countedLabel, ?comparedLabel].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedTabFilter<TillPeriod>(
          wrap: true,
          semanticsLabel: l10n.feesPeriodA11y,
          options: [
            for (final period in _offered)
              SegmentedTabOption(label: _labelOf(period, l10n), value: period),
          ],
          selected: window.period,
          onSelected: (period) => onChanged(switch (period) {
            TillPeriod.day => const TillWindow.day(),
            TillPeriod.week => const TillWindow.week(),
            TillPeriod.month => const TillWindow.month(),
            TillPeriod.year => const TillWindow.year(),
            TillPeriod.custom => TillWindow.defaultCustom(DateTime.now()),
          }),
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spacingS),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: AppDimensions.feesCaptionIcon,
                color: AppColors.textMutedAa,
              ),
              const SizedBox(width: AppDimensions.spacingXS),
              Flexible(
                child: Text(
                  caption,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (window.isCustom) ...[
          const SizedBox(height: AppDimensions.spacingM),
          Wrap(
            spacing: AppDimensions.spacingM,
            runSpacing: AppDimensions.spacingS,
            children: [
              _DateButton(
                label: l10n.feesPeriodFrom,
                value: window.from!,
                onPicked: (d) => _range(d, window.to!),
              ),
              _DateButton(
                label: l10n.feesPeriodTo,
                value: window.to!,
                onPicked: (d) => _range(window.from!, d),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Des bornes inversées sont remises dans l'ordre plutôt que refusées ; une
  /// plage plus longue que ce que le serveur accepte est raccourcie par le
  /// début, au lieu de partir en 400 sans issue.
  void _range(DateTime a, DateTime b) {
    var (from, to) = a.isAfter(b) ? (b, a) : (a, b);
    final earliest = DashboardWindow.earliestFrom(to);
    if (from.isBefore(earliest)) from = earliest;
    onChanged(TillWindow.custom(from: from, to: to));
  }

  static String _labelOf(TillPeriod period, AppLocalizations l10n) =>
      switch (period) {
        TillPeriod.day => l10n.feesPeriodDay,
        TillPeriod.week => l10n.feesPeriodWeek,
        TillPeriod.month => l10n.feesPeriodMonth,
        TillPeriod.year => l10n.feesPeriodYear,
        TillPeriod.custom => l10n.feesPeriodCustom,
      };
}

class _DateButton extends StatelessWidget {
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onPicked;

  const _DateButton({
    required this.label,
    required this.value,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    final shown = MaterialLocalizations.of(context).formatCompactDate(value);
    return OutlinedButton.icon(
      onPressed: () async {
        final now = DateTime.now();
        final first = DateTime(now.year - 5);
        // Une adresse peut porter une date hors des bornes du calendrier :
        // elle est ramenée dedans plutôt que de faire échouer le sélecteur.
        final initial = value.isBefore(first)
            ? first
            : value.isAfter(now)
            ? now
            : value;
        final picked = await showEteeloDatePicker(
          context: context,
          initialDate: initial,
          firstDate: first,
          lastDate: now,
        );
        if (picked != null) onPicked(picked);
      },
      icon: const Icon(Icons.event_outlined),
      label: Text('$label · $shown'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        textStyle: AppTextStyles.caption,
      ),
    );
  }
}
