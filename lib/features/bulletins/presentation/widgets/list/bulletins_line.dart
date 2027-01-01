import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_columns.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_rank_badge.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_pill.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_row_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un bulletin de la liste, en ligne de tableau ou en carte. Toute la ligne
/// ouvre l'aperçu ; la case, elle, sélectionne.
class BulletinsLine extends StatefulWidget {
  final BulletinRow row;
  final int? seuil;
  final bool selected;

  /// En carte : au téléphone et sur une tablette en portrait.
  final bool card;

  /// La colonne du numéro, quand la place le permet.
  final bool number;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const BulletinsLine({
    super.key,
    required this.row,
    required this.seuil,
    required this.selected,
    required this.card,
    required this.number,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  State<BulletinsLine> createState() => _BulletinsLineState();
}

class _BulletinsLineState extends State<BulletinsLine> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = widget.card
        ? BorderRadius.circular(AppDimensions.rdFigureRadius)
        : BorderRadius.zero;
    final surface = Material(
      color: widget.selected || _hover
          ? AppColors.rdHeadOpen
          : AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: _focus
            ? const BorderSide(
                color: AppColors.orDoux,
                width: AppDimensions.motionFocusRing,
              )
            : widget.card
            ? const BorderSide(color: AppColors.border)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onOpen,
        onHover: (v) => setState(() => _hover = v),
        onFocusChange: (v) => setState(() => _focus = v),
        child: Stack(
          children: [
            if (_hover)
              const PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: AppDimensions.rdRowEdge,
                child: ColoredBox(color: AppColors.rdReady),
              ),
            widget.card ? _card(context, l10n) : _line(context, l10n),
          ],
        ),
      ),
    );
    return widget.card
        ? Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.rdTabGap),
            child: surface,
          )
        : surface;
  }

  Widget _check(AppLocalizations l10n) => BulletinCheck(
    value: widget.selected,
    label: l10n.bulletinsSelectStudent(widget.row.nom),
    onTap: widget.onToggle,
  );

  Text _name() => Text(
    widget.row.fullName,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.titleSmall.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.3,
    ),
  );

  Widget _line(BuildContext context, AppLocalizations l10n) {
    final row = widget.row;
    final columns = BulletinsColumns.of(context, number: widget.number);
    return Container(
      constraints: const BoxConstraints(minHeight: AppDimensions.buRow),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: columns.row(
        check: SizedBox(height: AppDimensions.buRow - 1, child: _check(l10n)),
        place: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ResultsRankBadge(place: row.place),
        ),
        student: Row(
          children: [
            BulletinAvatar(row: row),
            const SizedBox(width: AppDimensions.rdFriseGap),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _name(),
                  Text(
                    [
                      bulletinMention(l10n, row, widget.seuil),
                      if (row.exAequo) l10n.rclExAequo,
                    ].where((t) => t.isNotEmpty).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.rdMicro.copyWith(
                      color: AppColors.textMutedAa,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        percent: BulletinPercent(row: row, seuil: widget.seuil),
        number: BulletinNumber(row: row),
        state: Align(
          alignment: AlignmentDirectional.centerStart,
          child: BulletinsPill.of(l10n, row),
        ),
        detail: BulletinEye(hovered: _hover),
      ),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l10n) {
    final row = widget.row;
    final podium = (row.place ?? 9) <= 3;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        1,
        AppSpacing.md,
        AppSpacing.md,
        AppDimensions.rdFriseGap,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppDimensions.minTouchTarget - 2,
            height: AppDimensions.buCheckBox - AppSpacing.tight,
            child: OverflowBox(
              maxHeight: AppDimensions.minTouchTarget,
              child: _check(l10n),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      bulletinRank(l10n, row),
                      style: AppTypography.resultsBannerControl.copyWith(
                        fontWeight: FontWeight.w700,
                        color: podium
                            ? AppColors.terreCuite
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _name()),
                    const SizedBox(width: AppSpacing.sm),
                    BulletinPercent(row: row, seuil: widget.seuil),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.tight,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BulletinsPill.of(l10n, row),
                    BulletinNumber(row: row, muted: true),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.rdFriseGap),
          BulletinEye(hovered: _hover),
        ],
      ),
    );
  }
}
