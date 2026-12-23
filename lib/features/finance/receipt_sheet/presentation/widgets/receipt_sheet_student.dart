import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_button.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'élève du reçu : photo, classe avec la pastille de son cycle, payeur, et
/// « Compte de l'élève → » quand la fiche ne vient pas déjà de ce compte.
class ReceiptSheetStudent extends StatelessWidget {
  final ReceiptSheetModel model;
  final VoidCallback? onStudentAccount;

  const ReceiptSheetStudent({
    super.key,
    required this.model,
    this.onStudentAccount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = model;
    // La même teinte d'identité que sa ligne du journal.
    final avatar = PersonAvatar(
      firstName: m.firstName ?? '',
      lastName: (m.firstName ?? m.lastName) == null
          ? m.studentName
          : m.lastName ?? '',
      personId: m.studentId ?? m.studentName,
      studentPhotoOf: m.studentId,
      size: AppDimensions.finReceiptAvatar,
    );
    final onAccount = onStudentAccount;
    final account = onAccount == null
        ? null
        : ReceiptButton(
            label: l10n.finDashStudentAccount,
            icon: Icons.person_outline_rounded,
            trailing: Icons.arrow_forward_rounded,
            tone: ReceiptButtonTone.blueSoft,
            height: AppDimensions.finReceiptSmallButton,
            square: true,
            onPressed: onAccount,
          );
    return ReceiptSheetCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.finReceiptInset,
        vertical: AppSpacing.sm + 1,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final beside =
              account != null &&
              box.maxWidth >=
                  MediaQuery.textScalerOf(
                    context,
                  ).scale(AppDimensions.finReceiptAccountMin);
          return Row(
            children: [
              avatar,
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._texts(l10n),
                    if (account != null && !beside) ...[
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(width: double.infinity, child: account),
                    ],
                  ],
                ),
              ),
              if (beside) ...[const SizedBox(width: AppSpacing.sm), account],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _texts(AppLocalizations l10n) {
    final m = model;
    final place = [?m.classroom, ?m.levelGroup].join(' · ');
    final payer = m.payerName?.trim() ?? '';
    final small = AppTypography.labelSmall.copyWith(
      fontWeight: FontWeight.w400,
      color: AppColors.textMuted,
    );
    return [
      Text(
        m.studentName,
        style: AppTypography.titleSmall.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.25,
          color: AppColors.financeInk,
        ),
      ),
      if (place.isNotEmpty)
        Row(
          children: [
            Container(
              width: AppDimensions.finDashDot,
              height: AppDimensions.finDashDot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cycleColorForCode(m.levelGroup ?? m.classroom ?? ''),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                place,
                style: small.copyWith(color: AppColors.financeBodyInk),
              ),
            ),
          ],
        ),
      Text(
        payer.isEmpty ? l10n.finDashNoPayer : l10n.finDashPaidBy(payer),
        style: small,
      ),
    ];
  }
}
