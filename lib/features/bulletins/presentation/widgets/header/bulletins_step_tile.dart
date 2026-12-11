import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une case de la ligne d'étapes (spec §4.10) : code, icône d'état, « avec
/// l'examen » pour un trimestre (plus large, bleu pâle), texte d'état
/// coloré. Choisie : crème et or ; prochaine : pointillés orange et
/// étiquette « À sceller ». Une case à venir ne se choisit pas.
class BulletinsStepTile extends StatefulWidget {
  final BulletinUnite unite;
  final bool selected;
  final bool next;
  final VoidCallback? onTap;

  /// La progression d'une clôture qui tourne (`faits`, `total`).
  final (int, int)? running;

  const BulletinsStepTile({
    super.key,
    required this.unite,
    required this.selected,
    required this.next,
    this.onTap,
    this.running,
  });

  @override
  State<BulletinsStepTile> createState() => _BulletinsStepTileState();
}

class _BulletinsStepTileState extends State<BulletinsStepTile> {
  bool _hover = false;

  (IconData, Color, String) _status(AppLocalizations l10n) {
    final unite = widget.unite;
    final running = widget.running;
    if (running != null) {
      return (
        Icons.autorenew,
        AppColors.bleuProfond,
        l10n.bulletinsStepRunning(running.$1, running.$2),
      );
    }
    final date = unite.scelleLe;
    return switch (unite.etat) {
      BulletinUniteEtat.scellee => (
        Icons.lock_outline,
        AppColors.vertSavane,
        date == null
            ? l10n.bulletinsStepSealed
            : l10n.bulletinsStepSealedOn(BulletinsFormat.dayShort(date)),
      ),
      BulletinUniteEtat.prete => (
        Icons.check_circle_outline,
        AppColors.bleuProfond,
        l10n.bulletinsStepReady,
      ),
      BulletinUniteEtat.incomplete => (
        Icons.warning_amber_rounded,
        AppColors.warningInk,
        l10n.bulletinsStepIncomplete(unite.bulletinsIncomplets ?? 0),
      ),
      BulletinUniteEtat.aVenir => (
        Icons.calendar_today_outlined,
        AppColors.textMuted,
        l10n.bulletinsStepUpcoming,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unite = widget.unite;
    final on = widget.selected;
    final enabled = widget.onTap != null;
    final (icon, ink, label) = _status(l10n);
    final radius = BorderRadius.circular(AppDimensions.rtbCellRadius);
    final dashed = widget.next && !on;
    final surface = on
        ? AppColors.rtbCurrentSoft
        : unite.examen
        ? AppColors.bulTrimesterSurface
        : AppColors.surfaceRaised;
    final lift = enabled && (_hover || on) && resultsMotion(context);
    final tile = AnimatedContainer(
      duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
      curve: AppMotion.outCurve,
      width: unite.examen
          ? AppDimensions.bulletinsStepExamWidth
          : AppDimensions.bulletinsStepWidth,
      constraints: const BoxConstraints(
        minHeight: AppDimensions.bulletinsStepHeight,
      ),
      transform: Matrix4.translationValues(
        0,
        lift ? -AppDimensions.rtbCellLift : 0,
        0,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: radius,
        border: dashed
            ? null
            : Border.all(
                width: on
                    ? AppDimensions.bulletinsStepSelectedBorder
                    : AppDimensions.tileBorderWidth,
                color: on
                    ? AppColors.rtbCellSelectedBorder
                    : _hover && enabled
                    ? AppColors.rtbCellHoverBorder
                    : unite.examen
                    ? AppColors.bulTrimesterBorder
                    : AppColors.rtbCellBorder,
              ),
      ),
      child: CustomPaint(
        foregroundPainter: dashed
            ? DashedRRectPainter(
                color: AppColors.bulNextBorder,
                borderRadius: radius,
                strokeWidth: AppDimensions.bulletinsStepSelectedBorder,
                dash: AppDimensions.rtbDash,
                gap: AppDimensions.rtbDashGap,
              )
            : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.bulletinsStepPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          BulletinsFormat.code(l10n, unite),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyStrong.copyWith(
                            color: AppColors.bleuProfond,
                          ),
                        ),
                      ),
                      Icon(icon, size: AppDimensions.spacingM, color: ink),
                    ],
                  ),
                  if (unite.examen)
                    Text(
                      l10n.bulletinsStepWithExam,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  const SizedBox(height: AppDimensions.spacingXS),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: enabled,
      selected: on,
      enabled: enabled,
      label: '${BulletinsFormat.unite(l10n, unite)} · $label',
      // Le libellé dit tout : les textes de la case ne sont pas relus.
      excludeSemantics: true,
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // La prochaine émet un halo (spec §4.9).
            ResultsHalo(
              active: widget.next,
              color: AppColors.bulNextBorder,
              shape: BoxShape.rectangle,
              child: tile,
            ),
            if (widget.next) const _NextTag(),
          ],
        ),
      ),
    );
  }
}

/// L'étiquette « À sceller » posée sur le bord haut de la case.
class _NextTag extends StatelessWidget {
  const _NextTag();

  @override
  Widget build(BuildContext context) => Positioned(
    top: -AppDimensions.bulletinsStepTagHeight / 2,
    left: 0,
    right: 0,
    child: Center(
      child: Container(
        // Hauteur plancher : le texte agrandi la dépasse sans être rogné.
        constraints: const BoxConstraints(
          minHeight: AppDimensions.bulletinsStepTagHeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingS),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.bulNextBorder,
          borderRadius: BorderRadius.circular(
            AppDimensions.bulletinsStepTagHeight / 2,
          ),
        ),
        child: Text(
          AppLocalizations.of(context)!.bulletinsStepNextTag,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textOnDark,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    ),
  );
}
