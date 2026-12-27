import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_navigation.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_page_frame.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/dashboard_screen.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Trésorerie ▸ Tableau de bord.
class TreasuryDashboardPage extends StatelessWidget {
  const TreasuryDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<TreasuryOverviewCubit>(
    create: (_) => GetIt.instance<TreasuryOverviewCubit>()..load(),
    child: Builder(
      builder: (context) => TreasuryPageFrame(
        title: AppLocalizations.of(context)!.subMenuTreasuryDashboard,
        onRefresh: context.read<TreasuryOverviewCubit>().load,
        builder: (context, online) => TreasuryDashboardScreen(
          online: online,
          onOpenClosing: (id) =>
              TreasuryNavigation.openClosing(context, registerId: id),
          onConfigure:
              PermissionGate.allowsAccess(context, kTreasuryRegisterWriteAccess)
              ? () => TreasuryNavigation.openConfiguration(context)
              : null,
        ),
      ),
    ),
  );
}
