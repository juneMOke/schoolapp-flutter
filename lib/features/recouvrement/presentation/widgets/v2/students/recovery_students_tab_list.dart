import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_dashboard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/students/recovery_students_tabs.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/students/recovery_students_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre onglets de la liste (R9, « Promis » depuis la v3), leurs
/// compteurs et leurs sous-lignes.
List<RecoveryStudentsTabData> recoveryStudentsTabList(
  AppLocalizations l10n, {
  required RecoveryDashboard dashboard,
  required RecoveryTabCounts? counts,
}) {
  // Le contrat ne donne pas de reste par onglet : celui d'« À relancer »
  // est le reste dû des élèves visés par la simulation (F), posée sur la
  // même règle — exactement les élèves pas en ordre (R8, R12).
  final owed = dashboard.simulation.abandonedOutstanding;
  final all = counts?.all ?? 0;
  return [
    (
      tab: RecoveryTab.toChase,
      icon: Icons.cancel_outlined,
      title: l10n.recoveryStudentsTabToChase,
      count: counts?.toChase,
      subtitle: owed.isEmpty
          ? null
          : l10n.recoveryStudentsTabToChaseSub(
              recoveryAmountLines(owed, dashboard.currencies).join(' / '),
            ),
    ),
    (
      tab: RecoveryTab.promised,
      icon: Icons.event_available_outlined,
      title: l10n.recoveryStudentsTabPromised,
      count: counts?.promised,
      subtitle: l10n.recoveryStudentsTabPromisedSub,
    ),
    (
      tab: RecoveryTab.inOrder,
      icon: Icons.check_circle_outline,
      title: l10n.recoveryStudentsTabInOrder,
      count: counts?.inOrder,
      subtitle: counts == null || all == 0
          ? null
          : l10n.recoveryStudentsTabInOrderSub(
              (counts.inOrder * 100 / all).round(),
            ),
    ),
    (
      tab: RecoveryTab.all,
      icon: Icons.groups_outlined,
      title: l10n.recoveryStudentsTabAll,
      count: counts?.all,
      subtitle: l10n.recoveryStudentsTabAllSub,
    ),
  ];
}

/// « Marqués à renvoyer seulement » (v3) : la liste, ses compteurs et ses
/// exports se restreignent aux marques actives.
class RecoveryMarkedFilter extends StatelessWidget {
  final bool marked;
  final ValueChanged<bool> onChanged;

  const RecoveryMarkedFilter({
    super.key,
    required this.marked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const tone = DashboardSense.marque;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: EteeloFilterChip(
        label: AppLocalizations.of(context)!.recoveryStudentsMarkedFilter,
        selected: marked,
        color: tone,
        soft: DashboardTones.teinte(tone, RecoveryStudentsTones.softPercent),
        ink: DashboardTones.encreLisible(tone),
        icon: Icons.person_off_outlined,
        padTapTarget: true,
        onTap: () => onChanged(!marked),
      ),
    );
  }
}
