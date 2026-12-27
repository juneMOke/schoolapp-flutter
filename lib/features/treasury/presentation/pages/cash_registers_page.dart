import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_registers_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/report_signatories_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/register_actions.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/signatories_actions.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_navigation.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_page_frame.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/registers/registers_screen.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/signatories/report_signatories_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Trésorerie ▸ Configuration.
class CashRegistersPage extends StatelessWidget {
  const CashRegistersPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<CashRegistersCubit>(
        create: (_) => GetIt.instance<CashRegistersCubit>()..load(),
      ),
      BlocProvider<ReportSignatoriesCubit>(
        create: (_) => GetIt.instance<ReportSignatoriesCubit>()..load(),
      ),
      BlocProvider<TreasuryOverviewCubit>(
        create: (_) => GetIt.instance<TreasuryOverviewCubit>()..load(),
      ),
    ],
    child: Builder(
      builder: (context) => TreasuryPageFrame(
        title: AppLocalizations.of(context)!.subMenuTreasuryConfig,
        onRefresh: () => Future.wait([
          context.read<CashRegistersCubit>().load(),
          context.read<ReportSignatoriesCubit>().load(),
          context.read<TreasuryOverviewCubit>().load(),
        ]),
        builder: _screen,
      ),
    ),
  );

  Widget _screen(BuildContext context, bool online) {
    final actions = RegisterActions(
      context,
      context.read<CashRegistersCubit>(),
      GetIt.instance<IdGenerator>(),
      onChanged: context.read<TreasuryOverviewCubit>().load,
    );
    // Le serveur vérifie le droit ; l'écran ne fait que masquer le geste.
    final canWrite = PermissionGate.allowsAccess(
      context,
      kTreasuryRegisterWriteAccess,
    );
    return RegistersScreen(
      online: online,
      onCreate: canWrite ? actions.create : null,
      onAdjust: canWrite ? actions.adjust : null,
      onSeeDay: (id) => TreasuryNavigation.openClosing(context, registerId: id),
      signatories: ReportSignatoriesSection(
        online: online,
        onEdit: canWrite
            ? () => editReportSignatories(
                context,
                context.read<ReportSignatoriesCubit>(),
              )
            : null,
      ),
    );
  }
}
