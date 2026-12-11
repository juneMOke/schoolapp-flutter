import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/header/bulletins_step_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Les étapes de l'année » : une case par étape, dans l'ordre où elles se
/// scellent ; défilement horizontal quand la place manque (spec §4.1).
class BulletinsStepStrip extends StatelessWidget {
  final List<BulletinUnite> unites;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  /// Rejoue l'arrivée en cascade (une autre classe).
  final Object? replayKey;

  const BulletinsStepStrip({
    super.key,
    required this.unites,
    required this.selectedId,
    required this.onSelect,
    this.replayKey,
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
    final next = unites.prochaine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingXS,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              l10n.bulletinsStepsTitle,
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
            Text(
              l10n.bulletinsStepsRule,
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingS),
        BlocBuilder<ClotureCubit, ClotureState>(
          buildWhen: (p, c) => p.task != c.task || p.status != c.status,
          builder: (context, cloture) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // Découpé : au téléphone, les cases hors de vue ne débordent pas
            // du bandeau. Le padding garde la place de l'étiquette « À
            // sceller », du soulèvement et du halo.
            clipBehavior: Clip.hardEdge,
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacingXS,
              AppDimensions.bulletinsStepTagHeight,
              AppDimensions.spacingS,
              AppDimensions.spacingS,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, unite) in unites.indexed) ...[
                  if (i > 0) const SizedBox(width: AppDimensions.spacingS),
                  ResultsCascade(
                    index: i,
                    replayKey: replayKey,
                    child: BulletinsStepTile(
                      unite: unite,
                      selected: unite.id == selectedId,
                      next: unite.id == next?.id,
                      running: _running(cloture, unite),
                      onTap: unites.choisissable(unite)
                          ? () => onSelect(unite.id)
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
