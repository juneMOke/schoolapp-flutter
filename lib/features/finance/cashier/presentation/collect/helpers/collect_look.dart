import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que les blocs de l'encaissement partagent : l'encre d'une devise, les
/// cibles, les noms de frais.
abstract final class CollectLook {
  /// Dollars en bleu, francs en vert, partout sur la page.
  static Color ink(String currency) => currency == CurrencyCode.cdf
      ? AppColors.vertSavane
      : AppColors.bleuArdoise;

  /// Le texte de travail de la page : 13, gras ou non.
  static TextStyle text(Color ink, {FontWeight weight = FontWeight.w400}) =>
      AppTypography.bodySmall.copyWith(
        color: ink,
        fontSize: AppDimensions.finCollectStrong,
        fontWeight: weight,
      );

  /// Un titre en Lora, à la taille voulue.
  static TextStyle serif(Color ink, double size) => AppTypography.serifTitle
      .copyWith(color: ink, fontSize: size, fontWeight: FontWeight.w600);

  /// Le côté d'une cible : 48 dp au doigt ; [compact], la taille de la
  /// maquette, à la souris (poste Windows ou Linux).
  static double target(BuildContext context, double compact) =>
      pointerTarget(context, compact);

  /// « Frais de scolarité » ; « Frais de scolarité · tranche 3 » quand il ne
  /// reste que cette tranche.
  static String title(CollectLine l, AppLocalizations l10n) =>
      l.splits ? l.fee.name : trancheTitle(l.fee, l.installments.single, l10n);

  /// « Frais de scolarité · tranche 1 » ; le nom seul pour une échéance.
  /// Le libellé brut de la créance répète souvent le nom du frais (« Frais de
  /// scolarité — T1 ») : on nomme la tranche par son rang.
  static String trancheTitle(
    AccountFee fee,
    AccountInstallment i,
    AppLocalizations l10n,
  ) => fee.installments.length > 1
      ? '${fee.name} · '
            '${l10n.finBillAccountInstallment(rank(fee, i)).toLowerCase()}'
      : fee.name;

  static int rank(AccountFee fee, AccountInstallment i) =>
      i.rank ?? fee.installments.indexOf(i) + 1;

  /// Le récapitulatif abrège : « Scolarité · T1 + T2 », « Fournitures ».
  static String short(CollectOutcome o, AppLocalizations l10n) {
    final fee = o.line.fee;
    final name = AccountText.shortFee(fee.name);
    if (fee.installments.length < 2) return name;
    final ranks = [
      for (final s in o.touched)
        l10n.finCollectShortInstallment(rank(fee, s.installment)),
    ];
    return '$name · ${ranks.join(' + ')}';
  }

  /// « 20 $ + 46 000 FC » : côte à côte, jamais additionnés.
  static String sum(Iterable<Money> amounts) =>
      ordered(amounts).map(MoneyFormat.compact).join(' + ');

  /// Les dollars d'abord, puis les francs, comme sur la maquette.
  static List<Money> ordered(Iterable<Money> amounts) =>
      [...amounts]..sort((a, b) => b.currency.compareTo(a.currency));

  /// Un montant rond défile par unités entières, sans centimes qui clignotent.
  static String Function(num) counting(int cents, String currency) =>
      (v) => MoneyFormat.compact(
        Money(cents % 100 == 0 ? (v / 100).round() * 100 : v.round(), currency),
      );
}
