import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_leaders_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_student_row.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_podium.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les meilleurs élèves de l'école sur une période close : les dix premiers
/// de l'école, les cinq de chaque cycle, les trois de chaque niveau — et le
/// PDF numéroté (pièce PE), composé par le serveur.
class ResultsSchoolLeadersView extends StatelessWidget {
  const ResultsSchoolLeadersView({super.key});

  Future<void> _onDocument(
    BuildContext context,
    SchoolLeadersState state,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.documentFailure;
    if (failure != null) {
      AppSnackBar.showError(
        context,
        failure is TooManyRequestsFailure
            ? l10n.rtbLeadersPrintBusy
            : failure is UnauthorizedFailure
            ? l10n.rtbLeadersPrintForbidden
            : l10n.rtbLeadersPrintFailed,
      );
      return;
    }
    final document = state.document;
    if (document == null) return;
    await showEteeloDocumentViewer(
      context,
      title: l10n.rtbLeadersTitle,
      document: document,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<SchoolLeadersCubit, SchoolLeadersState>(
      listenWhen: (p, c) =>
          p.documentSerial != c.documentSerial ||
          (c.documentFailure != null && p.documentFailure != c.documentFailure),
      listener: (context, state) => unawaited(_onDocument(context, state)),
      child: BlocBuilder<SchoolLeadersCubit, SchoolLeadersState>(
        builder: (context, state) => switch (state.status) {
          SchoolLeadersStatus.idle ||
          SchoolLeadersStatus.loading => const EteeloListSkeleton(rowCount: 8),
          SchoolLeadersStatus.notClosed => EteeloEmptyResult(
            medallionIcon: Icons.lock_clock_outlined,
            label: l10n.rtbPalmaresNotClosedTitle,
            description: l10n.rtbPalmaresNotClosedMessage,
            fullWidthCard: true,
          ),
          SchoolLeadersStatus.failure => ResultsDashboardErrorState(
            failure: state.failure!,
            onRetry: context.read<SchoolLeadersCubit>().retry,
          ),
          SchoolLeadersStatus.ready => _ready(context, l10n, state),
        },
      ),
    );
  }

  Widget _ready(
    BuildContext context,
    AppLocalizations l10n,
    SchoolLeadersState state,
  ) {
    final leaders = state.leaders!;
    if (leaders.isEmpty) {
      return EteeloEmptyResult(
        medallionIcon: Icons.groups_outlined,
        label: l10n.rtbLeadersEmptyTitle,
        description: l10n.rtbLeadersEmptyMessage,
        fullWidthCard: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultsPanel(
          icon: Icons.emoji_events_outlined,
          tone: AppColors.terreCuite,
          toneSoft: AppColors.rtbBronzeFrom,
          title: l10n.rtbLeadersSchoolTitle,
          subtitle: l10n.rtbLeadersSchoolSubtitle,
          action: EteeloButton.primary(
            label: l10n.rtbLeadersPrint,
            icon: Icons.print_outlined,
            fullWidth: false,
            isLoading: state.documentBusy,
            onPressed: context.read<SchoolLeadersCubit>().requestPdf,
          ),
          child: ResultsPodium(
            students: leaders.ecole,
            showClass: true,
            // Le palmarès s'ouvre depuis le tableau : même seuil que lui.
            seuil:
                context
                    .read<ResultsDashboardCubit>()
                    .state
                    .dashboard
                    ?.entete
                    .seuil ??
                ResultsHeader.defaultSeuil,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingM),
        _Groups(
          groups: leaders.parCycle,
          title: (g) => l10n.rtbLeadersCycleTitle(g.libelle),
          subtitle: l10n.rtbLeadersCycleSubtitle,
        ),
        const SizedBox(height: AppDimensions.spacingM),
        _Groups(
          groups: leaders.parNiveau,
          title: (g) => g.libelle,
          subtitle: l10n.rtbLeadersLevelSubtitle,
        ),
      ],
    );
  }
}

class _Groups extends StatelessWidget {
  final List<SchoolLeadersGroup> groups;
  final String Function(SchoolLeadersGroup) title;
  final String subtitle;

  const _Groups({
    required this.groups,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth >= AppBreakpoints.resultsPanelsSideBySideMin
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - AppDimensions.spacingM * (columns - 1)) /
            columns;
        return Wrap(
          spacing: AppDimensions.spacingM,
          runSpacing: AppDimensions.spacingM,
          children: [
            for (final g in groups)
              SizedBox(
                width: width,
                child: ResultsPanel(
                  icon: Icons.workspace_premium_outlined,
                  tone: AppColors.vertSavane,
                  toneSoft: AppColors.rtbClosedSoft,
                  title: title(g),
                  subtitle: subtitle,
                  child: Column(
                    children: [
                      for (final s in g.eleves)
                        ResultsStudentRow(student: s, showDelta: false),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
