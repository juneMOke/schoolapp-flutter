import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_leaders_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closing_podium.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu du palmarès (R19) : les dix premiers de l'école sur la dernière
/// période clôturée, avec le bouton du palmarès complet.
class ResultsClosingPalmares extends StatefulWidget {
  final String academicYearId;
  final ResultsDashboard dashboard;

  /// Ouvre le palmarès de cette période ; `null` sans le droit.
  final ValueChanged<String>? onPalmares;

  const ResultsClosingPalmares({
    super.key,
    required this.academicYearId,
    required this.dashboard,
    required this.onPalmares,
  });

  /// La dernière case clôturée du premier rythme de l'école.
  static ResultsFriseCase? lastClosed(ResultsDashboard dashboard) {
    final school = dashboard.ecole?.frises ?? const <ResultsFrise>[];
    final frises = school.isEmpty ? dashboard.frises : school;
    if (frises.isEmpty) return null;
    return frises.first.cases.where((c) => c.statut.isClosed).lastOrNull;
  }

  @override
  State<ResultsClosingPalmares> createState() => _ResultsClosingPalmaresState();
}

class _ResultsClosingPalmaresState extends State<ResultsClosingPalmares> {
  ResultsFriseCase? get _last =>
      ResultsClosingPalmares.lastClosed(widget.dashboard);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ResultsClosingPalmares old) {
    super.didUpdateWidget(old);
    if (old.academicYearId != widget.academicYearId ||
        ResultsClosingPalmares.lastClosed(old.dashboard)?.cibleKey !=
            _last?.cibleKey) {
      _load();
    }
  }

  void _load() {
    final key = _last?.cibleKey;
    if (key == null) return;
    context.read<SchoolLeadersCubit>().load(widget.academicYearId, key);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final last = _last;
    final open = widget.onPalmares;
    final button = last == null || open == null
        ? null
        : ResultsBoardButton(
            primary: true,
            icon: Icons.workspace_premium_outlined,
            label: l10n.rdFullRanking,
            height: AppDimensions.rdFilterHeight,
            onPressed: () => open(last.cibleKey),
          );
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return ResultsBoardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            icon: Icons.workspace_premium_outlined,
            ink: AppColors.terreCuite,
            soft: AppColors.rtbBronzeFrom,
            line: AppColors.rtbBronzeTo,
            title: last == null
                ? l10n.rtbPalmares
                : l10n.rdPalmaresTitle(last.libelle),
            subtitle: last == null
                ? null
                : l10n.rdPalmaresSubtitle(ResultsUnitScope.of(context)),
            action: narrow ? null : button,
            below: narrow ? button : null,
          ),
          if (last == null)
            _text(l10n.rdNoClosedYet(ResultsUnitScope.of(context)))
          else
            BlocBuilder<SchoolLeadersCubit, SchoolLeadersState>(
              buildWhen: (p, c) =>
                  p.status != c.status || p.leaders != c.leaders,
              builder: (context, state) => switch (state.status) {
                SchoolLeadersStatus.failure => ResultsDashboardErrorState(
                  failure: state.failure!,
                  onRetry: _load,
                ),
                SchoolLeadersStatus.notClosed => _text(
                  l10n.rtbPalmaresNotClosedTitle(ResultsUnitScope.of(context)),
                ),
                SchoolLeadersStatus.ready =>
                  state.leaders!.isEmpty
                      ? _text(l10n.rdNoRanked)
                      : ResultsClosingPodium(
                          students: state.leaders!.ecole,
                          seuil: widget.dashboard.entete.seuil,
                        ),
                _ => const EteeloBarRowsSkeleton(rows: 5),
              },
            ),
        ],
      ),
    );
  }

  Widget _text(String value) => Text(
    value,
    style: AppTypography.resultsBannerText.copyWith(
      color: AppColors.textMutedAa,
    ),
  );
}
