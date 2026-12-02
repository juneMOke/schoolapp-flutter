import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_page_header.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_dashboard_address.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_dashboard_body.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_dashboard_location.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_dashboard_period_bar.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_insights.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payment_rows.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/payments/fees_payments_section.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/exchange_rates_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/fee_section_titles_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/finance_till_rate_bar.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/tickets_to_print/tickets_to_print_banner.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_catalog_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_refresh_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Finances ▸ Tableau de bord — **combien de frais scolaires ai-je perçus, en
/// dollars et en francs ?** Tout en devise reçue, sans conversion, sans la
/// boutique ; ce qu'un paiement a soldé est la question du Recouvrement.
class FeesDashboardPage extends StatelessWidget {
  const FeesDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<FeesDashboardCubit>()),
      BlocProvider(create: (_) => getIt<FeesPaymentsCubit>()),
      BlocProvider(create: (_) => getIt<ExchangeRatesCubit>()..load()),
      // Les listes de choix des filtres : classes et natures de l'année,
      // nommées comme l'école nomme ses sections.
      BlocProvider(create: (_) => getIt<RecoveryCatalogCubit>()),
      BlocProvider(create: (_) => getIt<FeeSectionTitlesCubit>()..load()),
    ],
    child: const FeesDashboardView(),
  );
}

/// La vue, sous des cubits fournis par l'appelant (la page, ou un test).
class FeesDashboardView extends StatefulWidget {
  const FeesDashboardView({super.key});

  @override
  State<FeesDashboardView> createState() => FeesDashboardViewState();
}

class FeesDashboardViewState extends State<FeesDashboardView> {
  bool _asked = false;
  String? _catalogYear;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    // La question de l'adresse d'abord (un F5 la retrouve), le défaut sinon :
    // un seul appel à l'ouverture.
    FeesDashboardLocation.ask(context, FeesDashboardLocation.opening(context));
  }

  Future<void> _refresh() async {
    final window = context.read<FeesDashboardCubit>().state.window;
    final payments = context.read<FeesPaymentsCubit>().state;
    await FeesDashboardLocation.ask(
      context,
      FeesDashboardAddress(
        window: window,
        filter: payments.filter,
        pageIndex: payments.pageIndex,
      ),
      force: true,
    );
  }

  void _loadCatalog(String? yearId) {
    if (yearId == null || yearId == _catalogYear) return;
    _catalogYear = yearId;
    context.read<RecoveryCatalogCubit>().load(yearId);
  }

  void _openRecord(FeesPayment payment, String? yearId) {
    final intent = feesRecordIntent(payment, yearId);
    if (intent == null) return;
    context.push(
      AppRoutesNames.facturationDetailPath(
        studentId: intent.studentId,
        academicYearId: intent.academicYearId,
      ),
      extra: intent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FeesDashboardLocation(
      child: TreasuryRefreshScope(
        onRefresh: _refresh,
        child: AppPageBackground(
          width: PageContentWidth.wide,
          scrollable: true,
          child: BlocBuilder<AcademicYearContextBloc, AcademicYearContextState>(
            buildWhen: (p, c) => p.context != c.context,
            builder: (context, yearState) {
              final year = yearState.context?.academicYear;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _loadCatalog(year?.id);
              });
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EteeloPageHeader(
                    eyebrow: l10n.feesEyebrow,
                    title: l10n.feesTitle,
                    subtitle: year == null
                        ? l10n.feesSubtitleNoYear
                        : l10n.feesSubtitle(year.name),
                  ),
                  const TicketsToPrintBanner(
                    padding: EdgeInsets.only(top: AppDimensions.spacingM),
                  ),
                  const SizedBox(height: AppDimensions.spacingL),
                  const FinanceTillRateBar(),
                  const FeesDashboardPeriodBar(),
                  const SizedBox(height: AppDimensions.spacingL),
                  const FeesDashboardBody(),
                  const SizedBox(height: AppDimensions.spacingL),
                  FeesPaymentsSection(
                    academicYearId: year?.id,
                    onOpenRecord: (p) => _openRecord(p, year?.id),
                  ),
                  const FeesInsightsSection(),
                  const SizedBox(height: AppDimensions.spacingXL),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
