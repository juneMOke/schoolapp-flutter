import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/dashboard_todo.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/todo_line.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « À traiter » : ce qui attend, une ligne par geste.
class TodoCard extends StatelessWidget {
  /// Agents nommés sous une ligne avant « et {n} autres ».
  static const int _named = 2;

  final HrPresenceTodayState today;

  /// Le registre d'un jour ; `null` : celui d'aujourd'hui.
  final ValueChanged<String?> onRegister;

  /// La fenêtre du premier agent, dans l'ordre donné.
  final ValueChanged<List<String>> onAgents;

  const TodoCard({
    super.key,
    required this.today,
    required this.onRegister,
    required this.onAgents,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overview = today.overview;
    final lines = DashboardTodo.lines(
      board: today.expectedBoard,
      todo: overview?.todo ?? HrAttendanceTodo.none,
    );
    // « Rien en attente » ne se dit qu'après avoir tout lu.
    final complete = overview != null && today.board != null;
    return DashCard(
      icon: Icons.checklist_rtl_rounded,
      tone: AppColors.presenceMarkAbsent,
      toneSoft: AppColors.presenceMarkAbsentSoft,
      title: l10n.hrPresDashTodo,
      subtitle: lines.isEmpty && complete
          ? l10n.hrPresDashTodoNone
          : l10n.hrPresDashTodoHint,
      trailing: lines.isEmpty ? null : _Badge(count: lines.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines) _line(context, l10n, line),
          if (!complete &&
              (today.overviewFailure != null || today.boardFailure != null))
            _note(l10n.hrPresDashTodoPartial)
          else if (lines.isEmpty && complete)
            _note(l10n.hrPresDashTodoDone),
        ],
      ),
    );
  }

  static Widget _note(String text) => Text(
    text,
    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
  );

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    DashboardTodoLine line,
  ) => switch (line) {
    WaitingThisMorning(:final count) => TodoLine(
      icon: Icons.back_hand_outlined,
      tone: AppColors.presenceMarkNoneInk,
      toneSoft: AppColors.presenceMarkNoneSoft,
      title: l10n.hrPresDashTodoWaiting(count),
      detail: l10n.hrPresDashTodoOpenRegister,
      onTap: () => onRegister(null),
    ),
    UnjustifiedThisMonth(:final count, :final agents) => TodoLine(
      icon: Icons.highlight_off_rounded,
      tone: AppColors.presenceMarkAbsentInk,
      toneSoft: AppColors.presenceMarkAbsentSoft,
      title: l10n.hrPresDashTodoUnjustified(count),
      detail: _names(l10n, agents),
      onTap: () => onAgents(agents),
    ),
    FrequentlyLate(:final agents) => TodoLine(
      icon: Icons.schedule_rounded,
      tone: AppColors.presenceMarkLateInk,
      toneSoft: AppColors.presenceMarkLateSoft,
      title: l10n.hrPresDashTodoLate(agents.length),
      detail: _names(l10n, agents),
      onTap: () => onAgents(agents),
    ),
    UnscoredBefore(:final count, :final firstDay) => TodoLine(
      icon: Icons.event_busy_outlined,
      tone: AppColors.presenceMarkNoneInk,
      toneSoft: AppColors.presenceMarkNoneSoft,
      title: l10n.hrPresDashTodoUnscored(count),
      detail: firstDay == null
          ? null
          : l10n.hrPresDashTodoFirstHole(
              HrPresenceDashLabels.fullDay(
                firstDay,
                MaterialLocalizations.of(context),
              ),
            ),
      onTap: () => onRegister(firstDay),
    ),
    RepeatedlyAbsent(:final agent, :final count) => TodoLine(
      icon: Icons.warning_amber_rounded,
      tone: AppColors.presenceMarkAbsentInk,
      toneSoft: AppColors.presenceMarkAbsentSoft,
      title: l10n.hrPresDashTodoRepeated(_name(l10n, agent)),
      detail: l10n.hrPresDashTodoRepeatedHint(count),
      onTap: () => onAgents([agent]),
    ),
  };

  String _name(AppLocalizations l10n, String id) =>
      today.members[id]?.displayName ?? l10n.hrPresDashUnknownAgent;

  String _names(AppLocalizations l10n, List<String> agents) {
    final names = [
      for (final id in agents.take(_named)) _name(l10n, id),
    ].join(', ');
    final others = agents.length - _named;
    return others > 0 ? l10n.hrPresDashNamesMore(names, others) : names;
  }
}

class _Badge extends StatelessWidget {
  final int count;

  const _Badge({required this.count});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: const BoxDecoration(
      color: AppColors.presenceMarkAbsent,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      '$count',
      style: AppTypography.labelMedium.copyWith(
        color: AppColors.surfaceRaised,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
