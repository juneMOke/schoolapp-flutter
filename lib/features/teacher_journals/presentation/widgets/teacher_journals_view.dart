import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/reminder_popin.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/replies_panel.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/journal_day_pill.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_journals_hero.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_journals_table.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_parts.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_preview_popin.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_rows.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la semaine, puis ce que montre la tuile choisie.
class TeacherJournalsView extends StatefulWidget {
  final TeacherJournalsState state;
  final TeacherJournalsCubit cubit;
  final bool online;

  const TeacherJournalsView({
    super.key,
    required this.state,
    required this.cubit,
    required this.online,
  });

  @override
  State<TeacherJournalsView> createState() => _TeacherJournalsViewState();
}

class _TeacherJournalsViewState extends State<TeacherJournalsView> {
  late final _search = TextEditingController(text: widget.state.search);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _preview(List<TeacherJournal> teachers, int index) => unawaited(
    showKubaPopin<void>(
      context,
      TeacherPreviewPopin(teachers: teachers, index: index, onOpen: _open),
    ),
  );

  void _open(TeacherJournal teacher, [DateTime? day]) =>
      widget.cubit.openTeacher(teacher.teacherId, day: day);

  void _remind(List<TeacherJournal> teachers) =>
      unawaited(showReminderPopin(context, widget.cubit, teachers));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      TeacherJournalsHero(state: widget.state, cubit: widget.cubit),
      switch (widget.state.load) {
        JournalsLoad.loading => const ProgrammesSkeleton(),
        JournalsLoad.failure => ProgrammesResultsErrorState(
          failure: widget.state.failure,
          onRetry: () => unawaited(widget.cubit.load()),
        ),
        JournalsLoad.ready => _ready(context),
      },
    ],
  );

  Widget _ready(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    if (state.week?.teachers.isEmpty ?? true) {
      return EteeloEmptyResult(
        label: l10n.tjnEmptyTitle,
        description: l10n.tjnEmptyHint,
        medallionIcon: Icons.menu_book_outlined,
        fullWidthCard: true,
      );
    }
    return EtStepSwitcher(
      stepKey: (state.view, state.monday),
      forward: true,
      child: switch (state.view) {
        JournalsView.all => _panel(
          l10n,
          Icons.people_outline_rounded,
          l10n.tjnAllTitle,
          l10n.tjnAllHint,
          _all(l10n, state.teachers),
        ),
        JournalsView.toRemind => _panel(
          l10n,
          Icons.notifications_none_rounded,
          l10n.tjnToRemind,
          l10n.tjnToRemindHint,
          _toRemind(l10n, state.toRemind),
          action: _remindAll(l10n, state.toRemind),
        ),
        JournalsView.toSign => _panel(
          l10n,
          Icons.approval_outlined,
          l10n.tjnToSignTitle,
          l10n.tjnToSignHint,
          _toSign(l10n, state.toSign),
        ),
        JournalsView.replies => switch (state.repliesLoad) {
          JournalsLoad.loading => const ProgrammesSkeleton(),
          JournalsLoad.failure => ProgrammesResultsErrorState(
            failure: state.repliesFailure,
            onRetry: () => unawaited(widget.cubit.load()),
          ),
          JournalsLoad.ready => _panel(
            l10n,
            Icons.chat_bubble_outline_rounded,
            l10n.tjnRepliesTitle,
            l10n.tjnRepliesHint,
            state.replies.isEmpty
                ? ProgrammeEmptyLine(l10n.tjnNoReply)
                : RepliesPanel(
                    replies: state.replies,
                    cubit: widget.cubit,
                    online: widget.online,
                  ),
            searchable: false,
          ),
        },
      },
    );
  }

  Widget _all(AppLocalizations l10n, List<TeacherJournal> teachers) =>
      teachers.isEmpty
      ? _none(l10n.tjnNoMatch)
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            TeacherJournalsTable(
              teachers: teachers,
              onPreview: (i) => _preview(teachers, i),
              onOpen: _open,
            ),
            const JournalDayLegend(),
          ],
        );

  /// Tous d'un coup ; un seul se relance sur sa ligne.
  Widget? _remindAll(AppLocalizations l10n, List<TeacherJournal> teachers) {
    final waiting = [
      for (final t in teachers)
        if (!t.remindedToday) t,
    ];
    return waiting.length < 2
        ? null
        : KubaButton(
            label: l10n.tjnRemindAll(waiting.length),
            icon: Icons.notifications_none_rounded,
            tone: KubaButtonTone.secondary,
            squared: true,
            onPressed: widget.online ? () => _remind(waiting) : null,
          );
  }

  Widget _toRemind(AppLocalizations l10n, List<TeacherJournal> teachers) {
    if (teachers.isEmpty) return _none(l10n.tjnNoneToRemind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        TeacherRows(
          count: teachers.length,
          onOpen: (i) => _preview(teachers, i),
          lead: (context, i) => TeacherLead(teachers[i]),
          detail: (context, i) => MissingSessions(
            teachers[i].missing,
            onOpen: (session) => _open(teachers[i], session.date),
          ),
          action: (context, i) => teachers[i].remindedToday
              ? EteeloTonePill(
                  icon: Icons.check_rounded,
                  label: l10n.tjnRemindedToday,
                  ink: AppColors.warningInk,
                  soft: AppColors.crsTodoSoft,
                )
              : KubaButton(
                  label: l10n.tjnRemind,
                  icon: Icons.notifications_none_rounded,
                  tone: KubaButtonTone.secondary,
                  squared: true,
                  dense: true,
                  onPressed: widget.online
                      ? () => _remind([teachers[i]])
                      : null,
                ),
        ),
      ],
    );
  }

  Widget _toSign(
    AppLocalizations l10n,
    List<(TeacherJournal, TeacherJournalDay)> days,
  ) {
    if (days.isEmpty) return _none(l10n.tjnNoneToSign);
    final teachers = [for (final (teacher, _) in days) teacher];
    return TeacherRows(
      count: days.length,
      onOpen: (i) => _open(teachers[i], days[i].$2.date),
      action: (context, i) => KubaButton(
        label: l10n.tjnReadAndSign,
        icon: Icons.visibility_outlined,
        tone: KubaButtonTone.secondary,
        squared: true,
        dense: true,
        onPressed: () => _open(teachers[i], days[i].$2.date),
      ),
      lead: (context, i) => TeacherLead(teachers[i]),
      detail: (context, i) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            TeacherJournalLabels.day(context, days[i].$2.date),
            style: AppTypography.titleSmall,
          ),
          Text(
            l10n.tjnFilledCount(days[i].$2.filled),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    );
  }

  /// Une recherche sans résultat ne veut pas dire que tout est en règle.
  Widget _none(String text) => ProgrammeEmptyLine(
    widget.state.search.trim().isEmpty
        ? text
        : AppLocalizations.of(context)!.tjnNoMatch,
  );

  Widget _panel(
    AppLocalizations l10n,
    IconData icon,
    String title,
    String hint,
    Widget child, {
    bool searchable = true,
    Widget? action,
  }) => ResultsPanel(
    action: action,
    icon: icon,
    tone: AppColors.bleuArdoise,
    toneSoft: AppColors.bleuArdoiseSoft,
    title: title,
    subtitle: hint,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (searchable)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.tjnSearch,
              ),
              child: EteeloSearchField(
                controller: _search,
                hint: l10n.tjnSearch,
                clearLabel: l10n.tjnSearchClear,
                onChanged: widget.cubit.search,
              ),
            ),
          ),
        child,
      ],
    ),
  );
}
