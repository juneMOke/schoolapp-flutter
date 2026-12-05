import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payments_card.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payments_filters.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/fee_section_titles_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_catalog_cubit.dart';

/// Branche la liste sur ses listes de choix : les devises du tableau de bord,
/// les classes et les natures de l'année (nommées comme l'école nomme ses
/// sections, dans l'ordre de l'école).
class FeesPaymentsSection extends StatelessWidget {
  final String? academicYearId;
  final void Function(FeesPayment payment) onOpenRecord;

  const FeesPaymentsSection({
    super.key,
    required this.academicYearId,
    required this.onOpenRecord,
  });

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<RecoveryCatalogCubit>().state;
    final titles = context.watch<FeeSectionTitlesCubit>().state;
    // Une chaîne et non une liste : `select` compare par égalité, et une
    // liste neuve à chaque émission reconstruirait la carte pour rien.
    final joined = context.select<FeesDashboardCubit, String>(
      (cubit) => [
        for (final block
            in cubit.state.dashboard?.currencies ?? const <Never>[])
          block.currency,
      ].join(','),
    );
    final currencies = joined.isEmpty ? const <String>[] : joined.split(',');

    final natures = [...catalog.natures]
      ..sort((a, b) {
        final ra = titles.rankOf(a.feeCode) ?? 1 << 20;
        final rb = titles.rankOf(b.feeCode) ?? 1 << 20;
        return ra != rb ? ra.compareTo(rb) : a.feeCode.compareTo(b.feeCode);
      });
    final classrooms = [...catalog.classrooms]
      ..sort((a, b) => a.name.compareTo(b.name));

    return FeesPaymentsCard(
      currencies: currencies.isEmpty ? const ['USD', 'CDF'] : currencies,
      classrooms: [for (final c in classrooms) (value: c.id, label: c.name)],
      feeCodes: <FeesFilterOption>[
        for (final n in natures)
          (value: n.feeCode, label: titles.titleOf(n.feeCode) ?? n.feeCode),
      ],
      academicYearId: academicYearId,
      onOpenRecord: onOpenRecord,
    );
  }
}
