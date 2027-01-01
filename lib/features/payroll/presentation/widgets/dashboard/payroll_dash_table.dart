import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Les trois tableaux du tableau de bord partagent leur habillage : en-tête
/// terre cuite, liseré de ligne, œil, ligne Total.
class PayrollDashTable extends StatelessWidget {
  final double minWidth;
  final List<double?> widths;
  final List<String> headers;
  final Set<int> endAligned;
  final int rowCount;
  final Widget Function(BuildContext context, int index) row;
  final List<Widget>? total;

  const PayrollDashTable({
    super.key,
    required this.minWidth,
    required this.widths,
    required this.headers,
    required this.endAligned,
    required this.rowCount,
    required this.row,
    this.total,
  });

  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.sm,
  );

  /// Une ligne en cascade, qui s'ouvre au toucher.
  static Widget rowOf({
    required Object id,
    required int index,
    required List<double?> widths,
    required List<Widget> cells,
    required VoidCallback onTap,
    Color? accent,
  }) => ResultsCascade(
    key: ValueKey(id),
    index: index,
    stagger: AppMotion.rowStagger,
    child: EteeloColumnTableRow(
      widths: widths,
      padding: _padding,
      onTap: onTap,
      accent: accent,
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      cells: cells,
    ),
  );

  static Widget eye(String tooltip, VoidCallback onPressed) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(tooltip: tooltip, onPressed: onPressed),
  );

  static Widget figure(
    String text, {
    Color color = AppColors.financeInk,
    bool strong = false,
  }) => Text(
    text,
    textAlign: TextAlign.end,
    style: AppTypography.finance.copyWith(
      color: color,
      fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  @override
  Widget build(BuildContext context) => EteeloColumnTable(
    raised: true,
    frozenFirstColumn: true,
    tone: ListingTones.financeTable,
    minWidth: minWidth,
    widths: widths,
    headers: headers,
    headerPadding: const EdgeInsets.all(AppSpacing.md),
    endAligned: endAligned,
    rowCount: rowCount,
    row: row,
    footer: total == null
        ? null
        : EteeloColumnTableRow(
            widths: widths,
            padding: const EdgeInsets.all(AppSpacing.md),
            background: AppColors.finFeesDateSoft,
            cells: total!,
          ),
  );
}

/// Au téléphone : une carte par ligne, dans un cadre commun, et le total.
class PayrollDashCards extends StatelessWidget {
  final int rowCount;
  final Widget Function(BuildContext context, int index) card;
  final Widget? total;

  const PayrollDashCards({
    super.key,
    required this.rowCount,
    required this.card,
    this.total,
  });

  /// Une carte : elle s'ouvre au toucher, liseré à gauche.
  static Widget cardOf({
    required Object id,
    required int index,
    required Widget child,
    required VoidCallback onTap,
    required String semanticsHint,
    Color? accent,
  }) => ResultsCascade(
    key: ValueKey(id),
    index: index,
    stagger: AppMotion.rowStagger,
    child: Semantics(
      button: true,
      hint: semanticsHint,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            border: Border(
              bottom: const BorderSide(color: AppColors.border),
              left: accent == null
                  ? BorderSide.none
                  : BorderSide(color: accent, width: 3),
            ),
          ),
          child: child,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceRaised,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: AppRadius.brLg,
      side: BorderSide(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < rowCount; index++) card(context, index),
        if (total case final total?)
          ColoredBox(
            color: AppColors.finFeesDateSoft,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: total,
            ),
          ),
      ],
    ),
  );
}
