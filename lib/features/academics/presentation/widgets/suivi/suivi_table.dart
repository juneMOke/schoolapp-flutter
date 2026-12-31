import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// L'en-tête terre cuite clair des tableaux du module Cours.
const kCoursTableTone = DataTableTone(
  header: AppColors.financeTableHeader,
  headerInk: AppColors.financeTableHeaderInk,
  headerInkSorted: AppColors.financeTableHeaderInk,
  zebra: Colors.transparent,
  border: AppColors.border,
);

/// Une liste du module : un tableau, ou des cartes faute de place. Les
/// lignes entrent en cascade.
class SuiviTable extends StatelessWidget {
  /// En dessous, des cartes : le geste d'une ligne reste à l'écran.
  final double minWidth;
  final List<double?> widths;
  final List<String> headers;
  final int count;
  final List<Widget> Function(BuildContext context, int index) cells;

  /// La même ligne en carte, au téléphone.
  final Widget Function(BuildContext context, int index) card;
  final void Function(int index) onOpen;

  const SuiviTable({
    super.key,
    this.minWidth = AppDimensions.crsTableMin,
    required this.widths,
    required this.headers,
    required this.count,
    required this.cells,
    required this.card,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < minWidth
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              for (var i = 0; i < count; i++) _rise(i, _card(context, i)),
            ],
          )
        : EteeloColumnTable(
            minWidth: minWidth,
            tone: kCoursTableTone,
            headerPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            widths: widths,
            headers: headers,
            endAligned: {headers.length - 1},
            rowCount: count,
            row: (context, i) => EteeloColumnTableRow(
              widths: widths,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              hoverBackground: AppColors.crsStat,
              focusOutline: AppColors.orDoux,
              onTap: () => onOpen(i),
              cells: cells(context, i),
            ),
          ),
  );

  static Widget _rise(int i, Widget child) => EtRiseIn(
    delay: AppMotion.stagger * i.clamp(0, 8),
    offset: const Offset(0, AppSpacing.md),
    child: child,
  );

  Widget _card(BuildContext context, int i) => Material(
    color: AppColors.surfaceRaised,
    shape: const RoundedRectangleBorder(
      borderRadius: AppRadius.brLg,
      side: BorderSide(color: AppColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => onOpen(i),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: card(context, i),
      ),
    ),
  );
}

/// La première cellule d'une ligne : tuile, titre, précision, pastilles.
class SuiviLead extends StatelessWidget {
  final Widget tile;
  final String title;
  final String subtitle;
  final Widget? pills;

  const SuiviLead({
    super.key,
    required this.tile,
    required this.title,
    required this.subtitle,
    this.pills,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      tile,
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs / 2,
          children: [
            Text(title, style: AppTypography.titleSmall),
            Text(
              subtitle,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
            if (pills case final pills?)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs / 2),
                child: pills,
              ),
          ],
        ),
      ),
    ],
  );
}
