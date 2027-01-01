import 'dart:async';

import 'package:school_app_flutter/features/class_results/presentation/widgets/banner/class_hero_scope.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/banner/class_hero_figures.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/class_results_documents.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tab_bar.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la page (R1 à R5) : la classe et le temps, « Retrouver un
/// élève », les documents, le choix de la classe, la frise de l'année aux
/// moyennes de la **classe**, quatre chiffres et deux onglets.
///
/// Sans [results] (classe qui charge ou en erreur), il garde le choix de la
/// classe : rien ne bloque jamais le passage à une autre.
class ClassHero extends StatelessWidget {
  final ClassResults? results;
  final ResultsScopeCatalog catalog;
  final String classroomId;
  final Widget finder;
  final ClassResultsTab tab;
  final ValueChanged<ClassResultsTab> onTab;
  final ValueChanged<String> onClassroom;
  final ValueChanged<String> onCible;

  const ClassHero({
    super.key,
    required this.results,
    required this.catalog,
    required this.classroomId,
    required this.finder,
    required this.tab,
    required this.onTab,
    required this.onClassroom,
    required this.onCible,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = ResultsHeroFrame.isNarrow(context);
    final results = this.results;
    final room = catalog.classrooms
        .where((c) => c.id == classroomId)
        .firstOrNull;
    final level = catalog.levels
        .where((l) => l.id == room?.parentId)
        .firstOrNull;
    return ResultsHeroFrame(
      inlineMin: AppBreakpoints.classHeroInlineMin,
      stackActions: true,
      head: results == null
          ? ResultsHeroHead(
              eyebrow: l10n.rcvEyebrow(level?.label ?? '—'),
              title: room == null
                  ? l10n.rclTitle
                  : l10n.rclSheetBack(room.label),
              status: '',
            )
          : _head(context, l10n, results.entete),
      actions: [
        if (narrow)
          finder
        else
          SizedBox(width: AppDimensions.rcvFinder, child: finder),
        if (!narrow && results != null) ..._documents(context, l10n, results),
      ],
      blocks: [
        ClassHeroScope(
          catalog: catalog,
          classroomId: classroomId,
          levelClasses: results?.classesNiveau ?? const [],
          onClassroom: onClassroom,
        ),
        if (results != null) ...[
          ResultsHeroFrise(
            frises: [results.frise],
            selectedKey: results.entete.cibleKey,
            onPick: onCible,
          ),
          ClassHeroFigures(header: results.entete),
          ResultsHeroTabBar<ClassResultsTab>(
            selected: tab,
            semanticsLabel: l10n.rcvTabs,
            onSelected: onTab,
            tabs: [
              ResultsHeroTab(
                value: ClassResultsTab.ranking,
                icon: Icons.checklist_rounded,
                label: l10n.rclTabRanking,
              ),
              ResultsHeroTab(
                value: ClassResultsTab.courses,
                icon: Icons.import_contacts_outlined,
                label: l10n.rclTabCourses,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _head(
    BuildContext context,
    AppLocalizations l10n,
    ClassResultsHeader header,
  ) {
    final day = DateTime.tryParse(header.aujourdhui ?? '');
    return ResultsHeroHead(
      eyebrow: l10n.rcvEyebrow(header.niveau ?? '—'),
      title: l10n.rclHeaderTitle(header.classe, header.cibleLibelle),
      status: l10n.rcvStatus(
        header.effectif,
        header.elevesClasses,
        day == null
            ? header.aujourdhui ?? '—'
            : ResultsFormat.longDay(context, day),
        header.seuil,
        header.provisoire ? l10n.rcvProvisional : l10n.rcvFinal,
      ),
    );
  }

  /// « Imprimer » et « Exporter » : le classement de **toute** la classe,
  /// composé par le serveur (Q9). Rien à imprimer sans élève classé.
  List<Widget> _documents(
    BuildContext context,
    AppLocalizations l10n,
    ClassResults results,
  ) {
    final header = results.entete;
    final enabled = !header.vide && header.elevesClasses > 0;
    void open(CashReportFormat format) => unawaited(
      openClassRanking(
        context,
        classroomId: header.classroomId,
        cibleKey: header.cibleKey,
        title: l10n.rclRankingDocTitle(header.classe, header.cibleLibelle),
        format: format,
      ),
    );
    return [
      for (final (label, icon, format) in [
        (l10n.rclPrintRanking, Icons.print_outlined, CashReportFormat.pdf),
        (l10n.rcvExport, Icons.file_download_outlined, CashReportFormat.xlsx),
      ])
        KubaBannerAction(
          label: label,
          icon: icon,
          height: pointerTarget(context, AppDimensions.rdHeroButton),
          onPressed: enabled ? () => open(format) : null,
        ),
    ];
  }
}
