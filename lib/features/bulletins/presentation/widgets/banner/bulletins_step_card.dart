import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une étape de la frise (R2) : son code, où elle en est, « avec l'examen »
/// pour un trimestre. Choisie, elle passe en or ; la prochaine à sceller est
/// en pointillés sous une étiquette ; à venir, elle ne se choisit pas.
///
/// Scellée sous les yeux de l'utilisateur, elle tourne, grossit et rayonne.
class BulletinsStepCard extends StatefulWidget {
  final BulletinUnite unite;
  final bool selected;
  final bool next;

  /// La progression d'une clôture qui tourne (`faits`, `total`).
  final (int, int)? running;
  final VoidCallback? onTap;

  const BulletinsStepCard({
    super.key,
    required this.unite,
    required this.selected,
    required this.next,
    required this.onTap,
    this.running,
  });

  /// La largeur d'une carte, à la taille du texte.
  static double widthOf(BuildContext context, BulletinUnite unite) =>
      (unite.examen ? AppDimensions.buStepExam : AppDimensions.buStep) *
      MediaQuery.textScalerOf(context).scale(1);

  @override
  State<BulletinsStepCard> createState() => _BulletinsStepCardState();
}

class _BulletinsStepCardState extends State<BulletinsStepCard>
    with SingleTickerProviderStateMixin {
  late final _seal = AnimationController(
    vsync: this,
    duration: AppMotion.valueFlash,
  );
  bool _hover = false;
  bool _focus = false;

  @override
  void didUpdateWidget(covariant BulletinsStepCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    const sealed = BulletinUniteEtat.scellee;
    if (oldWidget.unite.id == widget.unite.id &&
        oldWidget.unite.etat != sealed &&
        widget.unite.etat == sealed &&
        resultsMotion(context)) {
      _seal.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _seal.dispose();
    super.dispose();
  }

  (IconData, Color, String) _status(AppLocalizations l10n) {
    final unite = widget.unite;
    if (widget.running case (final done, final total)) {
      return (
        Icons.autorenew_rounded,
        AppColors.kubaBannerOn,
        l10n.bulletinsStepRunning(done, total),
      );
    }
    final date = unite.scelleLe;
    return switch (unite.etat) {
      BulletinUniteEtat.scellee => (
        Icons.lock_outline_rounded,
        AppColors.resultsBannerSaved,
        date == null
            ? l10n.bulletinsStepSealed
            : l10n.bulletinsStepSealedOn(BulletinsFormat.dayShort(date)),
      ),
      BulletinUniteEtat.prete => (
        Icons.check_circle_outline_rounded,
        AppColors.resultsBannerSaved,
        l10n.bulletinsStepReady,
      ),
      BulletinUniteEtat.incomplete => (
        Icons.warning_amber_rounded,
        AppColors.resultsBannerWarning,
        l10n.bulletinsStepIncomplete(unite.bulletinsIncomplets ?? 0),
      ),
      BulletinUniteEtat.aVenir => (
        Icons.calendar_today_outlined,
        AppColors.kubaBannerOnMuted,
        l10n.bulletinsStepUpcoming,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, ink, label) = _status(l10n);
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: '${BulletinsFormat.unite(l10n, widget.unite)} · $label',
      excludeSemantics: true,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _seal,
        builder: (context, child) => _sealed(child!),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _card(context, l10n, icon, ink, label),
            if (widget.next)
              const PositionedDirectional(
                top: -AppDimensions.buStepTag / 2 - 1,
                end: AppDimensions.buStepTagInset,
                child: _NextTag(),
              ),
          ],
        ),
      ),
    );
  }

  /// Le sceau (M7) : 1,18 et −8°, puis 0,95 et +4°, sous un halo vert.
  Widget _sealed(Widget child) {
    if (!_seal.isAnimating) return child;
    final t = _seal.value;
    double at(double first, double second) => t < 0.3
        ? first * t / 0.3
        : t < 0.6
        ? first + (second - first) * (t - 0.3) / 0.3
        : second * (1 - (t - 0.6) / 0.4);
    return Transform.rotate(
      angle: at(-0.14, 0.07),
      child: Transform.scale(
        scale: 1 + at(AppDimensions.buSealScale - 1, -0.05),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            boxShadow: [
              BoxShadow(
                color: AppColors.resultsBannerSaved.withValues(
                  alpha: 0.5 * (1 - t),
                ),
                spreadRadius: AppDimensions.buSealSpread * t,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    IconData icon,
    Color ink,
    String label,
  ) {
    final unite = widget.unite;
    final on = widget.selected;
    final live = widget.onTap != null && !on;
    final upcoming = unite.etat == BulletinUniteEtat.aVenir;
    final motion = resultsMotion(context);
    final dashed = !on && (upcoming || widget.next);
    final text = on
        ? AppColors.bleuProfond
        : upcoming
        ? AppColors.kubaBannerOnMuted
        : AppColors.kubaBannerOn;
    return AnimatedContainer(
      duration: motion ? AppMotion.medium : Duration.zero,
      width: BulletinsStepCard.widthOf(context, unite),
      constraints: const BoxConstraints(minHeight: AppDimensions.buStepHeight),
      transform: Matrix4.translationValues(
        0,
        _hover && live && motion ? -AppDimensions.buStepLift : 0,
        0,
      ),
      decoration: BoxDecoration(
        color: on
            ? AppColors.orDoux
            : upcoming
            ? Colors.transparent
            : _hover && live
            ? AppColors.kubaBannerTileHover
            : unite.examen
            ? AppColors.resultsBannerField
            : AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: dashed
            ? null
            : Border.all(
                color: on || _focus
                    ? AppColors.orDoux
                    : AppColors.calendarBannerTileBorder,
              ),
        boxShadow: on
            ? const [
                BoxShadow(
                  color: AppColors.rdFriseShadow,
                  blurRadius: AppSpacing.md,
                  offset: Offset(0, AppSpacing.xs),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        foregroundPainter: dashed
            ? DashedRRectPainter(
                color: _focus
                    ? AppColors.orDoux
                    : widget.next
                    ? AppColors.kubaBannerOn
                    : AppColors.resultsBannerLine,
                borderRadius: AppRadius.brMd,
                strokeWidth: 1,
                dash: AppDimensions.coteCellDash,
                gap: AppDimensions.coteCellDashGap,
              )
            : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.brMd,
            onTap: widget.onTap,
            onHover: (v) => setState(() => _hover = v),
            onFocusChange: (v) => setState(() => _focus = v),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          BulletinsFormat.code(l10n, unite),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall.copyWith(
                            color: text,
                            height: 1.3,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        icon,
                        size: AppDimensions.buStepIcon,
                        color: on ? AppColors.bleuProfond : ink,
                      ),
                    ],
                  ),
                  if (unite.examen)
                    Text(
                      l10n.bulletinsStepWithExam,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        height: 1.2,
                        letterSpacing: 0,
                        fontWeight: FontWeight.w400,
                        color: on || upcoming
                            ? text
                            : AppColors.kubaBannerOnMuted,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xs / 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.rdMicro.copyWith(
                      color: on ? AppColors.bleuProfond : ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « À sceller », à cheval sur le bord de la prochaine étape.
class _NextTag extends StatelessWidget {
  const _NextTag();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.bulNextBorder,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight + 1),
      child: Text(
        AppLocalizations.of(context)!.bulletinsStepNextTag,
        style: AppTypography.resultsStepTag.copyWith(
          color: AppColors.surfaceRaised,
        ),
      ),
    ),
  );
}
