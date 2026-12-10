import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/by_class/palmares_mention_group.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_podium.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/page/palmares_buttons.dart';

/// Le bloc d'une classe (P10) : titre, chiffres et statut de la classe,
/// gestes Imprimer et Cérémonie, podium des trois premiers, liste groupée
/// par mention, puis les non classés.
class PalmaresClassBlockView extends StatelessWidget {
  final PalmaresClassBlock block;
  final int seuil;
  final VoidCallback onPrint;
  final VoidCallback onCeremony;

  const PalmaresClassBlockView({
    super.key,
    required this.block,
    required this.seuil,
    required this.onPrint,
    required this.onCeremony,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ranked = block.classes;
    final unranked = block.unranked;
    return Container(
      decoration: ResultsPanel.decoration(),
      padding: const EdgeInsets.all(AppDimensions.spacingL),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxWidth < AppBreakpoints.palmaresCompactMax;
          final head = _head(l10n);
          final actions = Wrap(
            spacing: AppDimensions.spacingS,
            runSpacing: AppDimensions.spacingS,
            children: [
              PalmaresOutlinedAction(
                icon: Icons.print_outlined,
                label: l10n.rplBlockPrint,
                onPressed: onPrint,
              ),
              if (ranked.isNotEmpty)
                // Le bouton or : un reflet passe au survol (spec §4.10).
                PalmaresGoldAction(
                  icon: Icons.campaign_outlined,
                  label: l10n.rplBlockCeremony,
                  onPressed: onCeremony,
                ),
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (compact) ...[
                head,
                const SizedBox(height: AppDimensions.spacingS),
                actions,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: head),
                    const SizedBox(width: AppDimensions.spacingM),
                    actions,
                  ],
                ),
              const SizedBox(height: AppDimensions.spacingM),
              const Divider(
                height: AppDimensions.rtbDivider,
                thickness: AppDimensions.rtbDivider,
                color: AppColors.border,
              ),
              const SizedBox(height: AppDimensions.spacingL),
              if (ranked.isEmpty)
                Text(
                  l10n.rplBlockEmpty,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textMuted,
                  ),
                )
              else ...[
                ResultsPodium(
                  students: [for (final l in ranked.take(3)) _student(l)],
                  showClass: false,
                  seuil: seuil,
                  countUp: true,
                ),
                // Les groupes apparaissent l'un après l'autre, après le
                // podium (spec §4.10 : 0,55 s, décalés de 120 ms).
                for (final (i, group) in PalmaresText.groups(
                  ranked,
                ).indexed) ...[
                  const SizedBox(height: AppDimensions.spacingL),
                  EteeloEntrance(
                    index: (i + 2) * 2,
                    duration: AppMotion.entranceSlow,
                    child: PalmaresMentionGroup(group: group, seuil: seuil),
                  ),
                ],
              ],
              if (unranked.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.spacingL),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.rplUnrankedTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(
                        text: l10n.rplUnrankedList(
                          unranked
                              .map(
                                (l) => PalmaresText.name(
                                  l.eleve.nom,
                                  l.eleve.postnom,
                                  l.eleve.prenom,
                                ),
                              )
                              .join(', '),
                        ),
                      ),
                    ],
                  ),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _head(AppLocalizations l10n) {
    final statut = block.provisoire
        ? ResultsStatut.provisoire
        : ResultsStatut.cloturee;
    final (ink, soft) = ResultsFormat.statutColors(statut);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingXS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              palmaresClassTitle(l10n, block),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (block.provisoire)
              ResultsStatusTag(
                look: ResultsStatusLook(
                  icon: ResultsFormat.statutIcon(statut),
                  label: block.provisoire
                      ? l10n.rplStatusProvisional
                      : l10n.rplStatusFinal,
                  ink: ink,
                  soft: soft,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingXS),
        Text(
          [
            if (block.moyenneClasse != null)
              l10n.rplBlockAverage(ResultsFormat.whole(block.moyenneClasse)),
            l10n.rplBlockPassed(block.reussites, block.elevesClasses),
            if (block.nonClasses > 0) l10n.rplBlockUnranked(block.nonClasses),
          ].join(' · '),
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppDimensions.rplClassMedallion,
          height: AppDimensions.rplClassMedallion,
          decoration: BoxDecoration(
            color: AppColors.terreCuiteSoft,
            borderRadius: BorderRadius.circular(
              AppDimensions.insPaveMedallionRadius,
            ),
            border: Border.all(color: AppColors.terreCuiteMuted),
          ),
          child: const Icon(
            Icons.workspace_premium_outlined,
            size: AppDimensions.rplClassMedallionIcon,
            color: AppColors.terreCuiteInk,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingM),
        Expanded(child: text),
      ],
    );
  }

  static ResultsStudent _student(PalmaresLine l) => ResultsStudent(
    studentId: l.eleve.studentId,
    nom: l.eleve.nom,
    postnom: l.eleve.postnom,
    prenom: l.eleve.prenom,
    place: l.place,
    exAequo: l.exAequo,
    pourcentage: l.pourcentage,
  );
}
