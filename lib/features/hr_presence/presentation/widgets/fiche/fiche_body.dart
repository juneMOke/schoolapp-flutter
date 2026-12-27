import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_tablet_note.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_list_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_tiles.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_watch.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/states/hr_presence_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page : le bandeau reste, le reste suit l'état de la lecture.
class FicheBody extends StatelessWidget {
  final HrPresenceProfilesState state;

  const FicheBody({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceProfilesCubit>();
    // Le seuil se lit sur la fenêtre, comme la maquette.
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.hrPresFileNarrowMax;
    return DashboardMotionScope(
      motion: DashboardMotion.v21,
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            FicheBanner(state: state, width: box.maxWidth),
            ...switch (state.status) {
              HrPresenceProfilesStatus.loading => [
                EteeloListSkeleton(
                  rowCount: 7,
                  semanticsLabel: l10n.hrPresenceProfilesLoading,
                ),
              ],
              HrPresenceProfilesStatus.failure => [
                HrPresenceResultsErrorState(
                  failure: state.failure,
                  onRetry: () => unawaited(cubit.retry()),
                ),
              ],
              HrPresenceProfilesStatus.ready => _ready(context, l10n, narrow),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _ready(
    BuildContext context,
    AppLocalizations l10n,
    bool narrow,
  ) {
    final data = state.data;
    if (state.yearly && data?.schoolYear == null) {
      return [
        EteeloEmptyResult(
          label: l10n.hrPresenceNoYearTitle,
          description: l10n.hrPresenceNoYearMessage,
          medallionIcon: Icons.event_busy_outlined,
          fullWidthCard: true,
          minHeight: 0,
        ),
      ];
    }
    final figures = state.staff.isNotEmpty && !state.isHoliday;
    final watched = figures ? state.watched : const <HrAttendanceProfileRow>[];
    return [
      if (data?.source == HrPresenceSource.tablet) const HrPresenceTabletNote(),
      if (figures) FicheTiles(state: state, narrow: narrow),
      if (watched.isNotEmpty)
        FicheWatch(
          rows: watched,
          onOpen: context.read<HrPresenceProfilesCubit>().openAgent,
        ),
      FicheListCard(state: state, narrow: narrow),
    ];
  }
}
