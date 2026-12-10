import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_choices.dart';
import 'package:school_app_flutter/core/components/results/results_status_picker.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les listes du bandeau : le temps (trimestre › période, ou étape), puis le
/// périmètre (cycle › niveau › classe). Une seule ligne sur poste large,
/// deux sur tablette, une colonne sur téléphone.
class ResultsPickers extends StatelessWidget {
  final ResultsHeader header;
  final List<ResultsFrise> frises;
  final ResultsScopeCatalog catalog;
  final ResultsQuestion question;
  final ValueChanged<ResultsQuestion> onAsk;

  /// Choisir un trimestre ouvre-t-il sur sa dernière période close (R1 du
  /// tableau de bord) ou sur le trimestre entier (palmarès, P3) ?
  final bool groupOpensWhole;

  const ResultsPickers({
    super.key,
    required this.header,
    required this.frises,
    required this.catalog,
    required this.question,
    required this.onAsk,
    this.groupOpensWhole = false,
  });

  /// Les listes du tableau de bord.
  ResultsPickers.ofDashboard({
    Key? key,
    required ResultsDashboard dashboard,
    required ResultsScopeCatalog catalog,
    required ResultsQuestion question,
    required ValueChanged<ResultsQuestion> onAsk,
  }) : this(
         key: key,
         header: dashboard.entete,
         frises: dashboard.frises,
         catalog: catalog,
         question: question,
         onAsk: onAsk,
       );

  static const _all = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final time = ResultsTimeChoices.from(
      current: header.cibleKey,
      offered: header.ciblesOffertes,
      frises: frises,
      mixed: header.rythmesMixtes,
    );
    final path = catalog.pathOf(question);

    ResultsPickerOption<String> opt(
      ResultsTimeOption o, {
      bool group = false,
    }) => ResultsPickerOption(
      value: o.cibleKey,
      label: o.libelle,
      detail: o.whole && !group ? l10n.rtbWholePeriods : o.covers,
      status: ResultsFormat.look(l10n, o.statut, group: group || o.whole),
      enabled: o.selectable,
    );

    final firstLabel = switch (time.kind) {
      ResultsTimeKind.trimester => l10n.rtbPickerTrimester,
      ResultsTimeKind.semester => l10n.rtbPickerSemester,
      ResultsTimeKind.etape => l10n.rtbPickerStep,
      ResultsTimeKind.year => l10n.rtbPickerPeriod,
    };
    final timePickers = <Widget>[
      ResultsStatusPicker<String>(
        label: firstLabel,
        options: [
          for (final o in time.first)
            opt(o, group: time.kind != ResultsTimeKind.etape),
        ],
        value: time.firstSelected?.cibleKey,
        onChanged: (key) {
          // Un groupe choisi ouvre sur sa dernière période close (R1).
          final target =
              groupOpensWhole ||
                  time.kind == ResultsTimeKind.etape ||
                  time.kind == ResultsTimeKind.year
              ? key
              : ResultsTimeChoices.defaultIn(
                  frises,
                  header.ciblesOffertes,
                  key,
                );
          onAsk(question.withCible(target));
        },
      ),
      if (!time.single)
        ResultsStatusPicker<String>(
          label: l10n.rtbPickerPeriod,
          options: [for (final o in time.second) opt(o)],
          value: time.secondSelected?.cibleKey,
          onChanged: (key) => onAsk(question.withCible(key)),
        ),
    ];

    ResultsPickerOption<String> all(String label) =>
        ResultsPickerOption(value: _all, label: label);
    final scopePickers = <Widget>[
      ResultsStatusPicker<String>(
        label: l10n.rtbPickerCycle,
        options: [
          all(l10n.rtbAllCycles),
          for (final c in catalog.cycles)
            ResultsPickerOption(value: c.id, label: c.label),
        ],
        value: path.cycleId ?? _all,
        onChanged: (id) => onAsk(
          id == _all
              ? question.withScope(ResultsScope.school, null)
              : question.withScope(ResultsScope.cycle, id),
        ),
      ),
      ResultsStatusPicker<String>(
        label: l10n.rtbPickerLevel,
        enabled: path.cycleId != null,
        options: [
          all(l10n.rtbAllLevels),
          for (final level in catalog.levelsOf(path.cycleId))
            ResultsPickerOption(value: level.id, label: level.label),
        ],
        value: path.levelId ?? _all,
        onChanged: (id) => onAsk(
          id == _all
              ? question.withScope(ResultsScope.cycle, path.cycleId)
              : question.withScope(ResultsScope.level, id),
        ),
      ),
      ResultsStatusPicker<String>(
        label: l10n.rtbPickerClassroom,
        enabled: path.levelId != null,
        options: [
          all(l10n.rtbAllClassrooms),
          for (final room in catalog.classroomsOf(path.levelId))
            ResultsPickerOption(value: room.id, label: room.label),
        ],
        value: path.classroomId ?? _all,
        onChanged: (id) => onAsk(
          id == _all
              ? question.withScope(ResultsScope.level, path.levelId)
              : question.withScope(ResultsScope.classroom, id),
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < AppBreakpoints.detailCompactMax) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in timePickers) ...[
                p,
                const SizedBox(height: AppDimensions.spacingS),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, p) in scopePickers.take(2).indexed) ...[
                    if (i > 0) const SizedBox(width: AppDimensions.spacingS),
                    Expanded(child: p),
                  ],
                ],
              ),
              const SizedBox(height: AppDimensions.spacingS),
              scopePickers.last,
            ],
          );
        }
        Widget row(List<Widget> items) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, p) in items.indexed) ...[
              if (i > 0)
                const SizedBox(
                  width: AppDimensions.spacingM - AppDimensions.spacingXS,
                ),
              Expanded(child: p),
            ],
          ],
        );
        if (width >= AppBreakpoints.resultsPickersOneLineMin) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: timePickers.length * 4, child: row(timePickers)),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        AppDimensions.spacingM - AppDimensions.spacingXS,
                  ),
                  child: VerticalDivider(
                    width: AppDimensions.rtbDivider,
                    color: AppColors.rtbPicker,
                  ),
                ),
                Expanded(flex: 9, child: row(scopePickers)),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(timePickers),
            const SizedBox(
              height: AppDimensions.spacingM - AppDimensions.spacingXS,
            ),
            row(scopePickers),
          ],
        );
      },
    );
  }
}
