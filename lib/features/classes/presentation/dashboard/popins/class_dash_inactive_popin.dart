import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_student_tile.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_chip.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/widgets/suspension_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Tous les élèves inactifs, filtrés par motif. Toucher un élève rend sa
/// classe, que la page ouvre.
class ClassDashInactivePopin extends StatefulWidget {
  final ClassDashFigures figures;

  const ClassDashInactivePopin({super.key, required this.figures});

  static Future<ClassDashRow?> show(
    BuildContext context,
    ClassDashFigures figures,
  ) => showKubaPopin<ClassDashRow>(
    context,
    ClassDashInactivePopin(figures: figures),
  );

  @override
  State<ClassDashInactivePopin> createState() => _ClassDashInactivePopinState();
}

class _ClassDashInactivePopinState extends State<ClassDashInactivePopin> {
  bool _filtered = false;

  /// `null` avec [_filtered] : ceux dont le motif n'est pas connu.
  SuspensionReason? _reason;

  late final Map<BoardStudent, ClassDashRow> _rows = {
    for (final row in widget.figures.rows)
      for (final student in row.classroom.suspended) student: row,
  };

  int _count(SuspensionReason? reason) =>
      _rows.keys.where((s) => s.suspension?.reason == reason).length;

  void _pick(bool filtered, SuspensionReason? reason) => setState(() {
    _filtered = filtered;
    _reason = reason;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = classDashNarrow(context);
    return KubaPopin(
      overtitle: l10n.clsDashInactiveTitle.toUpperCase(),
      title: l10n.clsDashInactiveCountTitle(_rows.length),
      width: AppDimensions.clsDashInactivePopin,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Wrap(
            spacing: AppSpacing.tight,
            runSpacing: AppSpacing.tight,
            children: [
              _ReasonChip(
                label: l10n.clsDashReasonChip(l10n.clsDashAll, _rows.length),
                selected: !_filtered,
                onTap: () => _pick(false, null),
              ),
              for (final reason in [...SuspensionReason.values, null])
                if (_count(reason) case final n when n > 0)
                  _ReasonChip(
                    label: l10n.clsDashReasonChip(
                      reason?.label(l10n) ?? l10n.clsDashReasonUnknown,
                      n,
                    ),
                    selected: _filtered && _reason == reason,
                    onTap: () => _pick(true, reason),
                  ),
            ],
          ),
          ClassDashStudentList(
            key: ValueKey((_filtered, _reason)),
            maxHeight: AppDimensions.clsDashInactiveListMax,
            students: [
              for (final s in _rows.keys)
                if (!_filtered || s.suspension?.reason == _reason) s,
            ],
            emptyLabel: l10n.clsDashNoStudentMatch,
            tile: (student) => _tile(student, narrow),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.clsDashClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _tile(BoardStudent student, bool narrow) {
    final row = _rows[student]!;
    final where = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        ClassDashCycleChip(row: row, short: true),
        Flexible(
          child: Text(
            row.classroom.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.financeBodyInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    const chevron = Icon(
      Icons.chevron_right,
      size: AppDimensions.detailMiniIconSize,
      color: AppColors.textMutedAa,
    );
    return ClassDashStudentTile(
      student: student,
      onTap: () => Navigator.of(context).pop(row),
      below: narrow ? where : null,
      trailing: narrow
          ? chevron
          : ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.clsDashWhereMax,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [
                  Flexible(child: where),
                  chevron,
                ],
              ),
            ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ReasonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    child: Material(
      color: selected
          ? AppColors.clsDashHumanitesSoft
          : AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brPill,
        side: BorderSide(
          color: selected ? AppColors.clsDashHumanites : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppSpacing.xxl),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.warningInk : AppColors.financeInk,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
