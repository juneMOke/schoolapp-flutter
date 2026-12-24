import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_address.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tab_bar.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : la frise suit la période choisie, trois chiffres, deux
/// onglets.
class DocumentsHero extends StatelessWidget {
  final String yearLabel;
  final List<ResultsFrise> frises;
  final String? cibleKey;
  final ValueChanged<String> onCible;
  final ResultDocumentsPage? history;
  final DocumentsTab tab;
  final ValueChanged<DocumentsTab> onTab;

  /// Où l'icône d'un document généré va se poser.
  final GlobalKey tabsKey;

  const DocumentsHero({
    super.key,
    required this.yearLabel,
    required this.frises,
    required this.cibleKey,
    required this.onCible,
    required this.history,
    required this.tab,
    required this.onTab,
    required this.tabsKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final outdated = history?.outdated ?? 0;
    return ResultsHeroFrame(
      head: ResultsHeroHead(
        eyebrow: l10n.docEyebrow(yearLabel),
        title: l10n.docTitle,
        status: l10n.docIntro,
      ),
      blocks: [
        if (frises.isNotEmpty)
          ResultsHeroFrise(
            frises: frises,
            selectedKey: cibleKey,
            onPick: onCible,
          ),
        ResultsHeroTiles(tiles: _tiles(context, l10n)),
        KeyedSubtree(
          key: tabsKey,
          child: ResultsHeroTabBar<DocumentsTab>(
            selected: tab,
            semanticsLabel: l10n.docTabs,
            onSelected: onTab,
            tabs: [
              ResultsHeroTab(
                value: DocumentsTab.generate,
                icon: Icons.print_outlined,
                label: l10n.docTabGenerate,
              ),
              ResultsHeroTab(
                value: DocumentsTab.history,
                icon: Icons.checklist_rounded,
                label: l10n.docTabHistory,
                short: l10n.docTabHistoryShort,
                badge: outdated,
                badgeLabel: l10n.docTabHistoryBadge(outdated),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _tiles(BuildContext context, AppLocalizations l10n) {
    final h = history;
    final cases = frises.firstOrNull?.cases ?? const <ResultsFriseCase>[];
    final closed = cases.where((c) => c.statut.isClosed).length;
    final current = cases
        .where((c) => c.selectionnable && !c.statut.isClosed)
        .lastOrNull;
    final last = h?.lastAt;
    return [
      ResultsHeroTile(
        label: l10n.docTileGenerated,
        value: h?.generated.toDouble(),
        unit: l10n.docTileThisYear,
        percent: h == null || h.generated == 0 ? 0 : 100,
        color: AppColors.rdTileAverage,
        detail: h == null
            ? ''
            : last == null
            ? l10n.docTileNone
            : l10n.docTileLast(ResultsFormat.longDay(context, last)),
      ),
      ResultsHeroTile(
        label: l10n.docTileOutdated,
        value: h?.outdated.toDouble(),
        unit: l10n.docTileDocuments(h?.outdated ?? 0),
        percent: h == null || h.generated == 0
            ? 0
            : h.outdated * 100 / h.generated,
        color: AppColors.docOutdatedGauge,
        detail: h == null
            ? ''
            : h.outdated == 0
            ? l10n.docTileUpToDate
            : l10n.docTileOutdatedNote(ResultsUnitScope.of(context)),
      ),
      ResultsHeroTile(
        label: l10n.docTileClosed(ResultsUnitScope.of(context)),
        value: closed.toDouble(),
        unit: l10n.docTileOf(cases.length),
        percent: cases.isEmpty ? 0 : closed * 100 / cases.length,
        color: AppColors.rdTileRate,
        detail: current != null
            ? l10n.docTileCurrent(current.code)
            : cases.isNotEmpty && closed == cases.length
            ? l10n.docTileYearClosed
            : l10n.docTileNoCurrent,
      ),
    ];
  }
}
