import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_two_up.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_category_panel.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_tiles.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dossiers_panel.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_marked_note.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_parity_panel.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_seniority_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Vue d'ensemble » : quatre panneaux, deux par deux dès que la
/// place le permet. Chaque ligne ouvre la liste sur son seul critère.
class HrDashOverview extends StatelessWidget {
  final HrStaffStats stats;
  final double width;
  final HrDashAsk onAsk;

  const HrDashOverview({
    super.key,
    required this.stats,
    required this.width,
    required this.onAsk,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dossiers = stats.dossiers;
    final rows = [
      DashboardTwoUp(
        width: width,
        children: [
          HrCategoryPanel(
            stats: stats,
            onCategory: (key) => onAsk(HrRosterQuery(category: key)),
          ),
          HrParityPanel(stats: stats),
        ],
      ),
      DashboardTwoUp(
        width: width,
        children: [
          // D'un serveur qui ne compte pas encore les tranches : rien.
          if (stats.seniorityBands.isNotEmpty)
            HrSeniorityPanel(
              stats: stats,
              onBand: (band) => onAsk(HrRosterQuery(seniority: band)),
            ),
          if (dossiers != null)
            HrDossiersPanel(
              dossiers: dossiers,
              onIncomplete: () =>
                  onAsk(const HrRosterQuery(incompleteOnly: true)),
            ),
        ],
      ),
      HrMarkedNote(text: l10n.hrDashNote),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.lg),
          EteeloScrollReveal(index: i, child: row),
        ],
      ],
    );
  }
}

/// Les fantômes des quatre panneaux.
class HrDashOverviewSkeleton extends StatelessWidget {
  final double width;

  const HrDashOverviewSkeleton({super.key, required this.width});

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppSpacing.lg,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < 2; i++)
        DashboardTwoUp(
          width: width,
          children: [
            for (var j = 0; j < 2; j++)
              const EteeloSkeletonBox(
                height: AppDimensions.finDashRhythmHeight,
                borderRadius: AppRadius.brCard,
              ),
          ],
        ),
    ],
  );
}
