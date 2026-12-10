import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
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

/// Sous les onglets : « Marqués à renvoyer seulement » (v3, lot 2), et
/// « Relancer ces familles » (lot 3) — un communiqué dont l'audience est la
/// liste à l'écran, offert à qui peut envoyer.
class RecoveryListActions extends StatelessWidget {
  final bool marked;
  final ValueChanged<bool> onMarkedChanged;

  /// `null` : rien à relancer (liste vide ou pas encore lue).
  final VoidCallback? onRemind;

  const RecoveryListActions({
    super.key,
    required this.marked,
    required this.onMarkedChanged,
    this.onRemind,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const tone = DashboardSense.marque;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        EteeloFilterChip(
          label: l10n.recoveryStudentsMarkedFilter,
          selected: marked,
          color: tone,
          soft: RecoveryStudentsTones.soft(tone),
          ink: DashboardTones.encreLisible(tone),
          icon: Icons.person_off_outlined,
          padTapTarget: true,
          onTap: () => onMarkedChanged(!marked),
        ),
        PermissionGate.access(
          kAnnouncementSendAccess,
          child: EteeloButton.secondary(
            label: l10n.recoveryStudentsRemind,
            icon: Icons.campaign_outlined,
            onPressed: onRemind,
            fullWidth: false,
            size: EteeloButtonSize.compact,
          ),
        ),
      ],
    );
  }
}
