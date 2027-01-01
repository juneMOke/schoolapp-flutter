import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/morning_board.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/morning_people.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Ce matin » : qui est arrivé, qui manque, au registre de la tablette.
class MorningCard extends StatelessWidget {
  final HrPresenceTodayState today;
  final VoidCallback onRegister;

  const MorningCard({super.key, required this.today, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final board = today.board;
    return DashCard(
      icon: Icons.wb_twilight_outlined,
      tone: HrPresenceDashLabels.late,
      toneSoft: AppColors.presenceMarkLateSoft,
      title: l10n.hrPresDashMorning,
      subtitle: board == null
          ? null
          : l10n.hrPresDashMorningHint(
              HrPresenceDashLabels.fullDay(
                board.day,
                MaterialLocalizations.of(context),
              ),
              board.schedule.start.wire,
              board.schedule.toleranceMinutes,
            ),
      trailing: OutlinedButton.icon(
        onPressed: onRegister,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.financeInk,
          side: const BorderSide(color: AppColors.finFeesIconBlueBorder),
          shape: const StadiumBorder(),
          minimumSize: const Size(0, AppDimensions.exportButtonHeight),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          textStyle: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: const Icon(Icons.checklist_rounded, size: AppSpacing.lg),
        label: Text(l10n.hrPresDashRegister),
      ),
      child: _content(l10n, board),
    );
  }

  Widget _content(AppLocalizations l10n, MorningBoard? board) {
    if (board == null) {
      return today.boardFailure == null
          ? const EteeloSkeletonBox(height: AppDimensions.hrPresDashDaysHeight)
          : _note(l10n.hrPresDashMorningFailed);
    }
    // Un samedi pointé se montre quand même : le registre l'accepte.
    if (!today.isClassDay && !board.anyMarked) {
      return _note(l10n.hrPresDashNoClassToday);
    }
    if (board.rows.isEmpty) return _note(l10n.hrPresDashNobodyToday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _figure(l10n, board),
        const SizedBox(height: AppSpacing.sm),
        _MorningBar(board: board),
        const SizedBox(height: AppSpacing.sm),
        DashLegend(
          entries: [
            (
              label: l10n.hrPresDashOnTime,
              color: HrPresenceDashLabels.onTime,
              count: board.count(PresenceStatus.present),
            ),
            (
              label: l10n.hrPresDashLate,
              color: HrPresenceDashLabels.late,
              count: board.count(PresenceStatus.late),
            ),
            (
              label: l10n.hrPresDashAbsents,
              color: HrPresenceDashLabels.absent,
              count: board.count(PresenceStatus.absent),
            ),
            (
              label: l10n.hrPresDashWaiting,
              color: HrPresenceDashLabels.waiting,
              count: board.count(PresenceStatus.none),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        MorningPeople(board: board, onRegister: onRegister),
      ],
    );
  }

  Widget _figure(AppLocalizations l10n, MorningBoard board) {
    final late = board.count(PresenceStatus.late);
    final muted = AppTypography.titleSmall.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w500,
    );
    return Semantics(
      label: [
        l10n.hrPresDashArrivedA11y(board.arrived, board.expected),
        if (late > 0) l10n.hrPresDashIncludingLate(late),
      ].join(', '),
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          EtCountUp(
            value: board.arrived,
            format: (value) => '${value.round()}',
            style: AppTypography.headlineLarge.copyWith(
              color: AppColors.financeInk,
              fontSize: AppDimensions.hrPresDashFigure,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.tight),
            child: Text(l10n.hrPresDashArrivedOf(board.expected), style: muted),
          ),
          if (late > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.tight),
              child: Text(
                l10n.hrPresDashIncludingLate(late),
                style: muted.copyWith(color: AppColors.presenceMarkLateInk),
              ),
            ),
        ],
      ),
    );
  }

  static Widget _note(String text) => Text(
    text,
    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
  );
}

/// À l'heure, en retard, absents, puis la piste des « pas encore pointés » :
/// se remplit de gauche à droite.
class _MorningBar extends StatelessWidget {
  final MorningBoard board;

  const _MorningBar({required this.board});

  @override
  Widget build(BuildContext context) {
    final parts = [
      (board.count(PresenceStatus.present), HrPresenceDashLabels.onTime),
      (board.count(PresenceStatus.late), HrPresenceDashLabels.late),
      (board.count(PresenceStatus.absent), HrPresenceDashLabels.absent),
    ];
    final marked = board.expected - board.count(PresenceStatus.none);
    return ExcludeSemantics(
      child: DashFill(
        builder: (progress) => ClipRRect(
          borderRadius: AppRadius.brPill,
          child: SizedBox(
            height: AppDimensions.hrPresDashMorningBar,
            child: ColoredBox(
              color: HrPresenceDashLabels.waiting,
              child: marked == 0
                  ? const SizedBox.expand()
                  : FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: marked / board.expected * progress,
                      child: Row(
                        children: [
                          for (final (count, color) in parts)
                            if (count > 0)
                              Expanded(
                                flex: count,
                                child: ColoredBox(
                                  color: color,
                                  child: const SizedBox.expand(),
                                ),
                              ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
