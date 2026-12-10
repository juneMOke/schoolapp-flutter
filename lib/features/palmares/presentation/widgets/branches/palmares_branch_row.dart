import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de branche dépliable (P14) : nom et domaine, barre de la
/// moyenne avec le repère du seuil, lauréat(s) ; dépliée, le classement —
/// les 10 premiers, puis tous.
class PalmaresBranchRow extends StatefulWidget {
  final PalmaresBranchStat branch;
  final int seuil;
  final bool showClass;

  const PalmaresBranchRow({
    super.key,
    required this.branch,
    required this.seuil,
    required this.showClass,
  });

  @override
  State<PalmaresBranchRow> createState() => _PalmaresBranchRowState();
}

class _PalmaresBranchRowState extends State<PalmaresBranchRow> {
  bool _open = false;
  bool _all = false;

  static const _preview = 10;

  String _student(AppLocalizations l10n, PalmaresRankedStudent s) => [
    PalmaresText.name(s.eleve.nom, s.eleve.postnom, s.eleve.prenom),
    if (widget.showClass && s.classe != null) s.classe!,
    PalmaresText.percent(l10n, s.pourcentage),
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final b = widget.branch;
    final motion = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    final ranking = _all ? b.classement : b.classement.take(_preview).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < AppBreakpoints.palmaresCompactMax;
        final laureates = Text(
          b.laureats.map((s) => _student(l10n, s)).join(' — '),
          style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
        );
        return AnimatedContainer(
          duration: motion ? AppMotion.fast : Duration.zero,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: _open ? AppColors.bleuProfond : AppColors.surface,
                width: AppDimensions.spacingXS,
              ),
              bottom: const BorderSide(color: AppColors.border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => setState(() => _open = !_open),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spacingS),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.libelle,
                                style: AppTextStyles.bodyStrong.copyWith(
                                  color: AppColors.bleuProfond,
                                ),
                              ),
                              Text(
                                [
                                  ?b.partie,
                                  if (b.max != null)
                                    l10n.rplBranchOutOf(
                                      ResultsFormat.whole(b.max),
                                    ),
                                  if (b.sousLaMoitie > 0)
                                    l10n.rplBranchBelow(b.sousLaMoitie),
                                ].join(' · '),
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingS),
                        Expanded(
                          flex: 2,
                          child: _AverageBar(
                            value: b.moyenne,
                            seuil: widget.seuil,
                          ),
                        ),
                        if (!compact) ...[
                          const SizedBox(width: AppDimensions.spacingM),
                          Expanded(flex: 3, child: laureates),
                        ],
                        Icon(
                          _open ? Icons.expand_less : Icons.expand_more,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_open)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.spacingM,
                    0,
                    AppDimensions.spacingS,
                    AppDimensions.spacingS,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (compact) ...[
                        laureates,
                        const SizedBox(height: AppDimensions.spacingS),
                      ],
                      for (final s in ranking)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.spacingXS,
                          ),
                          child: Text(
                            '${PalmaresText.place(l10n, s.place, s.exAequo)}  '
                            '${_student(l10n, s)}',
                            style: AppTextStyles.body,
                          ),
                        ),
                      if (b.classement.length > _preview)
                        TextButton(
                          onPressed: () => setState(() => _all = !_all),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              0,
                              AppDimensions.minTouchTarget,
                            ),
                          ),
                          child: Text(
                            _all
                                ? l10n.rplBranchShowTop
                                : l10n.rplBranchShowAll(b.classement.length),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AverageBar extends StatelessWidget {
  final double? value;
  final int seuil;

  const _AverageBar({required this.value, required this.seuil});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final v = value;
    final tone = ResultsFormat.tone(v, seuil);
    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => SizedBox(
              height: AppDimensions.spacingS,
              child: Stack(
                children: [
                  Container(color: AppColors.surfaceAlt),
                  if (v != null)
                    FractionallySizedBox(
                      widthFactor: (v / 100).clamp(0.0, 1.0),
                      child: Container(color: tone),
                    ),
                  Positioned(
                    left: c.maxWidth * seuil / 100,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: AppDimensions.rtbDivider,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingS),
        Text(
          PalmaresText.percent(l10n, v),
          style: AppTextStyles.bodyStrong.copyWith(color: tone),
        ),
      ],
    );
  }
}
