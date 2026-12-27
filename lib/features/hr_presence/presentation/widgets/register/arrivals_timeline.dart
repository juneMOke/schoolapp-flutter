import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/register/arrivals_board.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrival_line.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrivals_motion.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arriving_row.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Arrivés » : la chronologie, par moment puis par heure.
class ArrivalsTimeline extends StatelessWidget {
  final ArrivalsBoard board;
  final ClockTime start;
  final bool frozen;

  /// Faux sur un jour validé ou sans droit : les heures se lisent, les gestes
  /// disparaissent.
  final bool canEdit;
  final bool compact;
  final ArrivalsMotion motion;

  /// Le délai d'une ligne à l'ouverture de l'écran ; `null` ensuite.
  final Duration Function(int index)? arrival;

  const ArrivalsTimeline({
    super.key,
    required this.board,
    required this.start,
    required this.frozen,
    required this.canEdit,
    required this.compact,
    required this.motion,
    required this.arrival,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var index = 0;
    return RegisterPanel(
      icon: Icons.login_rounded,
      title: l10n.hrPresRegArrived,
      count: board.arrivedCount,
      color: AppColors.presenceMarkPresent,
      soft: AppColors.presenceMarkPresentSoft,
      child: board.arrivals.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                l10n.hrPresRegNobodyYet,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final group in board.arrivals) ...[
                    _MomentHeading(switch (group.moment) {
                      ArrivalMoment.beforeStart => l10n.hrPresRegBeforeStart(
                        start.wire,
                      ),
                      ArrivalMoment.tolerated => l10n.hrPresRegTolerated,
                      ArrivalMoment.late => l10n.hrPresRegLateGroup,
                    }),
                    for (final row in group.rows)
                      ArrivingRow(
                        key: ValueKey(row.member.id),
                        id: row.member.id,
                        status: row.status,
                        landed: motion.hasLanded(row.member.id),
                        delay: arrival?.call(index++) ?? Duration.zero,
                        child: ArrivalLine(
                          row: row,
                          frozen: frozen,
                          canEdit: canEdit,
                          compact: compact,
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _MomentHeading extends StatelessWidget {
  final String label;

  const _MomentHeading(this.label);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: AppDimensions.hrPresRegHourWidth + AppSpacing.sm,
      top: AppSpacing.xs,
      bottom: AppSpacing.xs,
    ),
    child: Row(
      children: [
        Semantics(
          header: true,
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMutedAa,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Expanded(child: Divider(height: 1, color: AppColors.border)),
      ],
    ),
  );
}
