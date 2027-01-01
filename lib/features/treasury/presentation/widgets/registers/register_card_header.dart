import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/balance_sparkline.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/register_band.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'une carte de caisse : ce qu'elle détient — le déclaré si elle
/// est clôturée aujourd'hui, l'attendu sinon (le serveur l'a déjà choisi :
/// `balanceInCents`).
class RegisterCardHeader extends StatelessWidget {
  final RegisterConfig config;
  final bool isNew;

  const RegisterCardHeader({
    super.key,
    required this.config,
    required this.isNew,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final register = config.register;
    return RegisterBand(
      name: register.name,
      currency: register.currency,
      pill: isNew ? RegisterPill(l10n.treasuryBadgeNew) : null,
      amount: TreasuryRollingAmount(
        cents: config.balanceInCents,
        currency: register.currency,
        style: AppTextStyles.moneyTabular.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: AppDimensions.treasuryConfigAmountSize,
          height: 1.1,
          color: DashboardTones.inkValeur,
        ),
      ),
      subline: _subline(l10n),
      // Une caisse neuve n'a pas encore de courbe.
      chart: config.last8Days.length > 1
          ? BalanceSparkline(
              days: config.last8Days,
              size: const Size(
                AppDimensions.treasuryConfigSparklineWidth,
                AppDimensions.treasuryConfigSparklineHeight,
              ),
            )
          : null,
    );
  }

  String _subline(AppLocalizations l10n) {
    final closure = config.todayClosure;
    if (closure == null || !closure.locksRegister) {
      return l10n.treasuryHeldToday;
    }
    final time = TreasuryFormat.time(closure.closedAt);
    if (closure.gapInCents == 0) return l10n.treasuryDeclaredAt(time);
    return l10n.treasuryDeclaredAtWithGap(
      time,
      TreasuryFormat.signedMoney(closure.gapInCents, config.register.currency),
    );
  }
}
