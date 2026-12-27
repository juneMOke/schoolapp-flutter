import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/swipe_to_mark.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un agent « à pointer ». Passé la tolérance, « Arrivé » devient ocre et dit
/// « en retard », au lecteur d'écran aussi.
class ToMarkRow extends StatelessWidget {
  final StaffDayRow row;
  final bool late;
  final bool frozen;
  final bool canEdit;
  final bool compact;

  /// Le pointage est écrit, la ligne s'en va.
  final bool leaving;

  /// Par où passe chaque geste de la ligne, pour que son départ s'anime.
  final Future<void> Function(Future<bool> Function() gesture) point;

  const ToMarkRow({
    super.key,
    required this.row,
    required this.late,
    required this.frozen,
    required this.canEdit,
    required this.compact,
    required this.leaving,
    required this.point,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = RegisterGestures(context, row, frozen: frozen);
    final name = row.member.displayName;
    Future<void> arrive() => point(gestures.arrive);
    Future<void> askAbsent() => point(gestures.askAbsent);
    final arrivedColor = late
        ? AppColors.presenceMarkLate
        : AppColors.presenceMarkPresent;
    final absent = Tooltip(
      message: l10n.hrPresRegMarkAbsentA11y(name),
      child: OutlinedButton(
        onPressed: () => unawaited(askAbsent()),
        style: _style(
          background: AppColors.surfaceRaised,
          ink: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.border),
        ),
        child: _content(Icons.close, compact ? null : l10n.hrPresRegMarkAbsent),
      ),
    );
    final arrived = Semantics(
      button: true,
      label: late
          ? l10n.hrPresRegMarkArrivedLateA11y(name)
          : l10n.hrPresRegMarkArrivedA11y(name),
      onTap: () => unawaited(arrive()),
      excludeSemantics: true,
      child: FilledButton(
        onPressed: () => unawaited(arrive()),
        style: _style(background: arrivedColor, ink: AppColors.textOnDark),
        child: _content(
          Icons.login_rounded,
          !late
              ? l10n.hrPresRegMarkArrived
              : compact
              ? l10n.hrPresRegMarkLateShort
              : l10n.hrPresRegMarkArrivedLate,
        ),
      ),
    );
    return SwipeToMark(
      enabled: compact && canEdit,
      rightLabel: late
          ? l10n.hrPresRegMarkLateShort
          : l10n.presenceMarkStatusPresent,
      leftLabel: l10n.hrPresRegMarkAbsent,
      rightColor: arrivedColor,
      onRight: arrive,
      onLeft: askAbsent,
      leaving: leaving,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.md : AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            PersonAvatar(
              firstName: row.member.firstName,
              lastName: row.member.lastName,
              personId: row.member.id,
              size: compact
                  ? AppDimensions.hrPresRegAvatarSmall
                  : AppDimensions.hrPresRegAvatar,
            ),
            SizedBox(width: compact ? AppSpacing.sm : AppSpacing.md),
            Expanded(child: _identity(l10n, name)),
            const SizedBox(width: AppSpacing.sm),
            absent,
            const SizedBox(width: AppSpacing.sm),
            arrived,
          ],
        ),
      ),
    );
  }

  /// Le nom entier, sur deux lignes s'il le faut : à 360, un nom coupé ne
  /// permet pas de savoir qui l'on pointe.
  Widget _identity(AppLocalizations l10n, String name) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w600,
        ),
      ),
      Text(
        [
          ?row.member.jobTitle,
          if (row.isHourly) l10n.hrPresRegHourly,
          if (!row.hasContract) l10n.hrPresRegNoContract,
        ].join(' · '),
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
      ),
    ],
  );

  static Widget _content(IconData icon, String? label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: AppSpacing.lg),
      if (label != null) ...[
        const SizedBox(width: AppSpacing.tight),
        Text(label),
      ],
    ],
  );

  ButtonStyle _style({
    required Color background,
    required Color ink,
    BorderSide side = BorderSide.none,
  }) => ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(background),
    foregroundColor: WidgetStatePropertyAll(ink),
    side: WidgetStatePropertyAll(side),
    textStyle: WidgetStatePropertyAll(
      AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
    ),
    minimumSize: const WidgetStatePropertyAll(
      Size(AppDimensions.minTouchTarget, AppDimensions.minTouchTarget),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: AppSpacing.md),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: AppRadius.brMd),
    ),
  );
}
