import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_dialogs.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/detail/chapters_table.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/detail/programme_hero.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/order/order_panel.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/order_history_popin.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/programme_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page d'un programme : ses chapitres, ou leur nouvel ordre.
class ProgrammeView extends StatelessWidget {
  final SchoolProgrammesState state;
  final SchoolProgrammesCubit cubit;
  final bool online;
  final VoidCallback onBack;

  const ProgrammeView({
    super.key,
    required this.state,
    required this.cubit,
    required this.online,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final programme = state.detail;
    if (programme == null || state.detailLoad != ProgrammesLoad.ready) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          CoursHero(
            back: (l10n.opgTitle, onBack),
            eyebrow: state.overview.level?.name ?? l10n.opgEyebrow,
            title:
                state.overview.programmes
                    .where((p) => p.id == state.programmeId)
                    .firstOrNull
                    ?.subject ??
                l10n.opgColProgramme,
          ),
          state.detailLoad == ProgrammesLoad.failure
              ? ProgrammesResultsErrorState(
                  failure: state.detailFailure,
                  onRetry: () => unawaited(cubit.load()),
                )
              : const ProgrammesSkeleton(),
        ],
      );
    }
    void add() => unawaited(ProgrammeDialogs.form(context, cubit, programme));
    void open(ProgrammeChapter chapter) => unawaited(
      ProgrammeDialogs.chapter(
        context,
        cubit,
        programme,
        chapter,
        online: online,
      ),
    );
    final ordering = state.ordering && programme.canReorder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ProgrammeHero(
          programme: programme,
          ordering: ordering,
          onBack: onBack,
          onAdd: online ? add : null,
          onOrder: online ? () => cubit.order(on: true) : null,
          onHistory: () => unawaited(
            showKubaPopin<void>(
              context,
              OrderHistoryPopin(
                programme: programme,
                read: () => cubit.changes(programme.id),
              ),
            ),
          ),
          onChapter: open,
        ),
        if (ordering)
          OrderPanel(
            key: ValueKey((programme.id, programme.revision)),
            programme: programme,
            online: online,
            save: (order, message) async => GestureResult.of(
              await cubit.saveOrder(
                programme,
                chapters: [
                  for (final s in order.slots)
                    (id: s.chapterId, periodId: s.periodId),
                ],
                message: message,
              ),
            ),
            onSaved: (saved, moved) => cubit.apply(saved, touched: moved),
            onOutdated: () => ProgrammeDialogs.outdated(context, cubit),
            onCancel: () => cubit.order(on: false),
          )
        else if (programme.chapters.isEmpty)
          EteeloEmptyResult(
            label: l10n.opgNoChapterTitle,
            description: l10n.opgNoChapterHint(
              ProgrammeLabels.classes(l10n, programme.classes),
            ),
            medallionIcon: Icons.layers_outlined,
            fullWidthCard: true,
            primaryAction: KubaButton(
              label: l10n.opgAddChapter,
              icon: Icons.add_rounded,
              onPressed: online ? add : null,
            ),
          )
        else
          ResultsPanel(
            icon: Icons.layers_outlined,
            tone: AppColors.bleuArdoise,
            toneSoft: AppColors.bleuArdoiseSoft,
            title: l10n.opgChaptersTitle,
            subtitle: programme.chapters.every((c) => c.started)
                ? l10n.opgAllStarted
                : l10n.opgChaptersHint,
            child: ChaptersTable(
              programme: programme,
              flash: state.flash,
              onOpen: open,
            ),
          ),
      ],
    );
  }
}
