import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_range_fields.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/layout/tap_target_height.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_rhythm_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cinq périodes du rythme (R7, I5) : un segmenté clair dès 760, un
/// menu en dessous ; « Période précise » ouvre ses deux champs Du / Au
/// ([InsTdbPeriodRange]).
class InsTdbPeriodPicker extends StatelessWidget {
  final RhythmPeriod period;
  final bool menu;

  /// Les bornes proposées en passant à « Période précise » : celles qui
  /// sont affichées.
  final ({String from, String to})? shown;
  final ValueChanged<RhythmPeriod> onChanged;

  const InsTdbPeriodPicker({
    super.key,
    required this.period,
    required this.menu,
    required this.onChanged,
    this.shown,
  });

  static const double _itemPaddingH = AppSpacing.md;

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  void _pick(RhythmPeriodKind kind) {
    if (kind == period.kind) return;
    if (kind != RhythmPeriodKind.custom) {
      onChanged(RhythmPeriod(kind));
      return;
    }
    final today = SchoolTime.today(DateTime.now());
    final s = shown;
    onChanged(
      RhythmPeriod.custom(
        from: s?.from ?? _iso(DateTime(today.year, today.month, today.day - 6)),
        to: s?.to ?? _iso(today),
      ),
    );
  }

  /// La largeur du segmenté sur une ligne, texte agrandi compris : la
  /// mesure qui décide s'il tient à côté du titre.
  static double segmentedWidth(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scaler = MediaQuery.textScalerOf(context);
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600));
    var width = AppSpacing.tight;
    for (final k in RhythmPeriodKind.values) {
      final painter = TextPainter(
        text: TextSpan(text: InsTdbRhythmLabels.period(k, l10n), style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      width += painter.width.ceilToDouble() + _itemPaddingH * 2;
    }
    return width;
  }

  /// Le style du segmenté de la maquette : plateau gris, curseur blanc.
  static SegmentedTabFilterStyle _style(BuildContext context) =>
      SegmentedTabFilterStyle(
        selectedBackgroundColor: AppColors.surfaceRaised,
        selectedForegroundColor: AppColors.textPrimary,
        containerHeight: null,
        itemPadding: const EdgeInsets.symmetric(
          horizontal: _itemPaddingH,
          vertical: AppSpacing.xs,
        ),
        minimumTapTarget: TapTargetHeight.of(context),
        selectedShadow: const [
          BoxShadow(
            color: AppColors.rtbPanelShadow,
            blurRadius: AppDimensions.insTdbSegmentShadowBlur,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final picker = menu
        ? EteeloSelectInput<RhythmPeriodKind>(
            label: l10n.insTdbPeriodLabel,
            value: period.kind,
            searchable: false,
            items: [
              for (final k in RhythmPeriodKind.values)
                EteeloSelectItem(
                  value: k,
                  label: InsTdbRhythmLabels.period(k, l10n),
                ),
            ],
            onChanged: (k) {
              if (k != null) _pick(k);
            },
          )
        : SegmentedTabFilter<RhythmPeriodKind>(
            semanticsLabel: l10n.insTdbPeriodLabel,
            style: _style(context),
            wrap: true,
            selected: period.kind,
            onSelected: _pick,
            options: [
              for (final k in RhythmPeriodKind.values)
                SegmentedTabOption(
                  label: InsTdbRhythmLabels.period(k, l10n),
                  value: k,
                ),
            ],
          );
    return picker;
  }
}

/// Les champs Du / Au de « Période précise », sous l'en-tête : rien pour
/// une autre période.
class InsTdbPeriodRange extends StatelessWidget {
  final RhythmPeriod period;
  final DateTime? yearStart;
  final ValueChanged<RhythmPeriod> onChanged;

  const InsTdbPeriodRange({
    super.key,
    required this.period,
    required this.onChanged,
    this.yearStart,
  });

  @override
  Widget build(BuildContext context) {
    final from = DateTime.tryParse(period.from ?? '');
    final to = DateTime.tryParse(period.to ?? '');
    if (period.kind != RhythmPeriodKind.custom || from == null || to == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: DashboardRangeFields(
        window: DashboardWindow(from: from, to: to),
        yearStart: yearStart,
        onChanged: (w) => onChanged(
          RhythmPeriod.custom(
            from: InsTdbPeriodPicker._iso(w.from),
            to: InsTdbPeriodPicker._iso(w.to),
          ),
        ),
      ),
    );
  }
}
