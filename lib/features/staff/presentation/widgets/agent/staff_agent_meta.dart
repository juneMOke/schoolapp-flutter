import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_seniority_text.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les repères sous le nom : matricule, contrat, ancienneté, téléphone,
/// commune.
class StaffAgentMeta extends StatelessWidget {
  final StaffAgentState state;
  final String today;

  const StaffAgentMeta({super.key, required this.state, required this.today});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final member = state.member!;
    final text = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    // Le numéro provisoire a pu être noté sur un papier : il se rappelle une
    // fois le vrai attribué.
    final former = member.staffNumber == null ? null : member.provisionalNumber;
    final seniority = staffSeniorityText(l10n, member.entryDate, today);
    final phone = member.phoneNumber?.trim() ?? '';
    final place = member.municipality?.trim() ?? '';
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          [
            member.displayNumber ?? l10n.staffNumberPending,
            if (former != null) '(${l10n.hrAgentFormerNumber(former)})',
          ].join(' '),
          style: text.copyWith(fontFamily: AppTypography.money.fontFamily),
        ),
        StaffContractBadge(kind: state.kindAt(today)),
        if (seniority != null) _item(Icons.history, seniority, text),
        if (phone.isNotEmpty)
          _item(Icons.call_outlined, PhoneNumberFormat.display(phone), text),
        if (place.isNotEmpty) _item(Icons.place_outlined, place, text),
      ],
    );
  }

  Widget _item(IconData icon, String value, TextStyle style) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: AppColors.orDoux),
      const SizedBox(width: AppSpacing.xs),
      Flexible(child: Text(value, style: style)),
    ],
  );
}
