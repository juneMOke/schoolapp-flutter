import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_closing_cubit.dart';

/// Ce qui retient la clôture de chaque caisse, par id ; `null` : elle se
/// clôture maintenant. Une seule réponse pour la frise du bandeau et pour les
/// cartes.
Map<String, ClosingBlock?> closingBlocksOf(
  CashClosingState state,
  TreasuryDay day, {
  required bool canClose,
  required bool online,
}) => {
  for (final summary in day.registers)
    summary.register.id: CashClosingRules.blockOf(
      isToday: day.isToday,
      sunday: state.sunday,
      closed: summary.isClosed,
      canClose: canClose,
      online: online,
      pendingSyncCount: state.pendingSync[summary.register.currency] ?? 0,
      pendingAfterClosureCount: summary.pendingAfterClosureCount,
    ),
};
