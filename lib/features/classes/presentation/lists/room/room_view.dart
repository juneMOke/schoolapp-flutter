import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_parts.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/class_lists_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/roster_page_size.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/roster_table.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/room_toolbar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe ouverte : son bandeau ([banner]), sa barre collée, son tableau.
class RoomView extends StatelessWidget {
  final BoardClass classroom;
  final ListsEnv env;
  final RosterQuery query;
  final RosterFocus? focus;
  final Widget banner;
  final ValueChanged<RosterQuery> onQuery;
  final ValueChanged<RosterSort> onSort;
  final ValueChanged<BoardStudent> onStudent;
  final VoidCallback onDownload;

  const RoomView({
    super.key,
    required this.classroom,
    required this.env,
    required this.query,
    required this.focus,
    required this.banner,
    required this.onQuery,
    required this.onSort,
    required this.onStudent,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final roster = ClassRoster.of(classroom, query, withPhone: env.personal);
    final toolbar = RoomToolbar(
      query: query,
      roster: roster,
      hasSuspended: classroom.suspended.isNotEmpty,
      onQuery: onQuery,
      onDownload: classroom.students.isEmpty ? null : onDownload,
    );
    final results = _results(context, roster);
    // Collée, la barre mangerait un écran bas ou étroit.
    final sticks =
        !ListsEnv.isNarrow(context) &&
        MediaQuery.sizeOf(context).height >=
            AppDimensions.clsListStickyMinHeight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        banner,
        if (sticks)
          ResultsStickyFrame(
            sticky: toolbar,
            builder: (context, slot) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [slot, results],
            ),
          )
        else ...[
          toolbar,
          results,
        ],
      ],
    );
  }

  Widget _results(BuildContext context, ClassRoster roster) {
    final l10n = AppLocalizations.of(context)!;
    if (roster.matching.isEmpty) {
      final text = query.text.trim();
      final empty = roster.total == 0;
      return EteeloEmptyResult(
        label: empty
            ? l10n.clsListClassEmpty
            : text.isEmpty
            ? l10n.clsListNoneFilter
            : l10n.clsListNoneInClass(text),
        medallionIcon: empty ? Icons.groups_outlined : Icons.search_rounded,
        fullWidthCard: true,
        minHeight: 0,
        primaryAction: empty
            ? null
            : KubaButton(
                label: l10n.clsListClearFilters,
                icon: Icons.close,
                tone: KubaButtonTone.outline,
                onPressed: () =>
                    onQuery(query.copyWith(text: '', gender: RosterGender.all)),
              ),
      );
    }
    return ListsCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          RosterTable(
            rows: roster.rows,
            query: query,
            env: env,
            focus: focus,
            onOpen: onStudent,
            onSort: onSort,
            replayKey: (classroom.id, roster.page),
          ),
          _footer(l10n, roster),
        ],
      ),
    );
  }

  Widget _footer(AppLocalizations l10n, ClassRoster roster) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.lg,
    runSpacing: AppSpacing.sm,
    children: [
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          Text(
            l10n.clsListRange(
              roster.firstShown,
              roster.lastShown,
              roster.matching.length,
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          RosterPageSize(
            value: query.pageSize,
            onChanged: (size) => onQuery(query.copyWith(pageSize: size)),
          ),
        ],
      ),
      if (roster.pageCount > 1)
        EteeloPageNumbers(
          currentPage: roster.page + 1,
          totalPages: roster.pageCount,
          onPageSelected: (page) => onQuery(query.copyWith(page: page - 1)),
        ),
    ],
  );
}
