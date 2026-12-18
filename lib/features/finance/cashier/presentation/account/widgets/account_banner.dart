import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tile.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/account_overview.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D3 : qui est l'élève, son tuteur (« Appeler »), les trois totaux par
/// devise (coût, déjà payé, reste) et les deux gestes du compte. Les montants
/// défilent jusqu'à leur valeur à l'ouverture (M3).
class AccountBanner extends StatelessWidget {
  final CashierAccount account;
  final AccountOverview overview;
  final ExchangeRate? usdToCdf;
  final VoidCallback? onBack;
  final ValueChanged<String> onCall;
  final VoidCallback? onCollect;
  final VoidCallback? onStatement;

  const AccountBanner({
    super.key,
    required this.account,
    required this.overview,
    required this.usdToCdf,
    required this.onBack,
    required this.onCall,
    required this.onCollect,
    required this.onStatement,
  });

  /// Dollars puis francs, toujours tous les deux : « 0 FC » se lit (D3).
  static const _currencies = [CurrencyCode.usd, CurrencyCode.cdf];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final percent = overview.paidPercent(usdToCdf);
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < AppBreakpoints.detailCompactMax;
        final tiles = [
          _tile(
            l10n.finBillAccountCost,
            overview.cost,
            l10n.finBillAccountCostDetail,
            Icons.receipt_long_outlined,
            AppColors.kubaBannerOnMuted,
            AppColors.bleuArdoiseSoft,
          ),
          _tile(
            l10n.finBillAccountPaid,
            overview.paid,
            percent == null ? null : l10n.finBillAccountPaidPercent(percent),
            Icons.check_circle_outline,
            AppColors.feeStatusPaidOnDark,
            AppColors.feeStatusPaidOnDark,
          ),
          _tile(
            l10n.finBillAccountRemaining,
            overview.remaining,
            l10n.finBillAccountRemainingDetail,
            Icons.schedule,
            AppColors.finBillAccountRemainingOnDark,
            AppColors.finBillAccountRemainingOnDark,
          ),
        ];
        return Semantics(
          container: true,
          header: true,
          child: KubaBanner(
            stripe: false,
            goldFilet: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _identity(context, l10n, narrow),
                const SizedBox(height: AppSpacing.lg),
                // Sous 760 : deux tuiles par rangée (maquette 360).
                for (final row in _rows(tiles, narrow ? 2 : 3)) ...[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < (narrow ? 2 : 3); i++) ...[
                          if (i > 0)
                            SizedBox(
                              width: narrow ? AppSpacing.sm : AppSpacing.md,
                            ),
                          Expanded(
                            child: i < row.length
                                ? row[i]
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (narrow) const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
                _actions(l10n, narrow),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _identity(BuildContext context, AppLocalizations l10n, bool narrow) {
    final s = account.student;
    final name = PersonNameFormat.full(
      lastName: s.lastName,
      surname: s.surname,
      firstName: s.firstName,
    );
    final meta = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    final guardian = [
      ?account.guardianName,
      if (account.guardianPhone case final p?) PhoneNumberFormat.display(p),
    ].join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (onBack case final back?) ...[
          IconButton.outlined(
            onPressed: back,
            tooltip: l10n.finBillAccountBack,
            icon: const Icon(Icons.arrow_back),
            color: AppColors.kubaBannerOn,
            style: IconButton.styleFrom(
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
              side: const BorderSide(color: AppColors.kubaBannerOnFaint),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        PersonAvatar(
          firstName: s.firstName,
          lastName: s.lastName,
          personId: s.studentId,
          size: AppDimensions.finBillAccountAvatar,
          studentPhotoOf: s.studentId,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KubaBannerOvertitle(
                l10n.finBillAccountOvertitle(s.levelName ?? ''),
                caps: false,
              ),
              Text(
                name,
                style: AppTypography.displayMedium.copyWith(
                  color: AppColors.kubaBannerOn,
                  fontSize: narrow
                      ? AppDimensions.feBannerTitleCompact
                      : AppDimensions.feBannerTitle,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (s.matricule case final m?)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs / 2,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.kubaBannerTile,
                        borderRadius: AppRadius.brSm,
                      ),
                      child: Text(
                        m,
                        style: AppTextStyles.identifier.copyWith(
                          color: AppColors.kubaBannerOnMuted,
                        ),
                      ),
                    ),
                  if (guardian.isNotEmpty) Text(guardian, style: meta),
                  if (account.guardianPhone case final phone?)
                    FilledButton.icon(
                      onPressed: () => onCall(phone),
                      icon: const Icon(Icons.call_outlined),
                      label: Text(l10n.finBillAccountCall),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.vertSavane,
                        foregroundColor: AppColors.textOnDark,
                        minimumSize: const Size(
                          0,
                          AppDimensions.minTouchTarget,
                        ),
                        textStyle: AppTypography.labelMedium,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(
    String label,
    MoneyBag bag,
    String? detail,
    IconData icon,
    Color labelColor,
    Color edge,
  ) => KubaBannerTile(
    label: label,
    values: [
      for (final c in _currencies)
        AccountText.money(bag.amountIn(c)?.amountInCents ?? 0, c),
    ],
    detail: detail,
    icon: icon,
    labelColor: labelColor,
    edge: edge,
    valueBuilder: (i, style) {
      final currency = _currencies[i];
      final cents = bag.amountIn(currency)?.amountInCents ?? 0;
      return EtCountUp(
        value: cents,
        // Un montant rond défile par unités entières : pas de centimes qui
        // clignotent en route.
        format: (v) => AccountText.money(
          cents % 100 == 0 ? (v / 100).round() * 100 : v.round(),
          currency,
        ),
        // Une devise à zéro s'estompe (« 0 FC », maquette).
        style: cents == 0
            ? style.copyWith(color: AppColors.kubaBannerOnFaint)
            : style,
      );
    },
  );

  static List<List<Widget>> _rows(List<Widget> tiles, int perRow) => [
    for (var i = 0; i < tiles.length; i += perRow)
      tiles.sublist(i, (i + perRow).clamp(0, tiles.length)),
  ];

  Widget _actions(AppLocalizations l10n, bool narrow) {
    final collect = KubaBannerAction(
      label: l10n.finBillAccountCollect,
      icon: Icons.add,
      primary: true,
      onPressed: onCollect,
    );
    final statement = KubaBannerAction(
      label: l10n.finBillAccountStatement,
      icon: Icons.description_outlined,
      onPressed: onStatement,
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          collect,
          const SizedBox(height: AppSpacing.sm),
          statement,
        ],
      );
    }
    return Row(children: [collect, const Spacer(), statement]);
  }
}
