import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/banner/fin_fees_banner.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/banner/fin_fees_banner_actions.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/banner/fin_fees_markers.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/banner/fin_fees_selectors.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fin_fees_class_view.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_dialog.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_notice.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/grid/fin_fees_grid_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes que la page confie au contenu ; `null` : interdit (droits).
class FinFeesGestures {
  final VoidCallback? create;
  final void Function(String cycleId)? createForCycle;
  final void Function(FeeItem item, String levelId)? edit;
  final VoidCallback? print;

  const FinFeesGestures({
    this.create,
    this.createForCycle,
    this.edit,
    this.print,
  });
}

/// Le barème lu : bandeau, message d'enregistrement, puis la vue choisie
/// (le contenu monte en apparaissant pendant que le curseur glisse, M1).
class FinFeesContent extends StatelessWidget {
  final FinFeesState state;
  final bool online;
  final FinFeesGestures gestures;
  final FeeEditorResult? notice;
  final int noticeSeq;

  const FinFeesContent({
    super.key,
    required this.state,
    required this.online,
    required this.gestures,
    required this.notice,
    required this.noticeSeq,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FinFeesCubit>();
    final data = state.data!;
    final today = cubit.today;
    final levelId = state.levelId;
    final grid = state.view == FinFeesView.grid;
    final fees = levelId == null
        ? const <ClassFee>[]
        : FeeScheduleRules.classFees(data.items, levelId);
    final edit = gestures.edit;
    void find(String id, int? rank) => cubit.highlight(id, rank: rank);
    final notice = this.notice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinFeesBanner(
          yearName: data.year.name,
          view: state.view,
          onView: cubit.setView,
          controls: grid
              ? Text(
                  l10n.finFeesGridIntro,
                  style: AppTypography.finance.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                )
              : FinFeesSelectors(
                  data: data,
                  cycleId: state.cycleId,
                  levelId: levelId,
                  onCycle: cubit.selectCycle,
                  onLevel: cubit.selectLevel,
                ),
          actions: FinFeesBannerActions(
            view: state.view,
            online: online,
            onCreate: gestures.create,
            onPrint: gestures.print,
          ),
          markers: grid
              ? null
              : FinFeesMarkers(
                  fees: fees,
                  yearStart: data.year.startDate,
                  today: today,
                  countKey: noticeSeq,
                  onFind: find,
                ),
        ),
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.lg),
          FinFeesNotice(key: ValueKey(noticeSeq), result: notice),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        EteeloEntrance(
          key: ValueKey(
            grid
                ? (state.view, null, null)
                : (state.view, state.cycleId, levelId),
          ),
          index: 0,
          duration: AppMotion.tabContent,
          offsetY: AppDimensions.finFeesNoticeRise,
          curve: AppMotion.glide,
          child: grid
              ? FinFeesGridView(
                  data: data,
                  highlight: state.highlight,
                  online: online,
                  onLevel: cubit.openLevel,
                  onCreateForCycle: gestures.createForCycle,
                  onCell: edit,
                )
              : FinFeesClassView(
                  data: data,
                  state: state,
                  today: today,
                  online: online,
                  onCreate: gestures.create,
                  onEdit: edit == null || levelId == null
                      ? null
                      : (id) {
                          final item = data.item(id);
                          if (item != null) edit(item, levelId);
                        },
                  onToggle: cubit.toggleCollapsed,
                  onFilter: cubit.setFilter,
                  onFind: find,
                  onLevel: cubit.selectLevel,
                ),
        ),
      ],
    );
  }
}
