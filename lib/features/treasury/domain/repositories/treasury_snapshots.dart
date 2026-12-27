import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';

/// Ce que le serveur a dit en dernier, et quand.
typedef TreasurySnapshot<T> = ({T value, DateTime at});

/// Les dernières réponses du serveur, gardées pour le hors ligne.
///
/// Ces chiffres se **montrent**, ils ne servent jamais à décider : le solde
/// qu'un paiement compare, et le reste qu'une clôture confirme, se lisent
/// toujours en ligne.
abstract class TreasurySnapshots {
  Future<TreasurySnapshot<TreasuryOverview>?> overview();

  /// La dernière journée **en cours** lue ; une journée passée n'est pas
  /// gardée.
  Future<TreasurySnapshot<TreasuryDay>?> day();

  Future<TreasurySnapshot<List<RegisterConfig>>?> registers();

  /// `null` pour une plage libre, qui n'est jamais gardée.
  Future<TreasurySnapshot<TreasuryEvolution>?> evolution(
    EvolutionPeriod period,
  );
}
