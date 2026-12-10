import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/tabs/palmares_fetch_view.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_podium.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Meilleurs élèves (P13, sous `academics.stats.read`) : les 10
/// premiers du périmètre (du niveau si une classe est choisie), puis les 5
/// premiers de chaque cycle et les 3 premiers de chaque niveau quand le
/// serveur les envoie. Impression PE.
class PalmaresLeadersTab extends StatefulWidget {
  final String academicYearId;
  final PalmaresProclamation proclamation;

  const PalmaresLeadersTab({
    super.key,
    required this.academicYearId,
    required this.proclamation,
  });

  @override
  State<PalmaresLeadersTab> createState() => _PalmaresLeadersTabState();
}

class _PalmaresLeadersTabState extends State<PalmaresLeadersTab> {
  PalmaresScopeQuery get _query => (
    academicYearId: widget.academicYearId,
    question: widget.proclamation.entete.base.question,
  );

  @override
  void initState() {
    super.initState();
    unawaited(context.read<PalmaresLeadersCubit>().ensure(_query));
  }

  @override
  void didUpdateWidget(PalmaresLeadersTab old) {
    super.didUpdateWidget(old);
    unawaited(context.read<PalmaresLeadersCubit>().ensure(_query));
  }

  void _print(AppLocalizations l10n, PalmaresLeaders leaders) {
    final query = _query;
    unawaited(
      context.read<PalmaresPrintCubit>().print(
        l10n.rplLeadersDocumentTitle(leaders.entete.base.scopeLibelle),
        () => GetIt.instance<PalmaresRepository>().leadersPdf(
          query.academicYearId,
          query.question,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<
      PalmaresLeadersCubit,
      PalmaresFetchState<PalmaresScopeQuery, PalmaresLeaders>
    >(
      builder: (context, state) => PalmaresFetchView<PalmaresLeaders>(
        status: state.status,
        value: state.value,
        failure: state.failure,
        onRetry: context.read<PalmaresLeadersCubit>().retry,
        builder: (leaders) {
          final seuil = leaders.entete.base.seuil;
          final ranking = leaders.entete.classementSur;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Panel(
                title: l10n.rplLeadersTitle,
                subtitle: l10n.rplLeadersSubtitle(
                  ranking?.libelle ?? leaders.entete.base.scopeLibelle,
                  leaders.entete.base.cibleLibelle,
                ),
                trailing: BlocBuilder<PalmaresPrintCubit, PalmaresPrintState>(
                  buildWhen: (p, c) => p.busy != c.busy,
                  builder: (context, print) => OutlinedButton.icon(
                    onPressed: print.busy ? null : () => _print(l10n, leaders),
                    icon: const Icon(Icons.print_outlined),
                    label: Text(l10n.rplBlockPrint),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.bleuProfond,
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                      side: const BorderSide(color: AppColors.rtbOutlineButton),
                      textStyle: AppTextStyles.action,
                    ),
                  ),
                ),
                child: ResultsPodium(
                  students: [
                    for (final s in leaders.principale) palmaresStudentOf(s),
                  ],
                  showClass: true,
                  seuil: seuil,
                ),
              ),
              for (final group in leaders.parCycle) ...[
                const SizedBox(height: AppDimensions.spacingL),
                _group(
                  l10n.rplLeadersCycle(group.libelle),
                  l10n.rplLeadersTopFive,
                  group,
                  seuil,
                ),
              ],
              for (final group in leaders.parNiveau) ...[
                const SizedBox(height: AppDimensions.spacingL),
                _group(group.libelle, l10n.rplLeadersTopThree, group, seuil),
              ],
            ],
          );
        },
      ),
    );
  }

  static Widget _group(
    String title,
    String subtitle,
    PalmaresLeaderGroup group,
    int seuil,
  ) => _Panel(
    title: title,
    subtitle: subtitle,
    child: ResultsPodium(
      students: [for (final s in group.eleves) palmaresStudentOf(s)],
      showClass: true,
      seuil: seuil,
    ),
  );
}

class _Panel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget child;

  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: ResultsPanel.decoration(),
    padding: const EdgeInsets.all(AppDimensions.spacingL),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppDimensions.spacingM,
          runSpacing: AppDimensions.spacingS,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: AppDimensions.spacingM),
        child,
      ],
    ),
  );
}
