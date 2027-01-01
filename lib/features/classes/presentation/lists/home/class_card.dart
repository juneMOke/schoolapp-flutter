import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_split_bar.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/quick_file_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe : sa lettre, son titulaire, son effectif, filles et garçons,
/// et ses deux fichiers.
class ClassCard extends StatelessWidget {
  final BoardLevel level;
  final BoardClass classroom;
  final CycleFamily family;
  final VoidCallback onOpen;
  final Future<void> Function(ClassListFormat format, VoidCallback retry)
  onDownload;

  const ClassCard({
    super.key,
    required this.level,
    required this.classroom,
    required this.family,
    required this.onOpen,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = CycleLook.of(family);
    return EtHoverLift(
      borderRadius: AppRadius.brLg,
      builder: (context, hovered) => EtPressable(
        onTap: onOpen,
        borderRadius: AppRadius.brLg,
        semanticLabel: l10n.clsListOpenClass(
          classroom.name,
          classroom.load.total,
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.border),
            boxShadow: hovered ? AppElevation.shadowRaised : null,
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: AppDimensions.clsListCardEdge,
                child: ColoredBox(color: look.color),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [_head(l10n, look), _bar(l10n), _foot(l10n)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, CycleLook look) {
    final teacher = classroom.teacher;
    return Row(
      children: [
        Container(
          width: AppDimensions.clsListMedallion,
          height: AppDimensions.clsListMedallion,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: look.soft,
            borderRadius: AppRadius.brSm,
          ),
          // Classe unique : pas de lettre à montrer.
          child: level.classes.length == 1
              ? Icon(
                  look.icon,
                  size: AppDimensions.detailMiniIconSize,
                  color: look.ink,
                )
              : Text(
                  classroom.letter,
                  style: AppTypography.labelLarge.copyWith(
                    color: look.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                classroom.name,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                teacher == null
                    ? l10n.clsListNoTeacher
                    : ListsText.teacher(l10n, teacher),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '${classroom.load.total}',
          style: AppTypography.titleLarge.copyWith(
            fontSize: AppDimensions.clsListCardFigure,
            fontWeight: FontWeight.w700,
            color: AppColors.financeInk,
          ),
        ),
      ],
    );
  }

  Widget _bar(AppLocalizations l10n) {
    final load = classroom.load;
    if (load.total == 0) {
      return const SizedBox(
        height: AppDimensions.clsListSplit,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.clsListTrack,
            borderRadius: AppRadius.brPill,
          ),
        ),
      );
    }
    return EteeloSplitBar(
      height: AppDimensions.clsListSplit,
      showLegend: false,
      semanticsLabel:
          '${l10n.clsListTileGirls} ${load.girls}, '
          '${l10n.clsListTileBoys} ${load.boys}',
      segments: [
        EteeloSplitBarSegment(
          label: l10n.clsListTileGirls,
          valueLabel: '${load.girls}',
          value: load.girls,
          color: AppColors.terreCuite,
        ),
        EteeloSplitBarSegment(
          label: l10n.clsListTileBoys,
          valueLabel: '${load.boys}',
          value: load.boys,
          color: AppColors.bleuArdoise,
        ),
      ],
    );
  }

  Widget _foot(AppLocalizations l10n) {
    final load = classroom.load;
    final suspended = classroom.suspended.length;
    final base = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w700,
    );
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              style: base,
              children: [
                TextSpan(
                  text: l10n.clsListGirls(load.girls),
                  style: const TextStyle(color: AppColors.terreCuiteInk),
                ),
                const TextSpan(text: ' · '),
                TextSpan(
                  text: l10n.clsListBoys(load.boys),
                  style: const TextStyle(color: AppColors.bleuArdoise),
                ),
                if (suspended > 0)
                  TextSpan(
                    text: ' · ${l10n.clsListSuspended(suspended)}',
                    style: const TextStyle(fontWeight: FontWeight.w400),
                  ),
              ],
            ),
          ),
        ),
        for (final format in ClassListFormat.values)
          QuickFileButton(
            name: classroom.name,
            format: format,
            enabled: load.total > 0,
            onDownload: (retry) => onDownload(format, retry),
          ),
      ],
    );
  }
}
