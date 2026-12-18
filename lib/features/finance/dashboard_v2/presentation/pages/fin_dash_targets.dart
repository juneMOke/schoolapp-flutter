import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_address.dart';

/// Les renvois de la vue d'ensemble vers le journal (I2-I5), purs : chaque
/// geste rend l'adresse suivante.
abstract final class FinDashTargets {
  /// Une tuile de caisse : les reçus valides de sa devise (I3).
  static FinDashAddress till(FinDashAddress a, String currency) =>
      a.openJournal(
        FinJournalFilter(status: FinJournalStatus.valid, currency: currency),
      );

  /// La tuile mobile money : le journal `method=MOBILE_MONEY` (contrat §3.2).
  static FinDashAddress mobileMoney(FinDashAddress a) => a.openJournal(
    const FinJournalFilter(method: FinPaymentMethod.mobileMoney),
  );

  /// Un point « À traiter » : le statut qu'il annonce (I2).
  static FinDashAddress status(FinDashAddress a, FinJournalStatus status) =>
      a.openJournal(FinJournalFilter(status: status));

  /// Une barre du rythme ou le meilleur jour (I4) : la journée — ou la
  /// semaine d'une barre hebdomadaire — de cette caisse.
  static FinDashAddress day(
    FinDashAddress a,
    String currency,
    DateTime day,
    FinRhythmStep step,
  ) {
    final from = DateTime(day.year, day.month, day.day);
    final to = step == FinRhythmStep.week
        ? from.add(const Duration(days: 6))
        : from;
    return a.openJournal(
      FinJournalFilter(status: FinJournalStatus.valid, currency: currency),
      window: FinDashWindow.custom(from, to),
    );
  }

  /// Une rubrique (I5) : les reçus valides de ce frais dans cette caisse.
  static FinDashAddress feeItem(
    FinDashAddress a,
    String currency,
    FinFeeItemShare item,
  ) => a.openJournal(
    FinJournalFilter(
      status: FinJournalStatus.valid,
      currency: currency,
      feeItemId: item.feeItemId,
      feeCode: item.feeItemId == null ? item.feeCode : null,
    ),
  );
}
