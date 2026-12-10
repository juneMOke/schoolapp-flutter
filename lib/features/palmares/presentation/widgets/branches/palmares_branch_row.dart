import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/branches/palmares_branch_ranking.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de branche dépliable (P14, maquette v-branche) : nom et
/// domaine, barre de la moyenne avec le repère du seuil, %, lauréat(s) avec
/// la médaille, chevron. Dépliée : filet bleu à gauche, le classement en
/// deux colonnes (les 10 premiers, puis tous) et « Voir la grille des notes ».
class PalmaresBranchRow extends StatefulWidget {
  final PalmaresBranchStat branch;
  final int seuil;
  final bool showClass;
  final VoidCallback? onShowGrid;

  const PalmaresBranchRow({
    super.key,
    required this.branch,
    required this.seuil,
    required this.showClass,
    this.onShowGrid,
  });

  @override
  State<PalmaresBranchRow> createState() => _PalmaresBranchRowState();
}

class _PalmaresBranchRowState extends State<PalmaresBranchRow> {
  bool _open = false;
  bool _all = false;

  static const _preview = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final b = widget.branch;
    final motion = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    final ranking = _all ? b.classement : b.classement.take(_preview).toList();
    final below = b.moyenne != null && b.moyenne! < widget.seuil;
    final ink = below ? ResultsMentionLook.ink(null) : AppColors.bleuProfond;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < AppBreakpoints.palmaresCompactMax;
        final laureates = _Laureates(branch: b, showClass: widget.showClass);
        return AnimatedContainer(
          duration: motion ? AppMotion.fast : Duration.zero,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: _open ? AppColors.bleuProfond : AppColors.surfaceRaised,
                width: AppDimensions.rplBranchOpenRule,
              ),
              bottom: const BorderSide(color: AppColors.border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsHover(
                builder: (context, hovered) => Material(
                  color: hovered
                      ? AppColors.rtbHoverWash
                      : AppColors.surfaceRaised,
                  child: InkWell(
                    onTap: () => setState(() => _open = !_open),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppDimensions.minTouchTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spacingS,
                          vertical: AppDimensions.spacingM,
                        ),
                        child: Row(
                          children: [
                            Expanded(flex: 3, child: _title(l10n, b)),
                            const SizedBox(width: AppDimensions.spacingM),
                            Expanded(
                              flex: 3,
                              // La barre se remplit à l'arrivée (spec §4.10).
                              child: ResultsGauge(
                                percent: b.moyenne,
                                color: below
                                    ? ResultsMentionLook.ink(null)
                                    : AppColors.bleuArdoise,
                                track: AppColors.rtbTrack,
                                height: AppDimensions.rplBranchBar,
                                marker: widget.seuil.toDouble(),
                              ),
                            ),
                            SizedBox(
                              width: AppDimensions.rplBranchPercent,
                              child: Text(
                                PalmaresText.percent(l10n, b.moyenne),
                                textAlign: TextAlign.end,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ),
                            if (!compact) ...[
                              const SizedBox(width: AppDimensions.spacingL),
                              Expanded(flex: 3, child: laureates),
                            ],
                            const SizedBox(width: AppDimensions.spacingS),
                            AnimatedRotation(
                              turns: _open ? 0.5 : 0,
                              duration: motion ? AppMotion.fast : Duration.zero,
                              child: const Icon(
                                Icons.expand_more,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Le classement se déplie en fondu (spec §4.10).
              AnimatedSize(
                duration: motion ? AppMotion.standard : Duration.zero,
                curve: AppMotion.outCurve,
                alignment: Alignment.topCenter,
                child: !_open
                    ? const SizedBox(width: double.infinity)
                    : EteeloEntrance(
                        index: 0,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppDimensions.spacingS,
                            0,
                            AppDimensions.spacingS,
                            AppDimensions.spacingM,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (compact) ...[
                                laureates,
                                const SizedBox(height: AppDimensions.spacingS),
                              ],
                              PalmaresBranchRanking(
                                students: ranking,
                                seuil: widget.seuil,
                                showClass: widget.showClass,
                              ),
                              Wrap(
                                spacing: AppDimensions.spacingS,
                                children: [
                                  if (b.classement.length > _preview)
                                    TextButton(
                                      onPressed: () =>
                                          setState(() => _all = !_all),
                                      style: _link,
                                      child: Text(
                                        _all
                                            ? l10n.rplBranchShowTop
                                            : l10n.rplBranchShowAll(
                                                b.classement.length,
                                              ),
                                      ),
                                    ),
                                  if (widget.onShowGrid != null)
                                    TextButton.icon(
                                      onPressed: widget.onShowGrid,
                                      icon: const Icon(
                                        Icons.grid_view_outlined,
                                      ),
                                      label: Text(l10n.rplBranchesShowGrid),
                                      style: _link,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  static final _link = TextButton.styleFrom(
    foregroundColor: AppColors.bleuProfond,
    minimumSize: const Size(0, AppDimensions.minTouchTarget),
  );

  Widget _title(AppLocalizations l10n, PalmaresBranchStat b) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        b.libelle,
        style: AppTextStyles.body.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      Text(
        [
          ?b.partie,
          if (b.max != null) l10n.rplBranchOutOf(ResultsFormat.whole(b.max)),
          if (b.sousLaMoitie > 0) l10n.rplBranchBelow(b.sousLaMoitie),
        ].join(' · '),
        style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
      ),
    ],
  );
}

/// Le ou les lauréats : médaille or, noms en gras (rognés), puis le % et
/// « ex æquo » s'ils sont plusieurs.
class _Laureates extends StatelessWidget {
  final PalmaresBranchStat branch;
  final bool showClass;

  const _Laureates({required this.branch, required this.showClass});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = branch.laureats;
    if (list.isEmpty) return const SizedBox.shrink();
    final names = list
        .map(
          (s) => [
            PalmaresText.name(s.eleve.nom, s.eleve.postnom, s.eleve.prenom),
            if (showClass && s.classe != null) s.classe!,
          ].join(' · '),
        )
        .join(', ');
    final pct = PalmaresText.percent(l10n, list.first.pourcentage);
    return Row(
      children: [
        const Icon(
          Icons.workspace_premium_outlined,
          size: AppDimensions.rplBranchMedal,
          color: AppColors.rtbGoldInk,
        ),
        const SizedBox(width: AppDimensions.spacingS),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                names,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                list.length > 1 ? l10n.rplBranchLaureateTied(pct) : pct,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
