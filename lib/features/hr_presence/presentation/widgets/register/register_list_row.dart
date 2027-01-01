import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_identity.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_detail.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/status_segment.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/status_wave.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';

/// Un agent de la liste détaillée : son nom et ses heures, son statut, son
/// retard et sa justification — en colonnes, ou empilés au téléphone.
class RegisterListRow extends StatelessWidget {
  final StaffDayRow row;
  final bool frozen;
  final bool stacked;

  const RegisterListRow({
    super.key,
    required this.row,
    required this.frozen,
    required this.stacked,
  });

  @override
  Widget build(BuildContext context) {
    final gestures = RegisterGestures(context, row, frozen: frozen);
    final tone = PresenceTone.of(row.status);
    final marked = row.status != PresenceStatus.none;
    final segment = StatusSegment(
      agent: row.member.displayName,
      selected: row.status,
      onChoose: gestures.choose,
    );
    final identity = RegisterIdentity(row: row, gestures: gestures);
    final detail = RegisterListDetail(row: row, gestures: gestures);
    return Container(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            width: AppSpacing.xs,
            color: marked ? tone.color : Colors.transparent,
          ),
        ),
        gradient: !marked
            ? null
            : LinearGradient(
                colors: [tone.soft, tone.soft.withValues(alpha: 0)],
                stops: const [0, 0.25],
              ),
      ),
      child: StatusWave(
        status: row.status,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppDimensions.minTouchTarget,
                      ),
                      child: identity,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    segment,
                    if (row.status.isIncident ||
                        row.sync == RecordSyncState.failed ||
                        detail.showsHours) ...[
                      const SizedBox(height: AppSpacing.sm),
                      detail,
                    ],
                  ],
                )
              : Row(
                  children: [
                    Expanded(flex: 5, child: identity),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: AppDimensions.hrPresRegStatusColumn,
                      child: segment,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(flex: 4, child: detail),
                  ],
                ),
        ),
      ),
    );
  }
}
