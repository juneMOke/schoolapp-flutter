import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/banner/bulletins_hero_figures.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/banner/bulletins_next_line.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/banner/bulletins_steps.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/banner/class_hero_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la page (R1 à R6) : la classe et l'étape, « Imprimer toute
/// la classe », le choix de la classe, les étapes de l'année, la prochaine à
/// sceller et quatre chiffres.
///
/// Sans étape (classe qui charge ou en erreur), il garde le choix de la
/// classe : rien ne bloque jamais le passage à une autre.
class BulletinsHero extends StatelessWidget {
  final ResultsScopeCatalog catalog;
  final String classroomId;
  final ValueChanged<String> onClassroom;
  final BulletinsState state;
  final BulletinsCibleState cible;
  final int? effectif;
  final ValueChanged<String> onSelect;

  /// `null` : rien à imprimer, ou une impression se prépare.
  final VoidCallback? onPrint;

  const BulletinsHero({
    super.key,
    required this.catalog,
    required this.classroomId,
    required this.onClassroom,
    required this.state,
    required this.cible,
    required this.effectif,
    required this.onSelect,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final room = catalog.classrooms
        .where((c) => c.id == classroomId)
        .firstOrNull;
    final level = catalog.levels
        .where((l) => l.id == room?.parentId)
        .firstOrNull;
    final ready = state.status == BulletinsStatus.ready;
    final unite = ready ? state.selected : null;
    final next = ready ? state.unites.prochaine : null;
    final narrow = ResultsHeroFrame.isNarrow(context);
    final classe = room?.label ?? '';
    return ResultsHeroFrame(
      stackActions: true,
      head: ResultsHeroHead(
        eyebrow: l10n.bulletinsHeroEyebrow(level?.label ?? '—'),
        title: unite == null
            ? l10n.bulletinsBandTitleClass(classe)
            : l10n.bulletinsBandTitle(
                classe,
                BulletinsFormat.unite(l10n, unite),
              ),
        status: unite == null ? '' : _status(context, l10n, unite),
      ),
      actions: [
        if (unite != null)
          KubaBannerAction(
            label: narrow ? l10n.bulletinsPrintShort : l10n.bulletinsPrintClass,
            icon: Icons.print_outlined,
            fill: AppColors.orDoux,
            ink: AppColors.bleuProfond,
            height: pointerTarget(context, AppDimensions.rdHeroButton),
            onPressed: onPrint,
          ),
      ],
      blocks: [
        ClassHeroScope(
          catalog: catalog,
          classroomId: classroomId,
          levelClasses: const [],
          onClassroom: onClassroom,
        ),
        if (unite != null) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BulletinsSteps(
                key: ValueKey(classroomId),
                unites: state.unites,
                selectedId: unite.id,
                onSelect: onSelect,
              ),
              if (next != null && next.id != unite.id) ...[
                const SizedBox(height: AppSpacing.tight),
                BulletinsNextLine(
                  next: next,
                  onPrepare: () => onSelect(next.id),
                ),
              ],
              const SizedBox(height: AppDimensions.rdTilePad),
              BulletinsHeroFigures(
                unite: unite,
                unites: state.unites,
                bulletins: state.bulletins,
                preparation: cible.preparation,
              ),
              const SizedBox(height: AppDimensions.rdTabPad),
            ],
          ),
        ],
      ],
    );
  }

  String _status(
    BuildContext context,
    AppLocalizations l10n,
    BulletinUnite unite,
  ) {
    final day = DateTime.tryParse(cible.results?.entete.aujourdhui ?? '');
    final date = unite.scelleLe;
    return [
      if (effectif case final n?) l10n.bulletinsBandStudents(n),
      BulletinsFormat.rempli(l10n, unite),
      if (unite.etat != BulletinUniteEtat.scellee)
        l10n.bulletinsStatusProvisional
      else if (date != null)
        l10n.bulletinsStatusSealed(BulletinsFormat.day(date)),
      if (day != null)
        l10n.bulletinsStatusToday(ResultsFormat.longDay(context, day)),
    ].join(' · ');
  }
}
