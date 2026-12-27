import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_reminder.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/morning_board.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les noms du matin : les quatre premiers « Pas encore là », le renvoi vers
/// le registre pour les autres, et les retardataires en pastilles.
class MorningPeople extends StatelessWidget {
  final MorningBoard board;
  final VoidCallback onRegister;

  const MorningPeople({
    super.key,
    required this.board,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waiting = board.waiting;
    final others = waiting.length - MorningBoard.shownWaiting;
    final late = board.late;
    final heading = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (waiting.isEmpty)
          Text(
            l10n.hrPresDashAllMarked,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.presenceMarkPresentInk,
              fontWeight: FontWeight.w600,
            ),
          )
        else ...[
          Text(l10n.hrPresDashNotHereYet, style: heading),
          for (final row in waiting.take(MorningBoard.shownWaiting))
            _WaitingRow(member: row.member),
          if (others > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: onRegister,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.bleuArdoise,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  textStyle: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(l10n.hrPresDashOthersInRegister(others)),
              ),
            ),
        ],
        if (late.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.hrPresDashLate, style: heading),
          const SizedBox(height: AppSpacing.tight),
          Wrap(
            spacing: AppSpacing.tight,
            runSpacing: AppSpacing.tight,
            children: [for (final row in late) _lateChip(l10n, row)],
          ),
        ],
      ],
    );
  }

  static Widget _lateChip(AppLocalizations l10n, StaffDayRow row) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: AppColors.presenceMarkLateSoft,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: AppColors.presenceMarkLateBorder),
    ),
    child: Text(
      switch (row.record?.arrival?.wire) {
        null => row.member.displayName,
        final time => l10n.hrPresDashLateChip(row.member.displayName, time),
      },
      style: AppTypography.labelMedium.copyWith(
        color: AppColors.presenceMarkLateInk,
      ),
    ),
  );
}

/// Un agent attendu. Appeler et écrire, sur un téléphone seulement : une
/// tablette n'a le plus souvent pas de carte SIM.
class _WaitingRow extends StatelessWidget {
  final StaffMember member;

  const _WaitingRow({required this.member});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = member.displayName;
    final raw = member.phoneNumber;
    final phone =
        MediaQuery.sizeOf(context).shortestSide <
                AppBreakpoints.dataTableCardsMax &&
            raw != null &&
            PhoneNumberFormat.isValid(raw)
        ? PhoneNumberFormat.canonicalE164(raw)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.tight,
      ),
      child: Row(
        children: [
          PersonAvatar(
            firstName: member.firstName,
            lastName: member.lastName,
            personId: member.id,
            size: AppDimensions.hrPresDashAvatar,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.finance.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (member.jobTitle?.trim() case final job? when job.isNotEmpty)
                  Text(
                    job,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
              ],
            ),
          ),
          if (phone != null) ...[
            _action(
              context,
              Icons.phone_outlined,
              l10n.hrPresDashCall(name, PhoneNumberFormat.display(phone)),
              Uri(scheme: 'tel', path: phone),
            ),
            _action(
              context,
              Icons.chat_bubble_outline_rounded,
              l10n.hrPresDashText(name),
              Uri(scheme: 'sms', path: phone),
            ),
          ],
        ],
      ),
    );
  }

  static Future<void> _launch(BuildContext context, Uri uri) async {
    if (await HrPresenceReminder.open(uri) || !context.mounted) return;
    AppSnackBar.showWarning(
      context,
      AppLocalizations.of(context)!.hrPresDashNoPhoneApp,
    );
  }

  Widget _action(BuildContext context, IconData icon, String label, Uri uri) =>
      SizedBox.square(
        dimension: AppDimensions.minTouchTarget,
        child: IconButton(
          tooltip: label,
          padding: EdgeInsets.zero,
          onPressed: () => unawaited(_launch(context, uri)),
          icon: Container(
            width: AppDimensions.hrPresDashRoundAction,
            height: AppDimensions.hrPresDashRoundAction,
            decoration: const BoxDecoration(
              color: AppColors.finFeesDateSoft,
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(icon, size: AppSpacing.lg, color: AppColors.financeInk),
          ),
        ),
      );
}
