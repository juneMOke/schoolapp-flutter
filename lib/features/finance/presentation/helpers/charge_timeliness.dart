import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/presentation/extensions/student_charge_status_ui_extension.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où en est une tranche **par rapport à son échéance** (audit FAC-02) : la
/// première question du parent au guichet est « combien je dois
/// aujourd'hui ? », pas « combien je dois en tout ».
///
/// - [late] : l'échéance est passée (ou c'est aujourd'hui) et il reste dû —
///   c'est **l'exigible** ;
/// - [upcoming] : il reste dû, mais l'échéance n'est pas encore là (ou la
///   tranche n'en a pas) ;
/// - [paid] : plus rien à payer.
enum ChargeTimeliness { late, upcoming, paid }

/// Le jour de l'école, pour une échéance : une tranche due aujourd'hui est
/// exigible dès ce matin.
DateTime timelinessReference(DateTime now) => SchoolTime.today(now);

extension StudentChargeTimelinessX on StudentCharge {
  /// L'échéance lue (`yyyy-MM-dd`), ou `null` si la tranche n'en a pas.
  DateTime? get dueDay {
    final value = dueAt;
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  /// Le verdict, sur le reste **composé** (FRONT §5), par la règle unique
  /// convenue avec le serveur (jour de l'école) :
  /// - payé si le reste est nul ;
  /// - en retard si l'échéance est **avant** aujourd'hui ;
  /// - à venir sinon — échéance aujourd'hui, plus tard, ou absente.
  ChargeTimeliness timelinessOn(DateTime today) {
    if (remainingInCents <= 0) return ChargeTimeliness.paid;
    final due = dueDay;
    if (due != null && due.isBefore(today)) return ChargeTimeliness.late;
    return ChargeTimeliness.upcoming;
  }

  /// Échue : l'échéance est passée **ou c'est aujourd'hui** — un parent qui
  /// paie le jour de l'échéance n'est pas en retard, mais il doit ce montant.
  bool isExigibleOn(DateTime today) {
    final due = dueDay;
    return remainingInCents > 0 && due != null && !due.isAfter(today);
  }

  /// Ce qui est exigible sur cette tranche aujourd'hui, en centimes.
  int exigibleCentsOn(DateTime today) =>
      isExigibleOn(today) ? remainingInCents.round() : 0;
}

extension StudentChargesExigibleX on Iterable<StudentCharge> {
  /// L'exigible du jour, **par devise** — jamais additionné entre devises.
  MoneyBag exigibleBagOn(DateTime today) => MoneyBag.sumBy(
    where((charge) => charge.exigibleCentsOn(today) > 0),
    (charge) => Money.parse(charge.exigibleCentsOn(today), charge.currency),
  );

  /// Le préremplissage de « Régler l'exigible » : chaque tranche échue, pour
  /// son reste.
  Map<String, int> exigibleCentsByChargeOn(DateTime today) => {
    for (final charge in this)
      if (charge.exigibleCentsOn(today) > 0)
        charge.id: charge.exigibleCentsOn(today),
  };

  /// Le verdict d'un groupe de tranches : en retard si l'une l'est, à venir
  /// s'il reste quelque chose, payé sinon.
  ChargeTimeliness timelinessOn(DateTime today) {
    final verdicts = map((charge) => charge.timelinessOn(today)).toSet();
    if (verdicts.contains(ChargeTimeliness.late)) return ChargeTimeliness.late;
    if (verdicts.contains(ChargeTimeliness.upcoming)) {
      return ChargeTimeliness.upcoming;
    }
    return ChargeTimeliness.paid;
  }
}

extension ChargeTimelinessUiX on ChargeTimeliness {
  /// Les teintes du badge : rouge pour le retard, ardoise pour l'à-venir,
  /// vert pour le payé.
  FeeStatusVisuals get visuals => switch (this) {
    ChargeTimeliness.late => StudentChargeStatus.due.visuals,
    ChargeTimeliness.upcoming => const FeeStatusVisuals(
      color: AppColors.bleuArdoise,
      soft: AppColors.billingHelpSurface,
      border: AppColors.border,
      icon: Icons.event_outlined,
    ),
    ChargeTimeliness.paid => StudentChargeStatus.paid.visuals,
  };

  String label(AppLocalizations l10n) => switch (this) {
    ChargeTimeliness.late => l10n.chargeTimelinessLate,
    ChargeTimeliness.upcoming => l10n.chargeTimelinessUpcoming,
    ChargeTimeliness.paid => l10n.chargeTimelinessPaid,
  };
}
