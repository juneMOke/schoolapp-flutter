import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/classes/presentation/common/class_table_tone.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_row_scope.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_age.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_parts.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/class_lists_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/roster_cells.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/roster_glow.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les élèves de la page : un tableau, ou des lignes empilées quand ses
/// colonnes ne tiennent plus. Toute la ligne ouvre la fiche.
class RosterTable extends StatelessWidget {
  final List<RosterRow> rows;
  final RosterQuery query;
  final ListsEnv env;
  final RosterFocus? focus;
  final ValueChanged<BoardStudent> onOpen;
  final ValueChanged<RosterSort> onSort;

  /// Une autre classe rejoue l'entrée des lignes.
  final Object replayKey;

  const RosterTable({
    super.key,
    required this.rows,
    required this.query,
    required this.env,
    required this.focus,
    required this.onOpen,
    required this.onSort,
    required this.replayKey,
  });

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.sm,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppDimensions.clsListTableMin
        ? _stacked(context)
        : _table(context),
  );

  Widget _row(
    int index,
    RosterRow row,
    List<double?> widths,
    List<Widget> cells,
  ) {
    final line = EteeloColumnTableRow(
      widths: widths,
      cells: cells,
      padding: _padding,
      onTap: () => onOpen(row.student),
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
    );
    final focus = this.focus;
    return ResultsCascade(
      key: ValueKey(row.student.id),
      index: index,
      stagger: AppMotion.listStagger,
      replayKey: replayKey,
      child: focus?.studentId == row.student.id
          ? RosterGlow(key: ObjectKey(focus), child: line)
          : line,
    );
  }

  Widget _eye(AppLocalizations l10n, BoardStudent student) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(
      tooltip: l10n.clsListSeeStudent(ListsText.student(student)),
      onPressed: () => onOpen(student),
      rowIsTarget: true,
    ),
  );

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final personal = env.personal;
    final widths = <double?>[
      null,
      AppDimensions.clsListGenderCol,
      if (personal) ...[AppDimensions.clsListBirthCol, null],
      AppDimensions.clsListStatusCol,
      AppDimensions.minTouchTarget,
    ];
    return EteeloColumnTable(
      minWidth: AppDimensions.clsListTableMin,
      widths: widths,
      tone: kClassTableTone,
      raised: true,
      headerPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      headers: [
        l10n.clsListColStudent,
        l10n.clsListColGender,
        if (personal) ...[l10n.clsListColBirth, l10n.clsListColGuardian],
        l10n.clsListColStatus,
        '',
      ],
      headerWidgets: {
        0: _sort(l10n, l10n.clsListColStudent, RosterSort.name),
        1: _sort(l10n, l10n.clsListColGender, RosterSort.gender),
        if (personal) 2: _sort(l10n, l10n.clsListColBirth, RosterSort.birth),
      },
      rowCount: rows.length,
      row: (context, i) {
        final student = rows[i].student;
        return _row(i, rows[i], widths, [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: RosterIdentity(row: rows[i], match: query.text),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GenderMark(student.gender),
          ),
          if (personal) ...[
            RosterPair.birth(l10n, student, env.today),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: RosterPair.guardian(l10n, student),
            ),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ListsPill.status(l10n, suspended: student.isSuspended),
          ),
          _eye(l10n, student),
        ]);
      },
    );
  }

  Widget _sort(AppLocalizations l10n, String label, RosterSort sort) {
    final active = query.sort == sort;
    final ink = kClassTableTone.headerInk;
    final text = Text(
      label.toUpperCase(),
      style: AppTypography.labelSmall.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
      ),
    );
    // L'en-tête est plein : la flèche prend son encre, pas celle des tableaux
    // clairs.
    return Semantics(
      button: true,
      value: active
          ? (query.descending ? l10n.clsListSortDown : l10n.clsListSortUp)
          : null,
      child: InkWell(
        onTap: () => onSort(sort),
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              Flexible(child: text),
              Icon(
                !active
                    ? Icons.unfold_more
                    : query.descending
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                size: AppDimensions.detailMiniIconSize,
                color: ink,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stacked(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed)
            EteeloColumnRowScope(
              zebra: null,
              child: _row(i, row, const [null], [_lines(l10n, row)]),
            ),
        ],
      ),
    );
  }

  Widget _lines(AppLocalizations l10n, RosterRow row) {
    final student = row.student;
    final age = StudentAge.at(student.birthDate, env.today);
    final facts = [
      if (env.personal) ...[
        if (student.birthDate case final birth?)
          [
            ListsText.day(birth),
            if (age != null) l10n.clsListAge(age),
          ].join(' · '),
        ?ListsText.phone(student.guardian),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Row(
          children: [
            Expanded(
              child: RosterIdentity(row: row, match: query.text),
            ),
            const SizedBox(width: AppSpacing.xs),
            GenderMark(student.gender),
          ],
        ),
        if (facts.isNotEmpty || student.isSuspended)
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final fact in facts)
                Text(
                  fact,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              if (student.isSuspended) ListsPill.status(l10n, suspended: true),
            ],
          ),
      ],
    );
  }
}
