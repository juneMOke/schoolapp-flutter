import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_address.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/compare_panel.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/curves_panel.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/issues_panel.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/period_bar.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/rates_panels.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/totals_panel.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/province_select.dart';

/// L'onglet « Tableau de bord » : ce qui presse, les totaux, la comparaison,
/// les tendances — tout sort de la même réponse du serveur.
class SchoolsDashboardView extends StatelessWidget {
  final SchoolsDashboard dashboard;
  final Map<String, SchoolLook> looks;

  /// Le jour des chiffres, à l'heure de l'école.
  final DateTime asOf;
  final bool isTeam;

  /// Les provinces des écoles suivies, pour l'équipe.
  final List<String> provinces;
  final SchoolsAddress address;
  final ValueChanged<SchoolsAddress> onAddress;
  final void Function(String schoolId, String landing)? onOpen;

  const SchoolsDashboardView({
    super.key,
    required this.dashboard,
    required this.looks,
    required this.asOf,
    this.isTeam = false,
    this.provinces = const [],
    required this.address,
    required this.onAddress,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    void openSheet(String id) => onAddress(address.copyWith(sheetId: () => id));
    final blocks = [
      PeriodBar(
        province: isTeam && provinces.length > 1
            ? ProvinceSelect(
                provinces: provinces,
                value: address.list.province,
                onChanged: (value) => onAddress(
                  address.copyWith(
                    list: address.list.copyWith(province: () => value),
                  ),
                ),
              )
            : null,
        period: address.period,
        asOf: asOf,
        onChanged: (period) => onAddress(address.copyWith(period: period)),
      ),
      IssuesPanel(
        dashboard: dashboard,
        looks: looks,
        theme: address.theme,
        onTheme: (theme) => onAddress(address.copyWith(theme: () => theme)),
        onSheet: openSheet,
        onOpen: onOpen,
      ),
      TotalsPanel(
        dashboard: dashboard,
        looks: looks,
        asOf: asOf,
        isTeam: isTeam,
      ),
      ComparePanel(
        dashboard: dashboard,
        looks: looks,
        asOf: asOf,
        group: address.group,
        sort: address.sort,
        onGroup: (group) => onAddress(address.copyWith(group: () => group)),
        onSort: (sort) => onAddress(address.copyWith(sort: sort)),
        onSheet: openSheet,
        onOpen: onOpen,
      ),
      CurvesPanel(dashboard: dashboard, looks: looks, asOf: asOf),
      RatesPanels(dashboard: dashboard, looks: looks, onSheet: openSheet),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in blocks.indexed)
          Padding(
            padding: EdgeInsets.only(
              top: index == 0 ? 0 : MySchoolsDimensions.cardGap,
            ),
            child: EteeloEntrance(
              index: index,
              duration: AppMotion.cascade,
              child: block,
            ),
          ),
      ],
    );
  }
}
