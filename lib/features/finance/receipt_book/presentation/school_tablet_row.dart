import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/status_badge.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une tablette du registre : code de caisse, nom, dates, état, et le geste
/// « Révoquer » tant qu'elle est en service. Le geste passe sous le texte
/// sur un téléphone.
class SchoolTabletRow extends StatelessWidget {
  final SchoolTablet tablet;
  final bool isOwn;
  final bool revoking;

  /// `null` : révoquée, ou une autre révocation est en cours.
  final VoidCallback? onRevoke;

  const SchoolTabletRow({
    super.key,
    required this.tablet,
    required this.isOwn,
    required this.revoking,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.schoolTabletName(tablet.code, tablet.label),
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.financeInk,
              ),
            ),
            if (isOwn)
              StatusBadge(
                key: const ValueKey('school-tablet-own'),
                icon: Icons.phone_android_rounded,
                label: l10n.schoolTabletThisOne,
                color: AppColors.bleuArdoise,
                size: StatusBadgeSize.small,
              ),
            tablet.isActive
                ? StatusBadge(
                    icon: Icons.check_circle_outline,
                    label: l10n.schoolTabletActive,
                    color: AppColors.success,
                    size: StatusBadgeSize.small,
                  )
                : StatusBadge(
                    icon: Icons.block_rounded,
                    label: l10n.schoolTabletRevokedBadge,
                    color: AppColors.error,
                    size: StatusBadgeSize.small,
                  ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _dates(l10n),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    final action = onRevoke == null && !revoking
        ? null
        : ReaderButton(
            label: l10n.schoolTabletRevokeAction,
            icon: Icons.block_rounded,
            tone: ReaderButtonTone.dangerOutline,
            height: AppDimensions.finReceiptSmallButton,
            onPressed: revoking ? null : onRevoke,
            busy: revoking,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth < AppBreakpoints.dataTableCardsMax;
          if (action == null) return identity;
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                identity,
                const SizedBox(height: AppSpacing.sm),
                action,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: AppSpacing.md),
              action,
            ],
          );
        },
      ),
    );
  }

  String _dates(AppLocalizations l10n) {
    final enrolled = tablet.enrolledAt?.toLocal();
    final revoked = tablet.revokedAt?.toLocal();
    if (revoked != null) return l10n.schoolTabletRevokedOn(revoked);
    if (enrolled != null) return l10n.schoolTabletEnrolledOn(enrolled);
    return '';
  }
}
