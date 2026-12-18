import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de l'encaissement (maquette 16) : ×, l'élève, sa classe et le
/// taux du jour.
class CollectHeader extends StatelessWidget {
  final AccountStudent student;
  final int? rateMicros;
  final bool mobileMoney;
  final bool narrow;
  final VoidCallback onClose;

  const CollectHeader({
    super.key,
    required this.student,
    required this.rateMicros,
    this.mobileMoney = false,
    required this.narrow,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = student.levelName ?? '';
    final rate = rateMicros;
    final meta = rate == null
        ? l10n.finCollectNoRate(level)
        : l10n.finCollectRate(
            level,
            MoneyFormat.amountOnly(Money(rate ~/ 10000, CurrencyCode.cdf)),
          );
    return Semantics(
      container: true,
      header: true,
      child: KubaBanner(
        stripe: false,
        goldFilet: true,
        child: Row(
          children: [
            IconButton.outlined(
              onPressed: onClose,
              tooltip: l10n.finCollectClose,
              icon: const Icon(Icons.close),
              color: AppColors.kubaBannerOn,
              style: IconButton.styleFrom(
                minimumSize: const Size.square(AppDimensions.minTouchTarget),
                side: const BorderSide(color: AppColors.kubaBannerOnFaint),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            PersonAvatar(
              firstName: student.firstName,
              lastName: student.lastName,
              personId: student.studentId,
              size: AppDimensions.finBillAccountAvatar,
              studentPhotoOf: student.studentId,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KubaBannerOvertitle(
                    mobileMoney
                        ? l10n.finCollectOvertitleMobile
                        : l10n.finCollectOvertitle,
                    caps: false,
                  ),
                  Text(
                    PersonNameFormat.full(
                      lastName: student.lastName,
                      surname: student.surname,
                      firstName: student.firstName,
                    ),
                    style: AppTypography.displayMedium.copyWith(
                      color: AppColors.kubaBannerOn,
                      fontSize: narrow
                          ? AppDimensions.feBannerTitleCompact
                          : AppDimensions.feBannerTitle,
                    ),
                  ),
                  Text(
                    meta,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.kubaBannerOnMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
