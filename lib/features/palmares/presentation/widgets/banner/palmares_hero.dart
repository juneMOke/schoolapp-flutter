import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/banner/class_hero_scope.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/banner/palmares_hero_figures.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/banner/palmares_state_banner.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tab_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau du palmarès (R1 à R4) : la classe et le temps, la cérémonie et
/// les documents, l'état, la frise, quatre chiffres et trois onglets.
///
/// Sans [proclamation] (classe qui charge ou en erreur), il garde le choix de
/// la classe.
class PalmaresHero extends StatelessWidget {
  final PalmaresProclamation? proclamation;
  final ResultsScopeCatalog catalog;
  final String classroomId;
  final PalmaresTab tab;

  /// Les prix sont réservés à `academics.stats.read`.
  final bool showPrizes;
  final ValueChanged<PalmaresTab> onTab;
  final ValueChanged<String> onClassroom;
  final ValueChanged<String> onCible;

  /// `null` : aucun élève classé.
  final VoidCallback? onCeremony;
  final VoidCallback? onPrint;
  final VoidCallback? onExport;
  final VoidCallback? onEntry;
  final VoidCallback? onClosing;

  const PalmaresHero({
    super.key,
    required this.proclamation,
    required this.catalog,
    required this.classroomId,
    required this.tab,
    required this.showPrizes,
    required this.onTab,
    required this.onClassroom,
    required this.onCible,
    this.onCeremony,
    this.onPrint,
    this.onExport,
    this.onEntry,
    this.onClosing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = proclamation;
    final block = p?.block(classroomId);
    final empty = p == null || p.entete.base.elevesClasses == 0;
    return ResultsHeroFrame(
      inlineMin: AppBreakpoints.classHeroInlineMin,
      stackActions: true,
      head: _head(context, l10n),
      actions: p == null ? const [] : _actions(context, l10n),
      blocks: [
        ClassHeroScope(
          catalog: catalog,
          classroomId: classroomId,
          levelClasses: p?.classesNiveau ?? const [],
          onClassroom: onClassroom,
          showStates: true,
        ),
        if (p != null) ...[
          if (!empty)
            PalmaresStateBanner(
              key: ValueKey((classroomId, p.entete.base.cibleKey)),
              proclamation: p,
              onEntry: onEntry,
              onClosing: onClosing,
            ),
          ResultsHeroFrise(
            frises: p.frises,
            selectedKey: p.entete.base.cibleKey,
            onPick: onCible,
          ),
          if (block != null && !empty)
            PalmaresHeroFigures(block: block, seuil: p.entete.base.seuil),
          _tabs(l10n),
        ],
      ],
    );
  }

  Widget _head(BuildContext context, AppLocalizations l10n) {
    final room = catalog.classrooms
        .where((c) => c.id == classroomId)
        .firstOrNull;
    final level = catalog.levels
        .where((l) => l.id == room?.parentId)
        .firstOrNull;
    final p = proclamation;
    final block = p?.block(classroomId);
    final header = p?.entete.base;
    final day = DateTime.tryParse(header?.aujourdhui ?? '');
    return ResultsHeroHead(
      eyebrow: l10n.rpvEyebrow(level?.label ?? block?.niveau ?? '—'),
      title: header == null
          ? l10n.palmaresTitle
          : l10n.rpvTitle(header.cibleLibelle),
      status: header == null
          ? (room == null ? '' : l10n.rplClassTitle(room.label))
          : l10n.rpvStatus(
              block?.classe ?? room?.label ?? header.scopeLibelle,
              header.anneeScolaire,
              day == null
                  ? header.aujourdhui ?? '—'
                  : ResultsFormat.longDay(context, day),
              header.seuil,
            ),
    );
  }

  List<Widget> _actions(BuildContext context, AppLocalizations l10n) {
    final narrow = ResultsHeroFrame.isNarrow(context);
    Widget button(
      String label,
      IconData icon,
      VoidCallback? onPressed, {
      bool gold = false,
      String? tooltip,
    }) => KubaBannerAction(
      label: label,
      icon: icon,
      height: pointerTarget(context, AppDimensions.rdHeroButton),
      fill: gold && onPressed != null ? AppColors.orDoux : null,
      ink: gold && onPressed != null ? AppColors.bleuProfond : null,
      expand: narrow,
      tooltip: tooltip,
      onPressed: onPressed,
    );
    final ceremony = button(
      l10n.rpvLaunch,
      Icons.campaign_outlined,
      onCeremony,
      gold: true,
      tooltip: proclamation!.entete.provisoire ? l10n.rpvLocked : null,
    );
    final print = button(l10n.rplBlockPrint, Icons.print_outlined, onPrint);
    final export = button(
      l10n.rcvExport,
      Icons.file_download_outlined,
      onExport,
    );
    if (!narrow) return [ceremony, print, export];
    return [
      ceremony,
      Row(
        children: [
          Expanded(child: print),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: export),
        ],
      ),
    ];
  }

  Widget _tabs(AppLocalizations l10n) => ResultsHeroTabBar<PalmaresTab>(
    key: ValueKey(showPrizes),
    selected: tab,
    semanticsLabel: l10n.rpvTabs,
    onSelected: onTab,
    tabs: [
      ResultsHeroTab(
        value: PalmaresTab.proclamation,
        icon: Icons.workspace_premium_outlined,
        label: l10n.rplCeremonyProclamation,
        flex: 5,
      ),
      if (showPrizes)
        ResultsHeroTab(
          value: PalmaresTab.prizes,
          icon: Icons.emoji_events_outlined,
          label: l10n.rpvTabPrizes,
          flex: 4,
        ),
      ResultsHeroTab(
        value: PalmaresTab.grid,
        icon: Icons.grid_on_outlined,
        label: l10n.rpvTabGrid,
        short: l10n.rpvTabGridShort,
        flex: 4,
      ),
    ],
  );
}
