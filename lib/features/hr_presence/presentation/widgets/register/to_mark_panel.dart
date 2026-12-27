import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrivals_motion.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/everyone_marked.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_panel.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/row_departure.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/to_mark_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que vaut une arrivée pointée maintenant.
enum ArrivalNow { onTime, late, past }

/// « À pointer » : une ligne par agent, « Absent » et « Arrivé ». [rows] garde
/// aussi, le temps de leur départ, les agents qu'on vient de pointer.
class ToMarkPanel extends StatelessWidget {
  final List<StaffDayRow> rows;
  final StaffDayRegister register;
  final ArrivalNow now;

  /// Une disposition de téléphone : boutons réduits, lignes qui glissent.
  final bool compact;
  final ArrivalsMotion motion;

  /// Une étape du départ d'une ligne est finie : relire [motion].
  final VoidCallback onMoved;

  /// Le délai d'une ligne à l'ouverture de l'écran ; `null` ensuite : une ligne
  /// remise à pointer reparaît sans animation (M4).
  final Duration Function(int index)? arrival;

  const ToMarkPanel({
    super.key,
    required this.rows,
    required this.register,
    required this.now,
    required this.compact,
    required this.motion,
    required this.onMoved,
    required this.arrival,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = StaffRegisterActions(context);
    final canEdit = actions.canEditDay;
    final bulk = canEdit && rows.any((row) => row.hasContract);
    return RegisterPanel(
      icon: Icons.front_hand_outlined,
      title: l10n.hrPresRegToMark,
      count: rows.where((row) => _counts(row.member.id)).length,
      color: AppColors.presenceMarkNone,
      soft: AppColors.presenceMarkNoneSoft,
      action: !bulk
          ? null
          : Semantics(
              label: l10n.hrPresRegMarkRest,
              button: true,
              excludeSemantics: true,
              onTap: () => actions.markUnmarked(PresenceStatus.present),
              child: OutlinedButton.icon(
                onPressed: () => actions.markUnmarked(PresenceStatus.present),
                icon: const Icon(
                  Icons.checklist_rounded,
                  size: AppDimensions.hrInsightIconSize,
                ),
                label: Text(
                  compact ? l10n.hrPresRegAllShort : l10n.hrPresRegAllPresent,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  foregroundColor: AppColors.financeInk,
                  textStyle: AppTypography.labelMedium,
                  side: const BorderSide(color: AppColors.border),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                  ),
                ),
              ),
            ),
      footer: rows.isEmpty || !canEdit
          ? null
          : switch (now) {
              ArrivalNow.onTime => l10n.hrPresRegHintOnTime,
              ArrivalNow.late => l10n.hrPresRegHintLate,
              ArrivalNow.past => l10n.hrPresRegHintPast,
            },
      // « Arrivé » devient « Arrivé · en retard » sans qu'on touche l'écran.
      footerLive: true,
      child: rows.isEmpty
          ? EveryoneMarked(
              // La validation n'est à portée que si elle a un sens : tout le
              // registre pointé, pas seulement la liste filtrée.
              onValidate: canEdit && register.unmarked.isEmpty
                  ? () => actions.validate(register)
                  : null,
            )
          : Column(
              children: [
                for (final (index, row) in rows.indexed)
                  _slot(index, row, canEdit),
              ],
            ),
    );
  }

  /// Une ligne compte tant qu'elle n'est pas entrée dans l'autre panneau.
  bool _counts(String id) => !motion.isDeparting(id) || motion.isOnItsWay(id);

  Widget _slot(int index, StaffDayRow row, bool canEdit) {
    final id = row.member.id;
    final status = motion.departureOf(id);
    return EtRiseIn(
      key: ValueKey(id),
      delay: arrival?.call(index) ?? Duration.zero,
      duration: arrival == null ? Duration.zero : AppMotion.cascade,
      child: RowDeparture(
        status: status,
        collapsing: motion.isCollapsing(id),
        onGone: () {
          motion.onGone(id);
          onMoved();
        },
        onCollapsed: () {
          motion.onCollapsed(id);
          onMoved();
        },
        child: Column(
          children: [
            if (index > 0) const Divider(height: 1, color: AppColors.border),
            ToMarkRow(
              key: const ValueKey('row'),
              row: row,
              late: now == ArrivalNow.late,
              frozen: register.frozen,
              canEdit: canEdit,
              compact: compact,
              leaving: status != null,
              point: (gesture) => motion.point(id, gesture),
            ),
          ],
        ),
      ),
    );
  }
}
