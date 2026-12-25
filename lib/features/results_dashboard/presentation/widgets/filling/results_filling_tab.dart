import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_saisie_address.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_class_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_class_view.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_level.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_summary.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_missing_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_offline_note.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_scope_filters.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// L'onglet « Remplissage des notes » (R5 à R10) : toute l'école par niveau,
/// ou une classe en grand. Il décrit toujours l'étape à saisir.
class ResultsFillingTab extends StatefulWidget {
  final String academicYearId;
  final ResultsQuestion question;
  final ResultsScopeCatalog catalog;
  final ValueChanged<ResultsQuestion> onAsk;

  const ResultsFillingTab({
    super.key,
    required this.academicYearId,
    required this.question,
    required this.catalog,
    required this.onAsk,
  });

  @override
  State<ResultsFillingTab> createState() => _ResultsFillingTabState();
}

class _ResultsFillingTabState extends State<ResultsFillingTab> {
  final ResultsClassFillingCubit _detail = GetIt.instance();

  /// Ce que l'utilisateur a plié ou déplié ; le reste suit le défaut : les
  /// niveaux pas prêts sont ouverts.
  final _toggled = <String, bool>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ResultsFillingTab old) {
    super.didUpdateWidget(old);
    if (old.academicYearId != widget.academicYearId ||
        old.question != widget.question ||
        old.catalog != widget.catalog) {
      _load();
    }
  }

  @override
  void dispose() {
    _detail.close();
    super.dispose();
  }

  String? get _classroomId => widget.question.scope == ResultsScope.classroom
      ? widget.question.scopeId
      : null;

  /// Pour une classe, on demande son niveau : ses sœurs viennent avec elle.
  ResultsQuestion get _scope {
    final room = _classroomId;
    final levelId = room == null
        ? null
        : widget.catalog.pathOfClassroom(room).levelId;
    return levelId == null
        ? ResultsQuestion(
            scope: widget.question.scope,
            scopeId: widget.question.scopeId,
          )
        : ResultsQuestion(scope: ResultsScope.level, scopeId: levelId);
  }

  void _load() {
    context.read<ResultsFillingCubit>().ensure(widget.academicYearId, _scope);
    final room = _classroomId;
    if (room != null && room != _detail.state.classroomId) _detail.load(room);
  }

  bool _isOpen(ResultsLevelFill level) =>
      _toggled[level.levelId] ?? level.ready < level.classes;

  /// La Saisie, déjà sur cette classe et cette étape (Q10).
  VoidCallback? _entry(BuildContext context, {String? classroomId}) {
    if (!PermissionGate.allowsAccess(
      context,
      const ModuleAccess([Perm.academicsGradeEnter]),
    )) {
      return null;
    }
    return () => context.go(
      Uri(
        path: AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsSaisieId),
        queryParameters: classroomId == null
            ? null
            : {CoteSaisieAddress.classe: classroomId},
      ).toString(),
    );
  }

  Future<void> _open(
    ResultsFilling filling,
    ResultsLevelFill level,
    ResultsClassFill classe, {
    bool reminding = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final reminder = await ResultsMissingDialog.show(
      context,
      cubit: GetIt.instance.get<ResultsClassFillingCubit>,
      dialog: ResultsMissingDialog(
        classroomId: classe.classroomId,
        cibleKey: filling.stage.cibleKey,
        classe: classe,
        level: level.label,
        stage: filling.stage,
        onEnter: _entry(context, classroomId: classe.classroomId),
        canRemind: _canRemind(filling),
        reminding: reminding,
      ),
    );
    if (!mounted || reminder == null) return;
    final sent = reminder.countOf(ResultsReminderStatus.sent);
    if (sent > 0) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.rdRemindSent} · ${l10n.rdRemindSentTo(sent, classe.name)}',
          ),
        ),
      );
    }
    // La ligne porte maintenant la date de la relance.
    await context.read<ResultsFillingCubit>().refresh();
  }

  bool _canRemind(ResultsFilling filling) =>
      filling.canRemind &&
      filling.cachedAt == null &&
      PermissionGate.allowsAccess(
        context,
        const ModuleAccess([Perm.academicsTeacherRemind]),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entry = _entry(context);
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultsScopeFilters(
          catalog: widget.catalog,
          question: widget.question,
          onAsk: widget.onAsk,
          trailing: entry == null || narrow
              ? null
              : ResultsBoardButton(
                  icon: Icons.edit_outlined,
                  label: l10n.rdOpenEntry,
                  height: AppDimensions.rdFilterHeight,
                  onPressed: entry,
                ),
        ),
        const SizedBox(height: AppDimensions.rdTilePad),
        BlocBuilder<ResultsFillingCubit, ResultsFillingState>(
          builder: _content,
        ),
      ],
    );
  }

  Widget _content(BuildContext context, ResultsFillingState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.failure case final failure?) {
      return ResultsDashboardErrorState(
        failure: failure,
        onRetry: context.read<ResultsFillingCubit>().refresh,
      );
    }
    final filling = state.filling;
    if (filling == null) {
      return const ResultsBoardCard(child: EteeloBarRowsSkeleton(rows: 5));
    }
    if (filling.allClosed) {
      return EteeloEmptyResult(
        medallionIcon: Icons.lock_outline_rounded,
        label: l10n.rdAllClosedTitle(ResultsUnitScope.of(context)),
        description: l10n.rdAllClosedText,
        fullWidthCard: true,
      );
    }
    final room = _classroomId;
    if (room != null) {
      for (final level in filling.levels) {
        for (final c in level.lines) {
          if (c.classroomId == room) return _single(context, filling, level, c);
        }
      }
      // La réponse de l'ancien périmètre est encore là : on attend la bonne.
      if (state.loading) {
        return const ResultsBoardCard(child: EteeloBarRowsSkeleton(rows: 5));
      }
    }
    if (filling.levels.isEmpty || room != null) {
      return EteeloEmptyResult(
        medallionIcon: Icons.groups_outlined,
        label: l10n.rdNoClassTitle,
        description: l10n.rdNoClassText(ResultsUnitScope.of(context)),
        fullWidthCard: true,
      );
    }
    // Aucune classe comptée, l'étape est à venir : « 0 / 0 » n'apprend rien.
    if (filling.classes == 0 &&
        filling.levels.any(
          (l) => l.lines.any((c) => c.state == ResultsFillState.upcoming),
        )) {
      return EteeloEmptyResult(
        medallionIcon: Icons.schedule_rounded,
        label: l10n.rdStateUpcoming,
        description: l10n.rtbClosingNotStarted(ResultsUnitScope.of(context)),
        fullWidthCard: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (filling.cachedAt != null) ...[
          ResultsOfflineNote(at: filling.cachedAt!, updating: state.loading),
          const SizedBox(height: AppDimensions.rdTilePad),
        ],
        ResultsFillSummary(filling: filling, scopeLabel: _scopeLabel(l10n)),
        const SizedBox(height: AppSpacing.xs),
        _legend(l10n, filling),
        for (final level in _shown(filling))
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.rdFriseGap),
            child: ResultsFillLevel(
              key: ValueKey(level.levelId),
              level: level,
              open: _isOpen(level),
              onToggle: () =>
                  setState(() => _toggled[level.levelId] = !_isOpen(level)),
              onOpenClass: (c) => _open(filling, level, c),
            ),
          ),
      ],
    );
  }

  Widget _single(
    BuildContext context,
    ResultsFilling filling,
    ResultsLevelFill level,
    ResultsClassFill classe,
  ) => BlocProvider<ResultsClassFillingCubit>.value(
    value: _detail,
    child: ResultsFillClassView(
      level: level,
      classe: classe,
      stage: filling.stage,
      onBack: () => widget.onAsk(
        widget.question.withScope(ResultsScope.level, level.levelId),
      ),
      onSibling: (id) =>
          widget.onAsk(widget.question.withScope(ResultsScope.classroom, id)),
      onEnter: _entry(context, classroomId: classe.classroomId),
      onRemind: _canRemind(filling) && classe.missing.isNotEmpty
          ? () => _open(filling, level, classe, reminding: true)
          : null,
      onRetry: () => _detail.load(classe.classroomId),
    ),
  );

  /// Une maternelle n'a pas de barème : « 0 / 0 classe prête » n'apprend rien.
  /// Si aucun niveau n'a de classe à noter, on les montre tous.
  static List<ResultsLevelFill> _shown(ResultsFilling filling) {
    final graded = filling.levels.where((l) => l.classes > 0).toList();
    return graded.isEmpty ? filling.levels : graded;
  }

  String _scopeLabel(AppLocalizations l10n) {
    final path = widget.catalog.pathOf(widget.question);
    String? of(List<ResultsScopeItem> items, String? id) =>
        items.where((i) => i.id == id).firstOrNull?.label;
    return of(widget.catalog.levels, path.levelId) ??
        of(widget.catalog.cycles, path.cycleId) ??
        l10n.rdScopeSchool;
  }

  Widget _legend(AppLocalizations l10n, ResultsFilling filling) {
    final allOpen = _shown(filling).every(_isOpen);
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
      fontWeight: FontWeight.w400,
    );
    final title = Text(
      l10n.rdByLevel,
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w700,
      ),
    );
    final toggle = TextButton(
      onPressed: () => setState(() {
        for (final level in filling.levels) {
          _toggled[level.levelId] = !allOpen;
        }
      }),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.bleuArdoise,
        textStyle: AppTypography.resultsBannerControl,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        minimumSize: Size(0, pointerTarget(context, AppDimensions.rdRowEye)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(allOpen ? l10n.rdCollapseAll : l10n.rdExpandAll),
    );
    final dots = Wrap(
      spacing: AppDimensions.rdFriseGap,
      children: [
        for (final (state, count) in [
          (ResultsFillState.ready, filling.ready),
          (ResultsFillState.almost, filling.almost),
          (ResultsFillState.late, filling.late),
        ])
          ResultsFillDot(
            color: ResultsFillLook.of(l10n, state).color,
            text: l10n.rdStateCount(
              ResultsFillLook.of(l10n, state).label,
              count,
            ),
            style: muted,
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= AppBreakpoints.resultsFiltersRowMin;
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.xs / 2,
            bottom: wide ? 0 : AppSpacing.sm,
          ),
          child: wide
              ? Row(
                  children: [
                    title,
                    const SizedBox(width: AppDimensions.rdFriseGap),
                    Expanded(child: dots),
                    toggle,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: title),
                        toggle,
                      ],
                    ),
                    dots,
                  ],
                ),
        );
      },
    );
  }
}
