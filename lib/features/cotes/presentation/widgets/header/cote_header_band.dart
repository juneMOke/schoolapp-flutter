import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_switch.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_closed_banner.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_step_frise.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_save_status_indicator.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/scope/results_class_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le bandeau sait de la classe ouverte.
class CoteBandClass {
  final CoteClasse classe;
  final String classroomName;

  /// « 7ème (CTEB) ».
  final String? levelLabel;
  final int students;
  final CoteStepBoard board;
  final CoteStep step;

  const CoteBandClass({
    required this.classe,
    required this.classroomName,
    required this.levelLabel,
    required this.students,
    required this.board,
    required this.step,
  });
}

/// Le bandeau de la saisie (spec v2, bloc A) : la classe et l'étape, le % saisi
/// et l'enregistrement, la bascule de mode, la fiche centralisatrice, le choix
/// de la classe et la frise des étapes.
class CoteHeaderBand extends StatelessWidget {
  final List<ClassesListCycleOption> cycleOptions;
  final String? classroomId;
  final ValueChanged<OfflineClassroom> onClassroom;
  final CoteCourseSelection selection;

  /// La classe ouverte ; `null` avant, ou pendant son chargement.
  final CoteBandClass? opened;
  final ValueChanged<String> onStep;

  /// « Fiche centralisatrice » ; `null` sans le droit de lire les résultats.
  final VoidCallback? onFiche;

  const CoteHeaderBand({
    super.key,
    required this.cycleOptions,
    required this.classroomId,
    required this.onClassroom,
    required this.selection,
    required this.opened,
    required this.onStep,
    this.onFiche,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final l10n = AppLocalizations.of(context)!;
      final open = opened;
      final compact = constraints.maxWidth < AppBreakpoints.coteCourseRailMin;
      return EteeloEntrance(
        index: 0,
        child: KubaBanner(
          stripe: false,
          goldFilet: true,
          side: compact ? AppSpacing.lg : AppDimensions.resultsBannerSide,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _head(l10n, compact, constraints.maxWidth),
              const SizedBox(height: AppSpacing.md),
              ResultsClassScope(
                cycleOptions: cycleOptions,
                classroomId: classroomId,
                onClassroom: onClassroom,
                compact: compact,
              ),
              if (open != null) ...[
                const SizedBox(height: AppSpacing.md),
                CoteStepFrise(
                  classe: open.classe,
                  board: open.board,
                  selectedId: open.step.id,
                  onPick: onStep,
                ),
                if (open.step.closed) ...[
                  const SizedBox(height: AppSpacing.lg),
                  CoteClosedBanner(
                    stepName: CoteStepLabels.long(l10n, open.classe, open.step),
                  ),
                ],
              ],
            ],
          ),
        ),
      );
    },
  );

  Widget _head(AppLocalizations l10n, bool compact, double width) {
    final open = opened;
    final title = _Title(opened: open, compact: compact);
    if (open == null) return title;
    final mode = ListenableBuilder(
      listenable: selection,
      builder: (context, _) => ResultsBannerSwitch<CoteSaisieView>(
        semanticsLabel: l10n.coteViewLabel,
        expand: compact,
        selected: selection.view,
        onSelected: (view) => selection.view = view,
        options: [
          (
            value: CoteSaisieView.cours,
            icon: Icons.format_list_bulleted_rounded,
            label: l10n.coteModeCourseTitle,
          ),
          (
            value: CoteSaisieView.eleve,
            icon: Icons.person_outline_rounded,
            label: l10n.coteModeStudentTitle,
          ),
        ],
      ),
    );
    final fiche = onFiche == null
        ? null
        : ResultsBannerButton(
            icon: Icons.print_outlined,
            label: compact ? l10n.coteFicheShort : l10n.coteFicheAction,
            onPressed: onFiche,
          );
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: AppSpacing.md),
          if (fiche != null && width >= AppBreakpoints.resultsBannerActionsMin)
            Row(
              children: [
                Expanded(child: mode),
                const SizedBox(width: AppSpacing.sm),
                fiche,
              ],
            )
          else ...[
            mode,
          ],
          if (fiche != null &&
              width < AppBreakpoints.resultsBannerActionsMin) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(alignment: AlignmentDirectional.centerStart, child: fiche),
          ],
        ],
      );
    }
    // Les actions passent sous le titre quand elles ne tiennent plus à côté.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: title,
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [mode, ?fiche],
        ),
      ],
    );
  }
}

/// « Résultats · Saisie des notes · 7ème », « Classe 7e A · 3ème période », puis
/// l'effectif, le % saisi et l'enregistrement (R1).
class _Title extends StatelessWidget {
  final CoteBandClass? opened;
  final bool compact;

  const _Title({required this.opened, required this.compact});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final open = opened;
    final body = AppTypography.resultsBannerText.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    final heading = compact
        ? AppTypography.resultsBannerTitleCompact
        : AppTypography.coteBandTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        KubaBannerOvertitle(
          [
            l10n.menuResultats,
            l10n.subMenuResultatsSaisie,
            ?open?.levelLabel,
          ].join(' · '),
          caps: false,
        ),
        const SizedBox(height: AppSpacing.xs),
        ResultsTitleSwap(
          text: open == null
              ? l10n.coteBandTitleNoClass
              : l10n.coteBandTitle(
                  open.classroomName,
                  CoteStepLabels.long(l10n, open.classe, open.step),
                ),
          style: heading.copyWith(color: AppColors.kubaBannerOn),
        ),
        if (open != null) ...[
          const SizedBox(height: AppSpacing.tight),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.tight,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.coteBandStudents(open.students), style: body),
              _Progress(value: open.step.progress, style: body),
              BlocBuilder<CoteSaveCubit, CoteSaveStatus>(
                builder: (context, status) => CoteSaveStatusIndicator(
                  status: status,
                  onDark: true,
                  onRetry: context.read<CoteSaveCubit>().retry,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  final CoteCourseProgress value;
  final TextStyle style;

  const _Progress({required this.value, required this.style});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: AppDimensions.resultsBannerGauge,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              AppDimensions.coteBandGaugeHeight,
            ),
            child: LinearProgressIndicator(
              value: value.fraction,
              minHeight: AppDimensions.coteBandGaugeHeight,
              color: AppColors.orDoux,
              backgroundColor: AppColors.resultsFriseTrack,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: l10n.coteBandPercent('${value.percent}'),
                  style: const TextStyle(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: '  ${l10n.coteBandStepShare}'),
              ],
            ),
            style: style,
          ),
        ),
      ],
    );
  }
}
