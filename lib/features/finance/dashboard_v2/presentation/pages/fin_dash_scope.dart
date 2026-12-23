import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_dashboard_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_catalog_cubit.dart';

/// Les cubits du tableau de bord Finances v2, tous en `registerFactory`,
/// fermés ici. Le catalogue du recouvrement fournit les classes du filtre
/// du journal, comme le faisait l'écran v1.
class FinDashScope extends StatefulWidget {
  final Widget child;

  const FinDashScope({super.key, required this.child});

  @override
  State<FinDashScope> createState() => _FinDashScopeState();
}

class _FinDashScopeState extends State<FinDashScope> {
  final _getIt = GetIt.instance;
  late final FinDashboardCubit _dashboard = _getIt();
  late final FinJournalCubit _journal = _getIt();
  late final RecoveryCatalogCubit _catalog = _getIt();

  @override
  void dispose() {
    _dashboard.close();
    _journal.close();
    _catalog.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _dashboard),
      BlocProvider.value(value: _journal),
      BlocProvider.value(value: _catalog),
    ],
    child: widget.child,
  );
}
