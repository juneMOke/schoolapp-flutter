import 'dart:math';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/account_overview.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_due_row.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_late_badge.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D4 : « Où en est {prénom} ? ». En retard : combien de paiements, ce
/// qui est à régler maintenant, les tranches échues et « Encaisser ces
/// retards ». Ensuite les deux prochaines échéances. Soldé : le merci au
/// parent, sous un badge qui rebondit (M6).
class AccountStatusPanel extends StatelessWidget {
  final String firstName;
  final AccountOverview overview;
  final DateTime today;

  /// Couleur de la bande d'un frais (`AccountTones.fee`, par clé de frais).
  final Color Function(String feeKey) feeColor;
  final VoidCallback? onCollectLate;

  const AccountStatusPanel({
    super.key,
    required this.firstName,
    required this.overview,
    required this.today,
    required this.feeColor,
    required this.onCollectLate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final late = overview.standing == AccountStanding.late;
    final settled = overview.standing == AccountStanding.settled;
    final tone = late ? AppColors.error : AppColors.vertSavane;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.finBillRowInset),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        // Le rose de l'angle s'efface vers la droite (maquette).
        gradient: late
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.finBillLeftWash, AppColors.surfaceRaised],
                stops: [0, 1 / 2],
              )
            : null,
        boxShadow: AppElevation.shadowCard,
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        border: Border.all(
          color: late
              ? AppColors.finBillAccountLateBorder
              : AppColors.feeStatusPaidBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _badge(late, settled, tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _head(l10n, late, settled, tone)),
            ],
          ),
          if (late) ...[
            const SizedBox(height: AppSpacing.md),
            for (final d in overview.late) ...[
              AccountDueRow(
                title: _titleOf(l10n, d),
                detail: _lateDetail(l10n, d),
                amount: AccountText.money(
                  d.installment.remainingCents,
                  d.installment.currency,
                ),
                edge: feeColor(d.fee.key),
                late: true,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(
                onPressed: onCollectLate,
                icon: const Icon(
                  Icons.payments_outlined,
                  size: AppDimensions.kubaBannerActionIcon,
                ),
                label: Text(l10n.finBillAccountCollectLate),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terreCuite,
                  foregroundColor: AppColors.textOnDark,
                  minimumSize: const Size(0, AppDimensions.finBillButton),
                  visualDensity: VisualDensity.standard,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  textStyle: AppTypography.finance.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          if (overview.upcoming.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _upcomingHead(l10n),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, box) {
                final stacked = box.maxWidth < AppBreakpoints.dataTableCardsMax;
                final cards = [
                  for (final d in overview.upcoming)
                    AccountDueRow(
                      title: _titleOf(l10n, d),
                      detail: _upcomingDetail(l10n, d),
                      amount: AccountText.money(
                        d.installment.remainingCents,
                        d.installment.currency,
                      ),
                      edge: feeColor(d.fee.key),
                    ),
                ];
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final c in cards) ...[
                        c,
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  );
                }
                // Un tiers de la largeur chacune, sous les tuiles du bandeau.
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < max(cards.length, 3); i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: i < cards.length
                            ? cards[i]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _badge(bool late, bool settled, Color tone) {
    final icon = AccountStateSquare(
      icon: late ? Icons.error_outline : Icons.verified_outlined,
      ink: tone,
      soft: late ? AppColors.gestureDangerSoft : AppColors.finDashFeePaidFill,
    );
    // M6 : en retard, la pastille pulse ; soldé, le badge rebondit.
    if (late) return AccountLateBadge(child: icon);
    if (settled) {
      return EtBump(
        trigger: settled,
        playOnFirstBuild: true,
        from: AppDimensions.finBillSealFrom,
        peak: AppDimensions.finBillSealPeak,
        duration: AppMotion.cascade,
        child: icon,
      );
    }
    return icon;
  }

  Widget _head(AppLocalizations l10n, bool late, bool settled, Color tone) {
    final title = late
        ? l10n.finBillAccountLateCount(firstName, overview.late.length)
        : settled
        ? l10n.finBillAccountSettled
        : l10n.finBillAccountNoLate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.finBillAccountWhere(firstName),
          style: AppTypography.labelSmall.copyWith(
            color: tone,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          title,
          // Le titre en Lora, à la taille d'un titre de bloc (maquette).
          style: AppTypography.serifTitle.copyWith(
            color: AppColors.financeInk,
            fontSize: AppTypography.titleLarge.fontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (late) ...[
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              style: AppTypography.finance.copyWith(
                color: AppColors.textSecondary,
              ),
              children: [
                TextSpan(text: l10n.finBillAccountDueNowLabel),
                TextSpan(
                  text: AccountText.bag(overview.dueNow, l10n),
                  style: const TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: l10n.finBillAccountDueNowTail),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _upcomingHead(AppLocalizations l10n) => Row(
    children: [
      const Icon(
        Icons.event_outlined,
        size: AppDimensions.detailMiniIconSize,
        color: AppColors.textSecondary,
      ),
      const SizedBox(width: AppSpacing.xs),
      Flexible(
        child: Text(
          l10n.finBillAccountUpcoming,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ],
  );

  /// « Frais de scolarité · tranche 1 » ; le nom seul pour une échéance
  /// unique.
  static String _titleOf(AppLocalizations l10n, AccountDue d) {
    if (d.fee.installments.length < 2) return d.fee.name;
    final rank =
        d.installment.rank ?? d.fee.installments.indexOf(d.installment) + 1;
    return '${d.fee.name} · ${l10n.finBillAccountInstallment(rank).toLowerCase()}';
  }

  /// « Attendue le 20 août · depuis 16 jours · 24 000 FC déjà versés ».
  static String _lateDetail(AppLocalizations l10n, AccountDue d) => [
    l10n.finBillAccountLateSince(_dayOf(l10n, d), d.daysLate),
    if (d.installment.paidCents > 0)
      l10n.finBillAccountAlreadyPaid(
        AccountText.money(d.installment.paidCents, d.installment.currency),
      ),
  ].join(' · ');

  static String _dayOf(AppLocalizations l10n, AccountDue d) {
    final day = AccountText.dayOf(d.installment.dueAt);
    return day == null
        ? l10n.finBillAccountNoDueDate
        : AccountText.shortDay(day, l10n);
  }

  String _upcomingDetail(AppLocalizations l10n, AccountDue d) {
    final day = AccountText.dayOf(d.installment.dueAt);
    if (day == null) return l10n.finBillAccountNoDueDate;
    return l10n.finBillAccountUpcomingWhen(
      AccountText.shortDay(day, l10n),
      AccountText.until(day, today, l10n),
    );
  }
}
