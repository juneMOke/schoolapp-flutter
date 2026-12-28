import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/level_movements_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/level_gestures.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/widgets/show_suspended_toggle.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre d'un niveau réparti : chercher, montrer les désactivés, revoir les
/// mouvements, rééquilibrer.
class LevelToolbar extends StatelessWidget {
  final BoardLevel level;
  final LevelGestures gestures;
  final String query;
  final ValueChanged<String> onQuery;
  final bool showSuspended;
  final ValueChanged<bool> onShowSuspended;
  final bool busy;

  /// Faux pour un enseignant : il cherche, sans rien déplacer.
  final bool complete;

  const LevelToolbar({
    super.key,
    required this.level,
    required this.gestures,
    required this.query,
    required this.onQuery,
    required this.showSuspended,
    required this.onShowSuspended,
    required this.busy,
    this.complete = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final search = DebouncedSearchField(
      query: query,
      label: l10n.clsRepSearch,
      hint: l10n.clsRepSearch,
      hideLabel: true,
      clearLabel: l10n.clsRepSearchClear,
      onChanged: onQuery,
    );
    final suspended = level.suspendedCount;
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: narrow ? WrapAlignment.start : WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (suspended > 0)
          ShowSuspendedToggle(
            value: showSuspended,
            count: suspended,
            onChanged: onShowSuspended,
          ),
        if (complete)
          BlocBuilder<LevelMovementsCubit, LevelMovementsState>(
            buildWhen: (a, b) => a.movements?.length != b.movements?.length,
            builder: (context, state) => KubaButton(
              label: l10n.clsRepHistoryButton(state.movements?.length ?? 0),
              icon: Icons.history_rounded,
              tone: KubaButtonTone.outline,
              height: AppDimensions.minTouchTarget,
              onPressed: () => unawaited(gestures.history()),
            ),
          ),
        if (complete && level.classes.length > 1)
          KubaButton(
            label: l10n.clsRepRebalance,
            icon: Icons.sync_rounded,
            tone: level.gap > 1
                ? KubaButtonTone.primary
                : KubaButtonTone.outline,
            height: AppDimensions.minTouchTarget,
            onPressed: busy ? null : () => unawaited(gestures.rebalance()),
          ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
        boxShadow: AppElevation.shadowCard,
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [search, actions],
            )
          : Row(
              spacing: AppSpacing.md,
              children: [
                SizedBox(width: AppDimensions.clsRepSearchWidth, child: search),
                Expanded(child: actions),
              ],
            ),
    );
  }
}
