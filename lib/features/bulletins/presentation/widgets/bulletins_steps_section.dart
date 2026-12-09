import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletin_step_card.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_close_banner.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Les étapes de la classe » : une carte par étape ou période, puis le
/// bandeau de clôture (ou la note du compte de saisie) et l'issue de la
/// dernière clôture.
class BulletinsStepsSection extends StatelessWidget {
  final List<BulletinUnite> unites;
  final String? selectedId;
  final int effectif;
  final String classe;
  final ValueChanged<String> onSelect;

  const BulletinsStepsSection({
    super.key,
    required this.unites,
    required this.selectedId,
    required this.effectif,
    required this.classe,
    required this.onSelect,
  });

  /// La progression d'une case : celle que l'écran suit, sinon celle que le
  /// serveur annonce.
  static (int, int)? _running(ClotureState cloture, BulletinUnite unite) {
    final task = cloture.task;
    if (cloture.busy && cloture.cible?.id == unite.id) {
      return task == null ? (0, 0) : (task.faits, task.total);
    }
    final enCours = unite.clotureEnCours;
    return enCours == null ? null : (enCours.emis, enCours.total);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final byStage = unites.parEtape;
    final next = unites.prochaine;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  byStage
                      ? l10n.bulletinsStepsTitleStages
                      : l10n.bulletinsStepsTitlePeriods,
                  style: AppTypography.bulletinsSectionTitle.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
                Text(
                  byStage
                      ? l10n.bulletinsStepsRuleStages
                      : unites.any((u) => u.kind == BulletinUniteKind.periode)
                      ? l10n.bulletinsStepsRuleMixed
                      : l10n.bulletinsStepsRulePeriods,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            BlocBuilder<ClotureCubit, ClotureState>(
              buildWhen: (previous, current) =>
                  previous.task != current.task ||
                  previous.status != current.status,
              builder: (context, cloture) => LayoutBuilder(
                builder: (context, constraints) {
                  const gap = AppSpacing.md;
                  final columns =
                      ((constraints.maxWidth + gap) /
                              (AppDimensions.bulletinsStepCardMinWidth + gap))
                          .floor()
                          .clamp(1, unites.length);
                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final (i, unite) in unites.indexed)
                        SizedBox(
                          width: width,
                          child: BulletinStepCard(
                            unite: unite,
                            selected: unite.id == selectedId,
                            next: unite.id == next?.id,
                            previous: i == 0 ? null : unites[i - 1],
                            effectif: effectif,
                            running: _running(cloture, unite),
                            onTap: () => onSelect(unite.id),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            BulletinsCloseBanner(
              unites: unites,
              selectedId: selectedId,
              effectif: effectif,
              classe: classe,
            ),
          ],
        ),
      ),
    );
  }
}
