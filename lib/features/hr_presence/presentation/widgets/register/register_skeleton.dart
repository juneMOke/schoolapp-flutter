import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le registre en train de se lire, à la forme de l'affichage choisi : la file
/// a deux colonnes de lignes, la liste une seule.
class RegisterSkeleton extends StatelessWidget {
  final double width;
  final bool list;

  const RegisterSkeleton({super.key, required this.width, required this.list});

  @override
  Widget build(BuildContext context) {
    if (list || width < AppBreakpoints.hrRegisterTwoColumnsMin) {
      return const EteeloListSkeleton(rowCount: 8);
    }
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.gridGap,
      children: [
        Expanded(flex: 10, child: EteeloListSkeleton(rowCount: 6)),
        Expanded(flex: 11, child: EteeloListSkeleton(rowCount: 4)),
      ],
    );
  }
}
