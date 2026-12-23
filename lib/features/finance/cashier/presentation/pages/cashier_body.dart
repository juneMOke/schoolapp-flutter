import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/hero/cashier_hero.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/hero/cashier_search_fields.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/list/cashier_list_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/start/cashier_start_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/states/cashier_results_states.dart';

/// La page de recherche : bandeau (A), puis départ, liste ou état (B).
class CashierBody extends StatelessWidget {
  final CashierSearchState state;
  final String? yearName;
  final Widget studentField;
  final ValueChanged<CashierQuery> onQuery;
  final ValueChanged<CashierStudent> onOpen;
  final VoidCallback onRetry;
  final String? flashId;
  final Object? flashTrigger;

  const CashierBody({
    super.key,
    required this.state,
    required this.yearName,
    required this.studentField,
    required this.onQuery,
    required this.onOpen,
    required this.onRetry,
    this.flashId,
    this.flashTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final snapshot = state.snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CashierHero(
          yearName: yearName,
          receiptsToday: snapshot?.receiptsToday ?? 0,
          collectedToday: snapshot?.collectedToday ?? MoneyBag.empty,
          fields: CashierSearchFields(
            query: state.query,
            cycles: state.cycles,
            onQuery: onQuery,
            student: studentField,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _results(),
      ],
    );
  }

  Widget _results() {
    if (state.isFirstLoad) return const CashierLoadingState();
    if (state.snapshot == null) return CashierErrorState(onRetry: onRetry);
    final query = state.query;
    if (!query.showsList) {
      return CashierStartPanel(
        cycles: state.cycles,
        cycle: state.cycle,
        onCycle: (c) => onQuery(query.withCycle(c.id)),
        onLevel: (l) => onQuery(query.withLevel(l.id)),
        onBackToCycles: () => onQuery(query.withCycle(null)),
      );
    }
    if (state.matches.isEmpty) {
      final scoped = query.cycleId != null;
      return CashierEmptyState(
        onSearchSchool: scoped && query.hasText
            ? () => onQuery(CashierQuery(text: query.text))
            : null,
      );
    }
    final CashierLevel? level = state.level;
    // La liste monte de 10 px quand le périmètre change, pas à la frappe (M2).
    return EtRiseIn(
      key: ValueKey((query.cycleId, query.levelId)),
      offset: const Offset(0, AppDimensions.finBillRise),
      duration: AppMotion.emphasis,
      child: CashierListPanel(
        query: query,
        matches: state.matches,
        page: state.page,
        scopeName: level?.name ?? state.cycle?.name,
        levelName: level?.name,
        onQuery: onQuery,
        onOpen: onOpen,
        flashId: flashId,
        flashTrigger: flashTrigger,
      ),
    );
  }
}
