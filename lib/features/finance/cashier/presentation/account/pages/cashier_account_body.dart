import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/bloc/cashier_account_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_flash.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_tones.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_banner.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_breadcrumb.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_fees_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_payments_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_refund_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_states.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_status_panel.dart';

/// Les gestes du compte, tenus par la page.
class AccountActions {
  final VoidCallback back;
  final VoidCallback retry;
  final ValueChanged<String> call;

  /// `null` : le geste s'éteint (droit, session en lecture seule, hors ligne).
  final VoidCallback? collect;
  final VoidCallback? collectLate;
  final VoidCallback? statement;
  final ValueChanged<AccountFee> openFee;
  final ValueChanged<AccountPayment> openPayment;

  const AccountActions({
    required this.back,
    required this.retry,
    required this.call,
    this.collect,
    this.collectLate,
    this.statement,
    required this.openFee,
    required this.openPayment,
  });
}

/// Le compte de l'élève (R4) : fil d'Ariane, bandeau, « Où en est… », frais,
/// derniers paiements ; sinon le fantôme ou l'erreur (§5).
class CashierAccountBody extends StatelessWidget {
  final CashierAccountState state;
  final DateTime today;
  final AccountActions actions;

  /// Ce qui vient de changer, à faire clignoter ; `null` : rien.
  final AccountFlash? flash;

  const CashierAccountBody({
    super.key,
    required this.state,
    required this.today,
    required this.actions,
    this.flash,
  });

  @override
  Widget build(BuildContext context) {
    final account = state.account;
    final overview = state.overview;
    // Sous 760, le compte est un volet plein écran : le bouton retour du
    // bandeau suffit, sans fil d'Ariane (maquette 360).
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final Widget crumb = narrow
        ? const SizedBox.shrink()
        : AccountBreadcrumb(
            levelName: account?.student.levelName,
            student: account?.student,
            onBack: actions.back,
          );
    if (state.status == CashierAccountStatus.loading || account == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          crumb,
          if (state.status == CashierAccountStatus.failure)
            AccountErrorState(
              failure: state.failure,
              onRetry: actions.retry,
              onBack: actions.back,
            )
          else
            const AccountLoadingState(),
        ],
      );
    }
    final keys = [for (final f in account.fees) f.key];
    Color feeColor(String? key) => AccountTones.of(keys, key);
    final blocks = <Widget>[
      AccountBanner(
        account: account,
        overview: overview!,
        usdToCdf: state.usdToCdf,
        onBack: actions.back,
        onCall: actions.call,
        onCollect: actions.collect,
        onStatement: actions.statement,
      ),
      AccountStatusPanel(
        firstName: PersonNameFormat.given(account.student.firstName),
        overview: overview,
        today: today,
        feeColor: feeColor,
        onCollectLate: actions.collectLate,
      ),
      if (account.refundsDue.withoutZeros.isNotEmpty)
        AccountRefundPanel(refundsDue: account.refundsDue),
      // Recette du 23/12 : les derniers paiements d'abord, puis les frais.
      AccountPaymentsPanel(
        payments: account.payments,
        today: today,
        feeColor: feeColor,
        onOpen: actions.openPayment,
        flash: flash,
      ),
      AccountFeesPanel(
        fees: account.fees,
        today: today,
        feeColor: feeColor,
        onOpenFee: actions.openFee,
        flash: flash,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        crumb,
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          blocks[i],
        ],
      ],
    );
  }
}
