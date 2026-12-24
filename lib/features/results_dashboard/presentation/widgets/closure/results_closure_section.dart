import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_restore_exam_dialog.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_without_exam_dialog.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_class_filling_cubit.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_saisie_address.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_closure_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_close_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_history.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_line_view.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closed_banner.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_reopen_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_missing_dialog.dart';

/// Le bloc Clôture (spec §4.9) : toujours **toute l'école**, quel que soit le
/// périmètre regardé. Une ligne par rythme ; l'historique des gestes en bas.
///
/// Un geste porte un identifiant tiré une fois : un lancement resté sans
/// réponse se relance avec le même, et le serveur ne refait rien.
class ResultsClosureSection extends StatefulWidget {
  final String academicYearId;
  final ResultsDashboard dashboard;
  final bool canClose;
  final bool canReopen;

  /// Une clôture ou une réouverture a changé les chiffres.
  final VoidCallback onChanged;

  /// Le palmarès et les bulletins de la période, une fois close.
  final ValueChanged<String>? onPalmares;
  final ValueChanged<String>? onReports;

  const ResultsClosureSection({
    super.key,
    required this.academicYearId,
    required this.dashboard,
    required this.canClose,
    required this.canReopen,
    required this.onChanged,
    this.onPalmares,
    this.onReports,
  });

  @override
  State<ResultsClosureSection> createState() => _ResultsClosureSectionState();
}

class _ResultsClosureSectionState extends State<ResultsClosureSection> {
  static const _uuid = Uuid();

  /// cibleKey → identifiant du geste en attente d'une issue certaine.
  final Map<String, String> _closeGestes = {};
  final Map<String, String> _reopenGestes = {};

  @override
  void initState() {
    super.initState();
    context.read<ResultsClosureCubit>().load(widget.academicYearId);
  }

  @override
  void didUpdateWidget(covariant ResultsClosureSection old) {
    super.didUpdateWidget(old);
    if (old.academicYearId != widget.academicYearId) {
      context.read<ResultsClosureCubit>().load(widget.academicYearId);
    }
  }

  /// Une tâche que le serveur dit en cours (autre poste, retour sur la
  /// page) est suivie.
  void _onBoard(BuildContext context, ResultsClosureState state) {
    final closing = context.read<SchoolClosingCubit>();
    for (final line in state.board?.lignes ?? const <ResultsClosureLine>[]) {
      final task = line.tacheEnCoursId;
      if (task != null && line.cibleKey != null) {
        closing.follow(line.cibleKey!, line.code, task);
      }
    }
  }

  void _onClosing(BuildContext context, SchoolClosingState state) {
    final key = state.cibleKey;
    if (state.status == SchoolClosingStatus.done) {
      if (key != null) _closeGestes.remove(key);
      if ((state.task?.refusees ?? 0) == 0) {
        AppSnackBar.showSuccess(
          context,
          AppLocalizations.of(context)!.rtbClosingDone(state.code ?? ''),
        );
      }
      context.read<ResultsClosureCubit>().refresh();
      widget.onChanged();
    } else if (state.status == SchoolClosingStatus.failure) {
      // Sans réponse, le même geste se rejoue ; refusé, le suivant est neuf.
      if (key != null && state.failure != SchoolClosingFailure.uncertain) {
        _closeGestes.remove(key);
      }
      context.read<ResultsClosureCubit>().refresh();
    }
  }

  Future<void> _close(ResultsClosureLine line) async {
    final key = line.cibleKey;
    if (key == null) return;
    final confirmed = await ResultsCloseDialog.show(
      context,
      ResultsCloseDialog(
        line: line,
        title: _title(AppLocalizations.of(context)!, line),
      ),
    );
    if (!mounted || confirmed != true) return;
    final geste = _closeGestes.putIfAbsent(key, _uuid.v4);
    await context.read<SchoolClosingCubit>().launch(
      academicYearId: widget.academicYearId,
      cibleKey: key,
      code: line.code ?? '',
      elevesSansNoteVus: line.elevesSansNote,
      gesteId: geste,
    );
  }

  Future<void> _reopen(ResultsReopenable target) async {
    final l10n = AppLocalizations.of(context)!;
    final motif = await ResultsReopenDialog.show(context, target);
    if (!mounted || motif == null || motif.isEmpty) return;
    final cubit = context.read<ResultsClosureCubit>();
    final geste = _reopenGestes.putIfAbsent(target.cibleKey, _uuid.v4);
    final ok = await cubit.reopen(
      cibleKey: target.cibleKey,
      code: target.code,
      motif: motif,
      gesteId: geste,
    );
    if (!mounted) return;
    final failure = cubit.state.reopenFailure;
    if (ok || failure != ResultsReopenFailure.network) {
      _reopenGestes.remove(target.cibleKey);
    }
    if (ok) {
      AppSnackBar.showSuccess(context, l10n.rtbReopenDone(target.code));
      widget.onChanged();
    } else {
      AppSnackBar.showError(context, switch (failure) {
        ResultsReopenFailure.notLast => l10n.rtbReopenNotLast(
          ResultsUnitScope.of(context),
        ),
        ResultsReopenFailure.published => l10n.rtbReopenPublished(
          ResultsUnitScope.of(context),
        ),
        ResultsReopenFailure.motifRequired => l10n.rtbReopenMotifShort(
          AppConstants.resultsDashboardReopenMotifMin,
        ),
        ResultsReopenFailure.forbidden => l10n.rtbReopenForbidden(
          ResultsUnitScope.of(context),
        ),
        ResultsReopenFailure.network => l10n.rtbReopenNetwork,
        _ =>
          cubit.state.reopenMessage ??
              l10n.rtbReopenImpossible(ResultsUnitScope.of(context)),
      });
    }
    cubit.clearReopen();
  }

  Future<void> _withoutExam(
    ResultsMissingExams classe,
    ResultsMissingExam exam,
  ) async {
    final motif = await ResultsWithoutExamDialog.show(
      context,
      ResultsWithoutExamDialog(classe: classe.classe, exam: exam),
    );
    if (!mounted || motif == null) return;
    final failure = await context
        .read<ResultsClosureCubit>()
        .declareWithoutExam(exam, motif: motif);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (failure == null) {
      AppSnackBar.showSuccess(context, l10n.rdNoExamDone(exam.libelle));
      widget.onChanged();
    } else {
      AppSnackBar.showError(
        context,
        ResultsWithoutExamDialog.message(
          l10n,
          failure,
          unit: ResultsUnitScope.of(context),
        ),
      );
    }
  }

  /// L'examen d'un cours déclaré « sans examen » compte de nouveau.
  Future<void> _restoreExam(
    ResultsMissingExams classe,
    ResultsMissingExam exam,
  ) async {
    final confirmed = await ResultsRestoreExamDialog.show(
      context,
      ResultsRestoreExamDialog(classe: classe.classe, course: exam.libelle),
    );
    if (!mounted || confirmed != true) return;
    final failure = await context.read<ResultsClosureCubit>().restoreExam(exam);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (failure == null) {
      AppSnackBar.showSuccess(context, l10n.rdExamRestored(exam.libelle));
      widget.onChanged();
    } else {
      AppSnackBar.showError(
        context,
        ResultsWithoutExamDialog.message(
          l10n,
          failure,
          unit: ResultsUnitScope.of(context),
        ),
      );
    }
  }

  /// « Clôturer la 5ème période » ; un trimestre ou un semestre est masculin.
  static String _title(AppLocalizations l10n, ResultsClosureLine line) {
    final label = line.libelle;
    if (label == null) return l10n.rtbCloseCode(line.code ?? '');
    return switch (line.uniteCloture) {
      'PERIODE' => l10n.rdCloseThe(label),
      'ETAPE' => l10n.rdCloseTheStage(label),
      _ => l10n.rtbClosureTitle(label),
    };
  }

  /// « Ce qui manque » d'une classe, sur l'étape à clore.
  Future<void> _missing(ResultsClosureLine line, ResultsClassReadiness c) {
    final canEnter = PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.academicsGradeEnter]),
    );
    return ResultsMissingDialog.show(
      context,
      cubit: GetIt.instance.get<ResultsClassFillingCubit>,
      dialog: ResultsMissingDialog(
        classroomId: c.classroomId,
        cibleKey: line.cibleKey,
        classe: ResultsClassFill(
          classroomId: c.classroomId,
          name: c.classe,
          state: c.etat,
          counts: ResultsFillCounts(
            percent: c.saisiePercent == null
                ? null
                : c.saisiePercent! >= 100
                ? 100
                : c.saisiePercent!.round().clamp(0, 99),
            missing: c.notesManquantes,
            emptyCourses: c.coursVides,
            partialCourses: c.coursIncomplets,
            incompleteStudents: c.elevesIncomplets + c.elevesSansNote,
          ),
        ),
        level: '',
        stage: ResultsFillStage(
          cibleKey: line.cibleKey,
          code: line.code,
          label: line.libelle,
        ),
        onEnter: canEnter
            ? () => context.go(
                Uri(
                  path: AppRoutesNames.homeSubMenuPath(
                    MenuConstants.resultatsSaisieId,
                  ),
                  queryParameters: {CoteSaisieAddress.classe: c.classroomId},
                ).toString(),
              )
            : null,
        // La relance part du Remplissage, qui sait si elle est disponible.
        canRemind: false,
      ),
    );
  }

  /// Les cases du rythme d'une ligne : la frise qui partage ses cycles.
  List<ResultsFriseCase> _casesOf(ResultsClosureLine line) {
    final ids = {for (final c in line.cycles) c.id};
    for (final frise in widget.dashboard.frises) {
      if (frise.rythme != line.rythme) continue;
      if (ids.isEmpty || frise.cycles.any((c) => ids.contains(c.id))) {
        return frise.cases;
      }
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocListener(
      listeners: [
        BlocListener<ResultsClosureCubit, ResultsClosureState>(
          listenWhen: (p, c) => p.board != c.board && c.board != null,
          listener: _onBoard,
        ),
        BlocListener<SchoolClosingCubit, SchoolClosingState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: _onClosing,
        ),
      ],
      child: BlocBuilder<ResultsClosureCubit, ResultsClosureState>(
        buildWhen: (p, c) => p.status != c.status || p.board != c.board,
        builder: (context, state) {
          final board = state.board;
          final lines = board?.lignes ?? const <ResultsClosureLine>[];
          final single = lines.length == 1 ? lines.first : null;
          final allClosed = board?.toutesCloturees ?? false;
          return ResultsBoardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResultsBoardHead(
                  icon: Icons.lock_outline_rounded,
                  ink: AppColors.rdLockInk,
                  soft: AppColors.rdLockSoft,
                  line: AppColors.rdLockLine,
                  title: allClosed
                      ? l10n.rtbClosureAllClosedTitle(
                          ResultsUnitScope.of(context),
                        )
                      : single?.libelle != null
                      ? _title(l10n, single!)
                      : l10n.rtbClosureTitleMany(ResultsUnitScope.of(context)),
                  subtitle: allClosed
                      ? l10n.rtbClosureAllClosedText
                      : l10n.rdCloseSubtitle(ResultsUnitScope.of(context)),
                ),
                switch (state.status) {
                  ResultsClosureStatus.failure when board == null =>
                    ResultsDashboardErrorState(
                      failure: state.failure!,
                      onRetry: () =>
                          context.read<ResultsClosureCubit>().refresh(),
                    ),
                  _ when board == null => const EteeloListSkeleton(rowCount: 3),
                  _ => BlocBuilder<SchoolClosingCubit, SchoolClosingState>(
                    builder: (context, closing) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, line) in lines.indexed) ...[
                          if (i > 0)
                            const SizedBox(
                              height: AppDimensions.rdStatColumnGap,
                            ),
                          ResultsClosureLineView(
                            line: line,
                            cases: _casesOf(line),
                            closing: closing,
                            onClass: (c) => _missing(line, c),
                            onWithoutExam: widget.canClose
                                ? _withoutExam
                                : null,
                            onRestoreExam: widget.canClose
                                ? _restoreExam
                                : null,
                            caption: lines.length > 1
                                ? line.cycles.map((c) => c.libelle).join(' · ')
                                : null,
                            onClose: widget.canClose
                                ? () => _close(line)
                                : null,
                            onReopen: widget.canReopen && line.rouvrable != null
                                ? () => _reopen(line.rouvrable!)
                                : null,
                          ),
                        ],
                        if (closing.status == SchoolClosingStatus.done &&
                            (closing.task?.refusees ?? 0) == 0) ...[
                          const SizedBox(height: AppDimensions.rdTilePad),
                          ResultsClosedBanner(
                            code: closing.code ?? '',
                            onPalmares:
                                closing.cibleKey == null ||
                                    widget.onPalmares == null
                                ? null
                                : () => widget.onPalmares!(closing.cibleKey!),
                            onReports:
                                closing.cibleKey == null ||
                                    widget.onReports == null
                                ? null
                                : () => widget.onReports!(closing.cibleKey!),
                          ),
                        ],
                        if (board.historique.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          ResultsClosureHistory(events: board.historique),
                        ],
                      ],
                    ),
                  ),
                },
              ],
            ),
          );
        },
      ),
    );
  }
}
