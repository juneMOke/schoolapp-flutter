import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_missing_detail.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_point_card.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_point_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La part de la teinte du voile rosé, ou vert quand il n'y a rien.
const int _washPercent = 7;

/// B · À traiter (R4, R5) : un point par catégorie non vide, dans l'ordre
/// fixe ; panneau rosé dès qu'un point est rouge. Sous 760 ([compact]) une
/// colonne et la flèche seule ; dès 760, une grille de 340 dp au moins,
/// trois points par ligne au plus.
class InsTdbToProcessPanel extends StatefulWidget {
  final ToProcess toProcess;
  final int drafts;
  final bool compact;
  final ValueChanged<InsTdbTarget> onOpen;

  const InsTdbToProcessPanel({
    super.key,
    required this.toProcess,
    required this.drafts,
    required this.compact,
    required this.onOpen,
  });

  @override
  State<InsTdbToProcessPanel> createState() => _InsTdbToProcessPanelState();
}

class _InsTdbToProcessPanelState extends State<InsTdbToProcessPanel> {
  bool _missingOpen = false;

  /// Les cartes sont arrivées : un pli qui les déplace ne les rejoue pas.
  bool _arrived = false;

  static const _maxColumns = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = insTdbPoints(widget.toProcess, drafts: widget.drafts);
    if (points.isEmpty) return _nothing(l10n);
    _rank = {for (final (i, p) in points.indexed) p.kind: i};
    final red = points.any((p) => p.urgency == InsTdbUrgency.red);
    final tone = red ? DashboardSense.manquant : DashboardSense.attente;
    return ResultsPanel(
      icon: Icons.checklist,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, insTdbPointSoftPercent),
      title: l10n.insTdbToProcessTitle,
      subtitle: l10n.insTdbToProcessSubtitle(points.length),
      wash: red ? DashboardTones.teinte(tone, _washPercent) : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = widget.compact
              ? 1
              : ((constraints.maxWidth + AppSpacing.md) /
                        (AppDimensions.insTdbPointMinWidth + AppSpacing.md))
                    .floor()
                    .clamp(1, _maxColumns);
          return _grid(points, columns, constraints.maxWidth, l10n);
        },
      ),
    );
  }

  /// Les points ligne par ligne, cartes d'une même ligne à même hauteur ;
  /// les dossiers à compléter, pli ouvert, prennent toute une ligne (I3).
  Widget _grid(
    List<InsTdbPoint> points,
    int columns,
    double width,
    AppLocalizations l10n,
  ) {
    final rows = <List<InsTdbPoint>>[];
    var current = <InsTdbPoint>[];
    for (final p in points) {
      final wide = p.kind == InsTdbPointKind.incomplete && _missingOpen;
      if (wide || current.length == columns) {
        if (current.isNotEmpty) rows.add(current);
        current = <InsTdbPoint>[];
      }
      current.add(p);
      if (wide) {
        rows.add(current);
        current = <InsTdbPoint>[];
      }
    }
    if (current.isNotEmpty) rows.add(current);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: AppSpacing.md),
          _row(
            rows[r],
            _isOpenIncomplete(rows[r].first) ? 1 : columns,
            width,
            l10n,
          ),
        ],
      ],
    );
  }

  bool _isOpenIncomplete(InsTdbPoint p) =>
      p.kind == InsTdbPointKind.incomplete && _missingOpen;

  Widget _row(
    List<InsTdbPoint> row,
    int columns,
    double width,
    AppLocalizations l10n,
  ) {
    final cardWidth = (width - AppSpacing.md * (columns - 1)) / columns;
    if (columns == 1) return _card(row.single, cardWidth, l10n);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < columns; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.md),
            Expanded(
              child: i < row.length
                  ? _card(row[i], cardWidth, l10n)
                  : const SizedBox(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _card(InsTdbPoint point, double width, AppLocalizations l10n) {
    // À l'arrivée (M1), les cartes entrent l'une après l'autre.
    return DashboardArrival(
      key: ValueKey(point.kind),
      index: _rank[point.kind] ?? 0,
      enabled: !_arrived,
      child: _pointCard(point, width, l10n),
    );
  }

  Map<InsTdbPointKind, int> _rank = const {};

  Widget _pointCard(InsTdbPoint point, double width, AppLocalizations l10n) {
    final look = InsTdbPointLook.of(point, widget.toProcess, l10n);
    final incomplete = point.kind == InsTdbPointKind.incomplete;
    final hasGaps = widget.toProcess.missing.any((m) => m.count > 0);
    return InsTdbPointCard(
      tone: insTdbTone(point.urgency),
      toneSoft: insTdbToneSoft(point.urgency),
      icon: look.icon,
      title: look.title,
      detail: look.detail,
      action: look.action,
      compact: widget.compact,
      width: width,
      pulse: point.pulses,
      onTap: () => widget.onOpen(point.target),
      footer: incomplete && hasGaps
          ? InsTdbMissingFold(
              open: _missingOpen,
              missing: widget.toProcess.missing,
              incomplete: widget.toProcess.incompleteDossiers,
              onToggle: (open) => setState(() {
                _missingOpen = open;
                _arrived = true;
              }),
              onGap: _openGap,
            )
          : null,
    );
  }

  void _openGap(DossierGap gap) => widget.onOpen(
    InsTdbListTarget(FirstEnrollmentList.incomplete, missing: gap),
  );

  /// Rien à traiter (R4) : le panneau passe au vert.
  Widget _nothing(AppLocalizations l10n) {
    const tone = DashboardSense.encaisse;
    return ResultsPanel(
      icon: Icons.task_alt,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, insTdbPointSoftPercent),
      title: l10n.insTdbToProcessTitle,
      subtitle: l10n.insTdbNothingToProcess,
      wash: DashboardTones.teinte(tone, _washPercent),
      child: const SizedBox.shrink(),
    );
  }
}
