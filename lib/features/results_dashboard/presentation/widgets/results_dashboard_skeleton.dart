import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_panel.dart';

/// Le premier chargement : la forme de la page (bandeau, chiffres clés,
/// courbe, barres), sans spinner. Les squelettes partagés respectent déjà
/// reduced-motion.
class ResultsDashboardSkeleton extends StatelessWidget {
  const ResultsDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget card(Widget child) => Container(
      decoration: ResultsPanel.decoration(),
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card(
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EteeloSkeletonBox(
                width: AppDimensions.rtbPickerMinWidth * 2,
                height: AppDimensions.spacingXL,
              ),
              SizedBox(height: AppDimensions.spacingM),
              EteeloSkeletonBox(height: AppDimensions.rtbPickerHeight),
              SizedBox(height: AppDimensions.spacingM),
              EteeloSkeletonBox(height: AppDimensions.rtbCellMinHeight),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingM),
        const EteeloKpiBandSkeleton(count: 4),
        const SizedBox(height: AppDimensions.spacingM),
        card(const EteeloChartSkeleton()),
        const SizedBox(height: AppDimensions.spacingM),
        card(const EteeloBarRowsSkeleton(rows: 5)),
      ],
    );
  }
}
