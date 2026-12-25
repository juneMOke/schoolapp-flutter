import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grid_tab.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/prizes/palmares_prizes_tab.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/proclamation/palmares_proclamation_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous le bandeau : l'onglet ouvert, ou « Aucun élève classé ».
class PalmaresContent extends StatelessWidget {
  final String academicYearId;
  final PalmaresProclamation proclamation;
  final PalmaresClassBlock block;
  final PalmaresTab tab;
  final PalmaresPrizeScope prizes;

  /// Change à chaque réponse : la lecture se rejoue.
  final int generation;
  final ValueChanged<PalmaresPrizeScope> onPrizes;
  final void Function(String classroomId, String studentId) onStudent;

  /// `null` : sans droit de saisir.
  final VoidCallback? onEntry;

  const PalmaresContent({
    super.key,
    required this.academicYearId,
    required this.proclamation,
    required this.block,
    required this.tab,
    required this.prizes,
    required this.generation,
    required this.onPrizes,
    required this.onStudent,
    this.onEntry,
  });

  @override
  Widget build(BuildContext context) {
    final header = proclamation.entete.base;
    if (header.effectif == 0 || header.elevesClasses == 0) {
      return _empty(context, header.effectif == 0, header.cibleLibelle);
    }
    return EtStepSwitcher(
      stepKey: tab,
      forward: tab != PalmaresTab.proclamation,
      child: switch (tab) {
        PalmaresTab.proclamation => EtRiseIn(
          child: PalmaresProclamationCard(
            key: ValueKey((block.classroomId, header.cibleKey, generation)),
            block: block,
            step: header.cibleLibelle,
            seuil: header.seuil,
            provisional: proclamation.entete.provisoire,
            onStudent: (id) => onStudent(block.classroomId, id),
          ),
        ),
        PalmaresTab.prizes => PalmaresPrizesTab(
          academicYearId: academicYearId,
          proclamation: proclamation,
          block: block,
          scope: prizes,
          onScope: onPrizes,
          onStudent: onStudent,
        ),
        PalmaresTab.grid => PalmaresGridTab(
          proclamation: proclamation,
          block: block,
        ),
      },
    );
  }

  Widget _empty(BuildContext context, bool noStudent, String step) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      medallionIcon: noStudent
          ? Icons.groups_outlined
          : Icons.workspace_premium_outlined,
      label: noStudent ? l10n.rclEmptyClassTitle : l10n.rpvEmptyTitle,
      description: noStudent
          ? l10n.rclEmptyClassMessage
          : l10n.rpvEmptyText(step),
      primaryAction: noStudent || onEntry == null
          ? null
          : EteeloButton.primary(
              label: l10n.rplOpenEntry,
              icon: Icons.edit_outlined,
              fullWidth: false,
              onPressed: onEntry,
            ),
      fullWidthCard: true,
    );
  }
}
