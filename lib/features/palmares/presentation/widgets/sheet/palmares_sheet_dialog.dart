import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_mention_look.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_motif.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_sheet_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/sheet/palmares_sheet_table.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_head.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le détail d'un élève (R6), en fenêtre — une feuille du bas au téléphone.
/// ‹ › et ← → suivent l'ordre du classement de sa classe.
class PalmaresSheetDialog extends StatefulWidget {
  const PalmaresSheetDialog({super.key});

  static Future<void> show(BuildContext context) {
    final page = context.read<PalmaresProclamationCubit>();
    final sheet = context.read<PalmaresSheetCubit>();
    return etShowPopin<void>(
      context,
      (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: page),
          BlocProvider.value(value: sheet),
        ],
        child: const ResultsBoardText(child: PalmaresSheetDialog()),
      ),
      blurred: true,
      overShell: true,
    );
  }

  @override
  State<PalmaresSheetDialog> createState() => _PalmaresSheetDialogState();
}

class _PalmaresSheetDialogState extends State<PalmaresSheetDialog> {
  bool _back = false;
  bool _moved = false;

  void _go(List<String> order, int index, int step) {
    final next = index + step;
    if (index < 0 || next < 0 || next >= order.length) return;
    setState(() {
      _back = step < 0;
      _moved = true;
    });
    context.read<PalmaresSheetCubit>().show(order[next]);
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PalmaresSheetCubit, PalmaresSheetState>(
        listenWhen: (p, c) => p.question != null && c.question == null,
        listener: (context, _) => ResultsSheetFrame.close(context),
        child: BlocBuilder<PalmaresSheetCubit, PalmaresSheetState>(
          // Vidé, le détail garde son contenu le temps de se fermer.
          buildWhen: (_, c) => c.question != null,
          builder: _sheet,
        ),
      );

  Widget _sheet(BuildContext context, PalmaresSheetState state) {
    final l10n = AppLocalizations.of(context)!;
    final page = context.watch<PalmaresProclamationCubit>().state.proclamation;
    final grid = state.grid;
    final id = state.question?.studentId;
    final student = grid?.eleves.where((e) => e.studentId == id).firstOrNull;
    var order = [
      for (final e in grid?.eleves ?? const <PalmaresEleve>[])
        if (!e.nonClasse) e.studentId,
    ];
    if (grid != null && id != null && !order.contains(id)) {
      order = [for (final e in grid.eleves) e.studentId];
    }
    final index = id == null ? -1 : order.indexOf(id);
    final previous = index > 0 ? () => _go(order, index, -1) : null;
    final next = index >= 0 && index < order.length - 1
        ? () => _go(order, index, 1)
        : null;
    return ResultsSheetFrame(
      width: AppDimensions.rpvSheetWidth,
      bodyKey: id,
      onPrevious: previous,
      onNext: next,
      head: ResultsSheetHead(
        eyebrow: grid == null
            ? l10n.palmaresTitle
            : l10n.rpvSheetEyebrow(
                grid.entete.classe,
                grid.entete.porteeLibelle,
              ),
        studentKey: id,
        student: grid == null || student == null
            ? null
            : _student(l10n, grid, student),
        index: index,
        count: order.length,
        back: _back,
        moved: _moved,
        onPrevious: previous,
        onNext: next,
      ),
      body: _body(context, l10n, state, page, student),
    );
  }

  Widget _student(AppLocalizations l10n, Palmares grid, PalmaresEleve s) {
    final look = palmaresMentionLook(s.mention);
    final percent = l10n.rclPercent(
      ResultsFormat.rate(s.pourcentage, grid.entete.seuil),
    );
    return ResultsSheetStudent(
      avatar: (size) => PersonAvatar(
        firstName: s.prenom,
        lastName: s.nom,
        personId: s.studentId,
        size: size,
      ),
      name: PalmaresFormat.name(s),
      place: s.nonClasse ? null : s.place,
      percent: s.pourcentage,
      seuil: grid.entete.seuil,
      pills: [
        ResultsSheetPill(
          text: s.nonClasse || s.place == null
              ? l10n.palmaresNotRanked
              : l10n.rpvPlaceOf(
                  PalmaresText.place(l10n, s.place, s.exAequo),
                  grid.entete.classes,
                ),
        ),
        if (!s.nonClasse)
          ResultsSheetPill(
            text: ResultsMentionLook.label(l10n, s.mention),
            ink: look.ink,
            fill: look.soft,
          ),
        if (s.decision case final decision?)
          ResultsSheetPill(text: PalmaresText.decision(l10n, decision)),
      ],
      trailing: s.nonClasse || s.pourcentage == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  percent,
                  style: AppTypography.rdRingFigure.copyWith(
                    color: AppColors.kubaBannerOn,
                  ),
                ),
                Text(
                  l10n.rpvPoints(
                    '${PalmaresFormat.score(s.total)} / '
                    '${PalmaresFormat.score(s.max)}',
                  ),
                  style: AppTypography.rdCardNote.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    PalmaresSheetState state,
    PalmaresProclamation? page,
    PalmaresEleve? student,
  ) {
    final grid = state.grid;
    if (state.failure case final failure? when grid == null) {
      return ClassResultsErrorState(
        failure: failure,
        sheet: true,
        onRetry: () => unawaited(context.read<PalmaresSheetCubit>().retry()),
        onReconnect: () =>
            context.read<AuthBloc>().add(const AuthLogoutRequested()),
        onContactAdmin: resultatsContactSupport,
      );
    }
    if (grid == null) return const EteeloBarRowsSkeleton(rows: 8);
    if (student == null) {
      return const ClassResultsErrorState(
        failure: NotFoundFailure(''),
        sheet: true,
      );
    }
    final note = _note(l10n, grid, page);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PalmaresSheetTable(grid: grid, student: student),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            note,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textMutedAa,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }

  /// « 3ème période + 4ème période + Examen · 2ème trimestre (5 cours
  /// saisis). L'examen compte double. » — pour un trimestre seulement.
  static String? _note(
    AppLocalizations l10n,
    Palmares grid,
    PalmaresProclamation? page,
  ) {
    final cible = grid.entete.cibleKey;
    final group = page?.frises
        .expand((f) => f.groupes)
        .where((g) => g.cibleKey != null && g.cibleKey == cible)
        .firstOrNull;
    if (group == null) return null;
    final periods = [for (final c in group.cases) c.libelle].join(' + ');
    final step = grid.entete.porteeLibelle;
    final exam = grid.entete.motifs
        .where(
          (m) =>
              m.code == ResultsMotifCode.examenIncomplet &&
              (m.cibleKey == null || m.cibleKey == cible),
        )
        .firstOrNull;
    return exam == null
        ? l10n.rpvSheetExam(periods, step)
        : l10n.rpvSheetExamPartial(periods, step, exam.saisis ?? 0);
  }
}
