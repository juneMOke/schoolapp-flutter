import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_state.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_zone.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_view_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_leaders_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_dashboard_address.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_status_picker.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/palmares/results_school_leaders_view.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le palmarès ouvert depuis le tableau de bord (spec §4.10) : seulement sur
/// une période **close**. Par classe (le palmarès du module, désigné par la
/// même clé que la page), ou les meilleurs élèves de l'école.
class ResultsPalmaresView extends StatefulWidget {
  final String academicYearId;
  final ResultsDashboard dashboard;
  final ResultsScopeCatalog catalog;

  const ResultsPalmaresView({
    super.key,
    required this.academicYearId,
    required this.dashboard,
    required this.catalog,
  });

  @override
  State<ResultsPalmaresView> createState() => _ResultsPalmaresViewState();
}

class _ResultsPalmaresViewState extends State<ResultsPalmaresView> {
  /// Les cibles closes, dans l'ordre de l'année (groupes et cases).
  List<ResultsPickerOption<String>> _closed(AppLocalizations l10n) {
    final offered = {
      for (final o in widget.dashboard.entete.ciblesOffertes) o.cibleKey: o,
    };
    final seen = <String>{};
    final result = <ResultsPickerOption<String>>[];
    void add(String? key) {
      if (key == null || !seen.add(key)) return;
      final o = offered[key];
      if (o == null || o.statut != ResultsStatut.cloturee) return;
      result.add(
        ResultsPickerOption(
          value: key,
          label: o.libelle,
          status: ResultsFormat.look(l10n, o.statut),
        ),
      );
    }

    for (final frise in widget.dashboard.frises) {
      for (final g in frise.groupes) {
        for (final c in g.cases) {
          add(c.cibleKey);
        }
        add(g.cibleKey);
      }
    }
    for (final o in widget.dashboard.entete.ciblesOffertes) {
      add(o.cibleKey);
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync(context.read<ResultsViewCubit>().state);
    });
  }

  /// La vue a changé (geste, adresse) : la liste suit.
  void _sync(ResultsViewState view) {
    final closed = _closed(AppLocalizations.of(context)!);
    if (closed.isEmpty) return;
    final known = closed.any((o) => o.value == view.cibleKey);
    if (!known) {
      // La dernière période close, par défaut.
      context.read<ResultsViewCubit>().pickCible(closed.last.value);
      return;
    }
    final key = view.cibleKey!;
    if (view.mode == ResultsPalmaresMode.school) {
      final leaders = context.read<SchoolLeadersCubit>();
      if (leaders.state.cibleKey != key ||
          leaders.state.status == SchoolLeadersStatus.idle) {
        unawaited(leaders.load(widget.academicYearId, key));
      }
    } else if (view.classroomId != null) {
      final query = PalmaresQuery(
        classroomId: view.classroomId!,
        cibleKey: key,
      );
      final palmares = context.read<PalmaresCubit>();
      if (palmares.state.query != query) unawaited(palmares.load(query));
    }
  }

  Future<void> _onPalmaresDocument(
    BuildContext context,
    PalmaresState state,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (state.documentError != null) {
      AppSnackBar.showError(context, l10n.rtbLeadersPrintFailed);
      return;
    }
    final document = state.document;
    if (document == null) return;
    await showEteeloDocumentViewer(
      context,
      title: l10n.palmaresTitle,
      document: document,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final closed = _closed(l10n);
    final back = Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: context.read<ResultsViewCubit>().closePalmares,
        icon: const Icon(Icons.arrow_back),
        label: Text(l10n.rtbBackToDashboard),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
        ),
      ),
    );
    if (closed.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          back,
          const SizedBox(height: AppDimensions.spacingM),
          EteeloEmptyResult(
            medallionIcon: Icons.lock_clock_outlined,
            label: l10n.rtbPalmaresNoClosedTitle,
            description: l10n.rtbPalmaresNoClosedMessage,
            primaryAction: EteeloButton.secondary(
              label: l10n.rtbBackToDashboard,
              fullWidth: false,
              onPressed: context.read<ResultsViewCubit>().closePalmares,
            ),
            fullWidthCard: true,
          ),
        ],
      );
    }
    return MultiBlocListener(
      listeners: [
        BlocListener<ResultsViewCubit, ResultsViewState>(
          listener: (context, view) => _sync(view),
        ),
        BlocListener<PalmaresCubit, PalmaresState>(
          listenWhen: (p, c) =>
              p.documentSerial != c.documentSerial ||
              (c.documentError != null && p.documentError != c.documentError),
          listener: (context, s) => unawaited(_onPalmaresDocument(context, s)),
        ),
      ],
      child: BlocBuilder<ResultsViewCubit, ResultsViewState>(
        builder: (context, view) {
          final cubit = context.read<ResultsViewCubit>();
          final head = Container(
            decoration: ResultsPanel.decoration(
              radius: AppDimensions.rtbBannerRadius,
            ),
            padding: const EdgeInsets.all(AppDimensions.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                back,
                Text(
                  l10n.rtbPalmaresTitle,
                  style: AppTextStyles.pageTitle.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingM),
                ResultsSegmented<ResultsPalmaresMode>(
                  value: view.mode,
                  options: [
                    (ResultsPalmaresMode.classroom, l10n.rtbPalmaresByClass),
                    (ResultsPalmaresMode.school, l10n.rtbPalmaresSchoolBest),
                  ],
                  onChanged: cubit.pickMode,
                ),
                const SizedBox(height: AppDimensions.spacingM),
                LayoutBuilder(
                  builder: (context, c) {
                    final pickers = [
                      ResultsStatusPicker<String>(
                        label: l10n.rtbPalmaresClosedPeriod,
                        options: closed,
                        value: view.cibleKey,
                        onChanged: cubit.pickCible,
                      ),
                      if (view.mode == ResultsPalmaresMode.classroom)
                        ResultsStatusPicker<String>(
                          label: l10n.rtbPickerClassroom,
                          placeholder: l10n.rtbPalmaresPickClass,
                          options: [
                            for (final room in widget.catalog.classrooms)
                              ResultsPickerOption(
                                value: room.id,
                                label: room.label,
                              ),
                          ],
                          value: view.classroomId,
                          onChanged: cubit.pickClassroom,
                        ),
                    ];
                    if (c.maxWidth < AppBreakpoints.detailCompactMax) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final p in pickers) ...[
                            p,
                            const SizedBox(height: AppDimensions.spacingS),
                          ],
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, p) in pickers.indexed) ...[
                          if (i > 0)
                            const SizedBox(width: AppDimensions.spacingM),
                          Expanded(child: p),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          );
          final Widget body;
          if (view.mode == ResultsPalmaresMode.school) {
            body = const ResultsSchoolLeadersView();
          } else if (view.classroomId == null) {
            body = EteeloEmptyResult(
              medallionIcon: Icons.emoji_events_outlined,
              label: l10n.rtbPalmaresPickClassTitle,
              description: l10n.rtbPalmaresPickClassMessage,
              fullWidthCard: true,
            );
          } else {
            body = PalmaresZone(onChangeClass: () {});
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head,
              const SizedBox(height: AppDimensions.spacingL),
              body,
            ],
          );
        },
      ),
    );
  }
}
