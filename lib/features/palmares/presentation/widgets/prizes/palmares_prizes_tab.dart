import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/prizes/palmares_prize_panel.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/prizes/palmares_branch_prizes.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/prizes/palmares_prize_scopes.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_top_students.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Prix (R7, sous `academics.stats.read`) : l'excellence, puis un
/// prix par branche, pour le niveau, le cycle ou toute l'école.
class PalmaresPrizesTab extends StatefulWidget {
  final String academicYearId;
  final PalmaresProclamation proclamation;
  final PalmaresClassBlock block;
  final PalmaresPrizeScope scope;
  final ValueChanged<PalmaresPrizeScope> onScope;
  final void Function(String classroomId, String studentId) onStudent;

  const PalmaresPrizesTab({
    super.key,
    required this.academicYearId,
    required this.proclamation,
    required this.block,
    required this.scope,
    required this.onScope,
    required this.onStudent,
  });

  @override
  State<PalmaresPrizesTab> createState() => _PalmaresPrizesTabState();
}

class _PalmaresPrizesTabState extends State<PalmaresPrizesTab> {
  String get _cible => widget.proclamation.entete.base.cibleKey;

  List<(PalmaresPrizeScope, String)> _scopes(AppLocalizations l10n) => [
    if (widget.block.levelId != null)
      (PalmaresPrizeScope.level, widget.block.niveau ?? '—'),
    if (widget.block.cycleId != null)
      (PalmaresPrizeScope.cycle, widget.block.cycle ?? '—'),
    (PalmaresPrizeScope.school, l10n.rpvWholeSchool),
  ];

  /// Le périmètre demandé, sinon le premier possible.
  PalmaresPrizeScope get _scope => switch (widget.scope) {
    PalmaresPrizeScope.level when widget.block.levelId == null =>
      PalmaresPrizeScope.school,
    PalmaresPrizeScope.cycle when widget.block.cycleId == null =>
      PalmaresPrizeScope.school,
    final scope => scope,
  };

  PalmaresScopeQuery get _query => (
    academicYearId: widget.academicYearId,
    question: switch (_scope) {
      PalmaresPrizeScope.level => ResultsQuestion(
        cibleKey: _cible,
        scope: ResultsScope.level,
        scopeId: widget.block.levelId,
      ),
      PalmaresPrizeScope.cycle => ResultsQuestion(
        cibleKey: _cible,
        scope: ResultsScope.cycle,
        scopeId: widget.block.cycleId,
      ),
      PalmaresPrizeScope.school => ResultsQuestion(cibleKey: _cible),
    },
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PalmaresPrizesTab old) {
    super.didUpdateWidget(old);
    _load();
  }

  void _load() {
    unawaited(context.read<PalmaresLeadersCubit>().ensure(_query));
    if (_scope == PalmaresPrizeScope.level) {
      unawaited(context.read<PalmaresBranchesCubit>().ensure(_query));
    }
  }

  void _open(String? classroomId, String studentId) {
    if (classroomId != null) widget.onStudent(classroomId, studentId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scopes = _scopes(l10n);
    final name = scopes.firstWhere((s) => s.$1 == _scope).$2;
    const gap = SizedBox(height: AppDimensions.rdTilePad);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtRiseIn(
          child: PalmaresPrizeScopes(
            value: _scope,
            items: scopes,
            onChanged: widget.onScope,
          ),
        ),
        gap,
        EtRiseIn(delay: AppMotion.panelStep, child: _excellence(l10n, name)),
        gap,
        EtRiseIn(delay: AppMotion.panelStep * 2, child: _branches(l10n, name)),
      ],
    );
  }

  Widget _excellence(AppLocalizations l10n, String name) =>
      BlocBuilder<
        PalmaresLeadersCubit,
        PalmaresFetchState<PalmaresScopeQuery, PalmaresLeaders>
      >(
        builder: (context, state) {
          // Les prix d'un autre périmètre ne passent jamais sous ce titre.
          final leaders = state.query == _query ? state.value : null;
          final header = leaders?.entete;
          final step =
              header?.base.cibleLibelle ??
              widget.proclamation.entete.base.cibleLibelle;
          return PalmaresPrizePanel(
            icon: Icons.emoji_events_outlined,
            gold: true,
            title: l10n.rpvExcellence(name),
            subtitle: header?.provisoire ?? false
                ? l10n.rpvExcellenceTextProvisional(step)
                : l10n.rpvExcellenceText(step),
            onPrint: leaders == null || leaders.principale.isEmpty
                ? null
                : (repository) => repository.leadersPdf(
                    _query.academicYearId,
                    _query.question,
                  ),
            child: PalmaresPrizeBody<PalmaresLeaders>(
              value: leaders,
              failure: state.query == _query ? state.failure : null,
              onRetry: context.read<PalmaresLeadersCubit>().retry,
              builder: (leaders) => leaders.principale.isEmpty
                  ? Text(
                      l10n.rpvBranchPrizesNone,
                      style: AppTypography.rdCardNote.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    )
                  : ResultsTopStudents(
                      students: [
                        // Le serveur borne la liste et garde les ex æquo du
                        // dernier rang : ne pas la couper ici.
                        for (final s in leaders.principale)
                          palmaresStudentOf(s),
                      ],
                      showClass: true,
                      seuil: leaders.entete.base.seuil,
                      wideColumns: 4,
                      onStudent: (s) => _open(s.classroomId, s.studentId),
                    ),
            ),
          );
        },
      );

  Widget _branches(AppLocalizations l10n, String name) {
    if (_scope != PalmaresPrizeScope.level) {
      final level = widget.block.niveau;
      return PalmaresPrizePanel(
        icon: Icons.auto_stories_outlined,
        title: l10n.rpvBranchPrizes(name),
        subtitle: l10n.rpvBranchPrizesLevel,
        child: level == null || widget.block.levelId == null
            ? const SizedBox.shrink()
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: ResultsBoardButton(
                  icon: Icons.auto_stories_outlined,
                  label: l10n.rpvBranchPrizesSeeLevel(level),
                  onPressed: () => widget.onScope(PalmaresPrizeScope.level),
                ),
              ),
      );
    }
    return BlocBuilder<
      PalmaresBranchesCubit,
      PalmaresFetchState<PalmaresScopeQuery, PalmaresBranches>
    >(
      builder: (context, state) {
        final prizes = state.query == _query ? state.value : null;
        final won =
            prizes?.grilles.any(
              (g) => g.branches.any((b) => b.laureats.isNotEmpty),
            ) ??
            false;
        return PalmaresPrizePanel(
          icon: Icons.auto_stories_outlined,
          title: l10n.rpvBranchPrizes(name),
          subtitle: prizes?.entete.provisoire ?? false
              ? l10n.rpvBranchPrizesTextProvisional
              : l10n.rpvBranchPrizesText,
          onPrint: !won
              ? null
              : (repository) => repository.branchesPdf(
                  _query.academicYearId,
                  _query.question,
                ),
          child: PalmaresPrizeBody<PalmaresBranches>(
            value: prizes,
            failure: state.query == _query ? state.failure : null,
            onRetry: context.read<PalmaresBranchesCubit>().retry,
            builder: (prizes) => PalmaresBranchPrizes(
              prizes: prizes,
              onStudent: (w) => _open(w.classroomId, w.eleve.studentId),
            ),
          ),
        );
      },
    );
  }
}
