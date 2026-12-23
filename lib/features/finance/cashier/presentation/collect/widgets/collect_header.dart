import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_kuba_head.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de l'encaissement (maquette 16) : ×, l'élève, sa classe et le
/// taux du jour.
class CollectHeader extends StatelessWidget {
  final AccountStudent student;
  final int? rateMicros;
  final bool narrow;

  /// Une correction : le jour du versement d'origine, dont elle garde le taux.
  final DateTime? correctedDay;
  final VoidCallback onClose;

  const CollectHeader({
    super.key,
    required this.student,
    required this.rateMicros,
    required this.narrow,
    required this.onClose,
    this.correctedDay,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = student.levelName ?? '';
    final rate = rateMicros;
    final meta = rate == null
        ? l10n.finCollectNoRate(level)
        : _rate(
            l10n,
            level,
            MoneyFormat.amountOnly(Money(rate ~/ 10000, CurrencyCode.cdf)),
          );
    return Semantics(
      container: true,
      header: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: AppRadius.brCard,
          boxShadow: AppElevation.shadowCard,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.brCard,
          child: CollectKubaHead(
            filet: true,
            child: Row(
              children: [
                CollectKubaClose(
                  tooltip: correctedDay == null
                      ? l10n.finCollectClose
                      : l10n.finCorrectClose,
                  onPressed: onClose,
                ),
                const SizedBox(width: AppSpacing.md),
                PersonAvatar(
                  firstName: student.firstName,
                  lastName: student.lastName,
                  personId: student.studentId,
                  size: AppDimensions.finCollectAvatar,
                  studentPhotoOf: student.studentId,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _identity(l10n, meta)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _rate(AppLocalizations l10n, String level, String rate) =>
      switch (correctedDay) {
        final day? => l10n.finCorrectRate(
          level,
          AccountText.shortDay(day, l10n),
          rate,
        ),
        null => l10n.finCollectRate(level, rate),
      };

  Widget _identity(AppLocalizations l10n, String meta) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      KubaBannerOvertitle(
        correctedDay == null
            ? l10n.finCollectOvertitle
            : l10n.paymentCorrectionCorrectEyebrow,
        caps: false,
      ),
      Text(
        PersonNameFormat.full(
          lastName: student.lastName,
          surname: student.surname,
          firstName: student.firstName,
        ),
        style: CollectLook.serif(
          AppColors.kubaBannerOn,
          narrow
              ? AppDimensions.finCollectNameCompact
              : AppDimensions.finCollectName,
        ),
      ),
      Text(
        meta,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.kubaBannerOnMuted,
        ),
      ),
    ],
  );
}
