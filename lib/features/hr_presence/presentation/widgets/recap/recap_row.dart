import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_agent_name.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_cells.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_columns.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_money_cells.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un agent : toute la ligne ouvre sa fiche. Le liseré gauche est rouge quand
/// le mois lui retient quelque chose.
class RecapRow extends StatefulWidget {
  final HrAttendanceRecapRow row;
  final HrAttendanceRecap recap;
  final bool unsynced;
  final bool stacked;
  final VoidCallback onOpen;

  const RecapRow({
    super.key,
    required this.row,
    required this.recap,
    required this.unsynced,
    required this.stacked,
    required this.onOpen,
  });

  @override
  State<RecapRow> createState() => _RecapRowState();
}

class _RecapRowState extends State<RecapRow> {
  bool _hovered = false;

  HrAttendanceRecapRow get row => widget.row;
  HrAttendanceRecap get recap => widget.recap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stacked = widget.stacked;
    final deducted = RecapMoneyCells.deducted(row);
    final edge = deducted
        ? AppColors.presenceMarkAbsent
        : stacked
        ? StaffContractTone.of(row.agent.contractKind).color
        : Colors.transparent;
    // En colonnes, le geste est celui de l'œil : il nomme l'agent et prend le
    // focus. Empilée, sans œil, la ligne est elle-même le bouton.
    return Semantics(
      container: true,
      button: stacked,
      hint: stacked
          ? l10n.hrPresRecapOpenAgent(RecapText.name(row.agent))
          : null,
      child: InkWell(
        onTap: widget.onOpen,
        onHover: (value) => setState(() => _hovered = value),
        hoverColor: AppColors.rowHoverWash,
        hoverDuration: AppMotion.medium,
        excludeFromSemantics: !stacked,
        canRequestFocus: stacked,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: edge,
                width: AppDimensions.hrPresRecapEdge,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: stacked ? _stacked(l10n) : _columns(l10n),
        ),
      ),
    );
  }

  Widget _columns(AppLocalizations l10n) => RecapColumns(
    agent: Row(
      spacing: AppSpacing.sm,
      children: [
        _avatar(),
        Expanded(child: _identity(job: true)),
      ],
    ),
    presence: RecapPresenceCell(row: row),
    absences: RecapAbsencesCell(row: row),
    figures: [
      if (recap.hasPay) ...[
        RecapMoneyCells.planned(l10n, row),
        RecapMoneyCells.deduction(
          l10n,
          row,
          enabled: recap.absenceDeductionEnabled,
        ),
        RecapMoneyCells.toPay(l10n, row),
      ] else
        RecapMoneyCells.hours(l10n, row),
    ],
    eye: EteeloRowEyeButton(
      tooltip: l10n.hrPresRecapOpenAgent(RecapText.name(row.agent)),
      onPressed: widget.onOpen,
      hovered: _hovered,
      rowIsTarget: true,
    ),
  );

  Widget _stacked(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          _avatar(),
          Expanded(child: _identity(job: false)),
          // Un très gros montant rapetisse : jamais coupé.
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.hrPresRecapMoneyMax,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.topEnd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (recap.hasPay) ...[
                    RecapMoneyCells.toPay(l10n, row),
                    if (RecapMoneyCells.deducted(row))
                      Text(
                        RecapText.minus(
                          row.pay!.absenceDeductionInCents!,
                          row.pay!.currency,
                        ),
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.presenceMarkAbsentInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ] else if (row.agent.isHourly && row.amount != null)
                    Text(
                      RecapText.money(
                        row.amount!.amountInCents,
                        row.amount!.currency,
                      ),
                      style: AppTypography.labelLarge,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          RecapPresenceCell(
            row: row,
            barWidth: AppDimensions.hrPresRecapBarWidthPhone,
          ),
          RecapAbsencesCell(row: row),
        ],
      ),
    ],
  );

  Widget _avatar() => PersonAvatar(
    firstName: row.agent.firstName ?? '',
    lastName: row.agent.lastName,
    personId: row.agent.staffMemberId,
    size: AppDimensions.hrPresRecapAvatar,
  );

  Widget _identity({required bool job}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.xs / 2,
    children: [
      RecapAgentName(row.agent),
      LayoutBuilder(
        builder: (context, box) {
          final title = job ? row.agent.jobTitle : null;
          final needed = MediaQuery.textScalerOf(
            context,
          ).scale(AppDimensions.hrPresRecapIdentityRowMin);
          final oneLine =
              title != null && !widget.unsynced && box.maxWidth >= needed;
          final children = [
            StaffContractBadge(kind: row.agent.contractKind),
            // Sur une ligne, la fonction cède la place ; l'infobulle la dit.
            if (oneLine)
              Flexible(
                child: Tooltip(message: title, child: _job(title, cut: true)),
              )
            else if (title != null)
              _job(title),
            if (widget.unsynced)
              const RecordSyncPill(state: RecordSyncState.pending),
          ];
          return oneLine
              ? Row(spacing: AppSpacing.sm, children: children)
              : Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs / 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: children,
                );
        },
      ),
    ],
  );

  static Widget _job(String title, {bool cut = false}) => Text(
    title,
    maxLines: cut ? 1 : null,
    overflow: cut ? TextOverflow.ellipsis : null,
    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
  );
}
