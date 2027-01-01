import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_mention_look.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_medal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un élève à la proclamation (R5) : sa place, son nom, son %. Toute la
/// ligne ouvre son détail ; il arrive de la gauche, à son tour (M2).
class PalmaresLineRow extends StatefulWidget {
  final PalmaresLine line;
  final int order;
  final int seuil;
  final VoidCallback onOpen;

  const PalmaresLineRow({
    super.key,
    required this.line,
    required this.order,
    required this.seuil,
    required this.onOpen,
  });

  @override
  State<PalmaresLineRow> createState() => _PalmaresLineRowState();
}

class _PalmaresLineRowState extends State<PalmaresLineRow> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = widget.line;
    final compact = ResultsHeroFrame.isNarrow(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final look = palmaresMentionLook(line.mention);
    final name = line.eleve.fullName;
    final percent = l10n.rclPercent(
      ResultsFormat.rate(line.pourcentage, widget.seuil),
    );
    return EtRiseIn(
      delay:
          AppMotion.groupStagger *
          math.min(widget.order, AppMotion.cascadeMaxSteps),
      duration: AppMotion.blockRise,
      offset: const Offset(-AppDimensions.rpvSlide, 0),
      child: Semantics(
        button: true,
        excludeSemantics: true,
        onTap: widget.onOpen,
        label: l10n.rpvRow(
          name,
          PalmaresText.place(l10n, line.place, line.exAequo),
          percent,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onOpen,
            hoverColor: AppColors.rdHeadOpen,
            onFocusChange: (v) => setState(() => _focus = v),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: _focus
                    ? Border.all(
                        color: AppColors.orDoux,
                        width: AppDimensions.motionFocusRing,
                      )
                    : const Border(top: BorderSide(color: AppColors.rdRowLine)),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: compact
                      ? AppDimensions.rpvRowCompact
                      : AppDimensions.rpvRow,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact
                        ? AppSpacing.md
                        : AppDimensions.rdTabPad,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width:
                            scale *
                            (compact
                                ? AppDimensions.rpvPlaceCompact
                                : AppDimensions.rpvPlace),
                        child: _Place(line: line, compact: compact),
                      ),
                      ClassStudentAvatar(
                        identity: line.eleve,
                        size: compact
                            ? AppDimensions.rdNextAvatar
                            : AppDimensions.rcvAvatar,
                      ),
                      const SizedBox(width: AppDimensions.rdFriseGap),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: compact && scale == 1 ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.rdClassName.copyWith(
                            fontSize: compact
                                ? AppTypography.titleSmall.fontSize
                                : AppTypography.rdTab.fontSize,
                            fontWeight: FontWeight.w700,
                            color: AppColors.bleuProfond,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      if (line.decision case final decision? when !compact) ...[
                        Text(
                          PalmaresText.decision(l10n, decision),
                          style: AppTypography.rdCardNote.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                      ],
                      Text(
                        percent,
                        style: AppTypography.rdFriseValue.copyWith(
                          fontSize: compact
                              ? null
                              : AppTypography.titleMedium.fontSize! + 1,
                          color: line.mention == null
                              ? AppColors.rdLate
                              : look.ink,
                        ),
                      ),
                      SizedBox(
                        width: compact
                            ? AppDimensions.rdFriseGap
                            : AppSpacing.lg,
                      ),
                      _eye(compact),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _eye(bool compact) => Container(
    width: compact ? AppSpacing.xl + AppSpacing.xs : AppDimensions.rdRowEye,
    height: compact ? AppSpacing.xl + AppSpacing.xs : AppDimensions.rdRowEye,
    decoration: BoxDecoration(
      color: AppColors.rdEye,
      borderRadius: BorderRadius.circular(AppDimensions.rdRowEyeRadius),
    ),
    child: const Icon(
      Icons.visibility_outlined,
      size: AppDimensions.rdRowEyeIcon,
      color: AppColors.bleuArdoise,
    ),
  );
}

/// La place : médaille et « 1er » pour les trois premiers, « 4e » ensuite.
/// Au téléphone, la médaille seule.
class _Place extends StatelessWidget {
  final PalmaresLine line;
  final bool compact;

  const _Place({required this.line, required this.compact});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = line.place;
    final medal = place != null && place <= 3;
    final ordinal = place == null ? '—' : l10n.palmaresOrdinal(place);
    final text = !line.exAequo
        ? (compact && medal ? null : ordinal)
        : compact
        ? l10n.rplPlaceTiedShort(ordinal)
        : l10n.rplPlaceTied(ordinal);
    return Row(
      children: [
        if (medal) ...[
          ResultsMedal(
            place: place,
            size: compact && text != null
                ? AppDimensions.rdChipAvatar
                : AppDimensions.rdRankMedal,
          ),
          SizedBox(width: compact ? AppSpacing.xs : AppSpacing.tight),
        ],
        if (text != null)
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              style: AppTypography.resultsBannerControl.copyWith(
                fontWeight: FontWeight.w700,
                color: medal ? AppColors.rdAlmostInk : AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
