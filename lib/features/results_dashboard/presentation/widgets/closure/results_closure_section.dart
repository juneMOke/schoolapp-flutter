import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_reason_dialog.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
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
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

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

  const ResultsClosureSection({
    super.key,
    required this.academicYearId,
    required this.dashboard,
    required this.canClose,
    required this.canReopen,
    required this.onChanged,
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
        libelle: line.libelle ?? line.code ?? '',
        code: line.code ?? '',
        elevesSansNote: line.elevesSansNote,
        coursSansNote: line.coursSansNote,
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
    final motif = await EteeloReasonDialog.show(
      context,
      EteeloReasonDialog(
        title: l10n.rtbReopenTitle(target.code),
        hint: [
          l10n.rtbReopenHint,
          if (target.bulletinsRemis > 0)
            l10n.rtbReopenDelivered(target.bulletinsRemis),
        ].join(' '),
        fieldLabel: l10n.rtbReopenMotif,
        helper: l10n.rtbReopenHelper,
        requiredError: l10n.rtbReopenMotifRequired,
        minLength: AppConstants.resultsDashboardReopenMotifMin,
        minLengthError: l10n.rtbReopenMotifShort(
          AppConstants.resultsDashboardReopenMotifMin,
        ),
        confirmLabel: l10n.rtbReopenCode(target.code),
        cancelLabel: l10n.rtbCancel,
        destructive: true,
        maxLength: AppConstants.resultsDashboardReopenMotifMax,
      ),
    );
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
        ResultsReopenFailure.notLast => l10n.rtbReopenNotLast,
        ResultsReopenFailure.published => l10n.rtbReopenPublished,
        ResultsReopenFailure.motifRequired => l10n.rtbReopenMotifShort(
          AppConstants.resultsDashboardReopenMotifMin,
        ),
        ResultsReopenFailure.forbidden => l10n.rtbReopenForbidden,
        ResultsReopenFailure.network => l10n.rtbReopenNetwork,
        _ => cubit.state.reopenMessage ?? l10n.rtbReopenImpossible,
      });
    }
    cubit.clearReopen();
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
          return ResultsPanel(
            icon: Icons.lock_outline,
            tone: AppColors.textSecondary,
            toneSoft: AppColors.surfaceAlt,
            title: allClosed
                ? l10n.rtbClosureAllClosedTitle
                : single?.libelle != null
                ? l10n.rtbClosureTitle(single!.libelle!)
                : l10n.rtbClosureTitleMany,
            subtitle: allClosed
                ? l10n.rtbClosureAllClosedText
                : l10n.rtbClosureSubtitle,
            child: switch (state.status) {
              ResultsClosureStatus.failure when board == null =>
                ResultsDashboardErrorState(
                  failure: state.failure!,
                  onRetry: () => context.read<ResultsClosureCubit>().refresh(),
                ),
              _ when board == null => const EteeloListSkeleton(rowCount: 3),
              _ => BlocBuilder<SchoolClosingCubit, SchoolClosingState>(
                builder: (context, closing) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, line) in lines.indexed) ...[
                      if (i > 0)
                        const SizedBox(height: AppDimensions.spacingXL),
                      ResultsClosureLineView(
                        line: line,
                        cases: _casesOf(line),
                        closing: closing,
                        caption: lines.length > 1
                            ? line.cycles.map((c) => c.libelle).join(' · ')
                            : null,
                        onClose: widget.canClose ? () => _close(line) : null,
                        onReopen: widget.canReopen && line.rouvrable != null
                            ? () => _reopen(line.rouvrable!)
                            : null,
                      ),
                    ],
                    if (board.historique.isNotEmpty) ...[
                      const SizedBox(height: AppDimensions.spacingM),
                      ResultsClosureHistory(events: board.historique),
                    ],
                  ],
                ),
              ),
            },
          );
        },
      ),
    );
  }
}
