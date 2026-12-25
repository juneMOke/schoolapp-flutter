import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_plain.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';

/// Le premier chargement : le bandeau plein, sans contenu, puis des chiffres
/// et des lignes fantômes. Les squelettes partagés respectent déjà le
/// mouvement réduit.
class ResultsDashboardSkeleton extends StatelessWidget {
  const ResultsDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(child: ResultsHeroPlain(loading: true)),
      SizedBox(height: AppDimensions.rdHeroGap),
      EteeloKpiBandSkeleton(count: 3),
      SizedBox(height: AppDimensions.rdTilePad),
      ResultsBoardCard(child: EteeloBarRowsSkeleton(rows: 5)),
    ],
  );
}
