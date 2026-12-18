import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_table_footer.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/list/cashier_cards.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/list/cashier_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B, la liste (R2) : « 40 élèves · 1ère primaire », la classe en filtre
/// effaçable, le tableau (dès 760) ou les cartes, 15 par page.
class CashierListPanel extends StatelessWidget {
  final CashierQuery query;

  /// Tous les élèves trouvés ; la page en est tirée ici.
  final List<CashierStudent> matches;
  final List<CashierStudent> page;

  /// Le cycle ou la classe en cours (titre, filtre).
  final String? scopeName;
  final String? levelName;
  final ValueChanged<CashierQuery> onQuery;
  final ValueChanged<CashierStudent> onOpen;
  final String? flashId;
  final Object? flashTrigger;

  const CashierListPanel({
    super.key,
    required this.query,
    required this.matches,
    required this.page,
    required this.scopeName,
    required this.levelName,
    required this.onQuery,
    required this.onOpen,
    this.flashId,
    this.flashTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final students = l10n.finBillStudents(matches.length);
    final scope = scopeName;
    final level = levelName;
    final pages = (matches.length / CashierQuery.pageSize).ceil();
    final current = query.page.clamp(0, pages == 0 ? 0 : pages - 1);
    final from = current * CashierQuery.pageSize;
    final chip = level == null
        ? null
        : ResultsFilterChip(
            label: level,
            clearLabel: l10n.finBillRemoveFilter(level),
            onClear: () => onQuery(query.withLevel(null)),
          );
    return CashierPanel(
      child: LayoutBuilder(
        builder: (context, box) {
          final cards = box.maxWidth < AppBreakpoints.detailCompactMax;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EteeloSectionHead(
                      icon: Icons.groups_outlined,
                      tone: AppColors.terreCuite,
                      soft: AppColors.rowHoverWarm,
                      title: scope == null
                          ? students
                          : l10n.finBillListTitle(students, scope),
                      trailing: cards ? null : chip,
                    ),
                    if (cards && chip != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      chip,
                    ],
                  ],
                ),
              ),
              if (cards)
                CashierCards(
                  students: page,
                  query: query.text,
                  onOpen: onOpen,
                  selectedId: flashId,
                )
              else
                CashierTable(
                  students: page,
                  query: query.text,
                  onOpen: onOpen,
                  flashId: flashId,
                  flashTrigger: flashTrigger,
                ),
              if (pages > 1)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: EteeloTableFooter(
                    range: l10n.finBillRange(
                      formatCount(from + 1),
                      formatCount(from + page.length),
                      formatCount(matches.length),
                    ),
                    currentPage: current + 1,
                    totalPages: pages,
                    onPageSelected: (p) => onQuery(query.withPage(p - 1)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
