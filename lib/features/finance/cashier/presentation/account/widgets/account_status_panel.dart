import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/account_overview.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_due_row.dart';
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
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: late ? AppColors.finBillAccountLateWash : AppColors.surface,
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
                detail: l10n.finBillAccountLateSince(
                  _dayOf(l10n, d),
                  d.daysLate,
                ),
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
                icon: const Icon(Icons.payments_outlined),
                label: Text(l10n.finBillAccountCollectLate),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terreCuite,
                  foregroundColor: AppColors.textOnDark,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                ),
              ),
            ),
          ],
          if (overview.upcoming.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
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
                return Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final c in cards)
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppDimensions.finBillAccountUpcomingMax,
                        ),
                        child: c,
                      ),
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
    final icon = Container(
      width: AppDimensions.finBillPanelIcon,
      height: AppDimensions.finBillPanelIcon,
      decoration: BoxDecoration(
        color: late ? AppColors.gestureDangerSoft : AppColors.feeStatusPaidSoft,
        borderRadius: AppRadius.brMd,
      ),
      child: Icon(
        late ? Icons.error_outline : Icons.verified_outlined,
        color: tone,
      ),
    );
    // M6 : en retard, la pastille pulse ; soldé, le badge rebondit.
    if (late) return EtPulse(trigger: overview.late.length, child: icon);
    if (settled) {
      return EtBump(trigger: settled, playOnFirstBuild: true, child: icon);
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
          style: AppTypography.labelMedium.copyWith(
            color: tone,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          title,
          // Le titre en Lora, à la taille d'un titre de bloc (maquette).
          style: AppTypography.displayMedium.copyWith(
            color: AppColors.textPrimary,
            fontSize: AppTypography.headlineMedium.fontSize,
          ),
        ),
        if (late) ...[
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              children: [
                TextSpan(text: l10n.finBillAccountDueNowLabel),
                TextSpan(
                  text: _bag(overview.dueNow),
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

  static String _bag(MoneyBag bag) => [
    for (final m in bag.withoutZeros.entries)
      AccountText.money(m.amountInCents, m.currency),
  ].join(' · ');
}
