import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrival_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'heure, le point sur le fil, et la carte de l'agent.
class ArrivalLine extends StatelessWidget {
  final StaffDayRow row;
  final bool frozen;
  final bool canEdit;
  final bool compact;

  const ArrivalLine({
    super.key,
    required this.row,
    required this.frozen,
    required this.canEdit,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = RegisterGestures(context, row, frozen: frozen);
    final tone = PresenceTone.of(row.status);
    final hour = row.record?.arrival?.wire ?? '—';
    final hourText = Text(
      hour,
      textAlign: TextAlign.end,
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w700,
      ),
    );
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: AppDimensions.hrPresRegHourWidth,
            child: canEdit
                ? Tooltip(
                    message: l10n.hrPresRegFixTime,
                    child: Semantics(
                      button: true,
                      label: '$hour, ${l10n.hrPresRegFixTime}',
                      excludeSemantics: true,
                      onTap: () => unawaited(gestures.editArrival()),
                      child: InkWell(
                        onTap: () => unawaited(gestures.editArrival()),
                        borderRadius: AppRadius.brSm,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppDimensions.minTouchTarget,
                          ),
                          child: Center(child: hourText),
                        ),
                      ),
                    ),
                  )
                : Center(child: hourText),
          ),
          const SizedBox(width: AppSpacing.sm),
          _Thread(color: tone.color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ArrivalCard(
              row: row,
              gestures: gestures,
              canEdit: canEdit,
              compact: compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _Thread extends StatelessWidget {
  final Color color;

  const _Thread({required this.color});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppDimensions.hrPresRegDot,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const VerticalDivider(color: AppColors.border, thickness: 2),
        Container(
          width: AppDimensions.hrPresRegDot,
          height: AppDimensions.hrPresRegDot,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ],
    ),
  );
}
