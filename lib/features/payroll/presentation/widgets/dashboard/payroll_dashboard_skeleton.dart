import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le premier chargement : trois fantômes à la géométrie réelle — les
/// chiffres, le graphique des mois, puis la liste. Le bandeau reste au-dessus.
class PayrollDashboardSkeleton extends StatelessWidget {
  const PayrollDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: AppLocalizations.of(context)!.payrollTbLoading,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EteeloKpiBandSkeleton(count: 4),
        SizedBox(height: AppSpacing.lg),
        EteeloChartSkeleton(),
        SizedBox(height: AppSpacing.lg),
        EteeloListSkeleton(rowCount: 6, pillCount: 3),
      ],
    ),
  );
}
