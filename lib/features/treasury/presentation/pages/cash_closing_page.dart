import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_closing_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/closing_actions.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_navigation.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_screen.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_page_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Trésorerie ▸ Clôture de caisse.
class CashClosingPage extends StatefulWidget {
  const CashClosingPage({super.key});

  @override
  State<CashClosingPage> createState() => _CashClosingPageState();
}

class _CashClosingPageState extends State<CashClosingPage> {
  /// L'écran relit ce qu'il affiche (journée, semaine ou mois) quand on tire
  /// la page.
  final _screen = GlobalKey<ClosingScreenState>();

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      // L'écran lance la première lecture, sur la journée de l'adresse.
      BlocProvider<CashClosingCubit>(
        create: (_) => GetIt.instance<CashClosingCubit>(),
      ),
      BlocProvider<TreasuryOverviewCubit>(
        create: (_) => GetIt.instance<TreasuryOverviewCubit>()..load(),
      ),
    ],
    child: TreasuryPageFrame(
      title: AppLocalizations.of(context)!.subMenuTreasuryClosing,
      // L'écran tient son propre F5.
      keyboard: false,
      onRefresh: () async => _screen.currentState?.refresh(),
      builder: (context, online) => _screenOf(context, online),
    ),
  );

  Widget _screenOf(BuildContext context, bool online) {
    final actions = ClosingActions(
      context,
      context.read<CashClosingCubit>(),
      GetIt.instance<IdGenerator>(),
      onChanged: context.read<TreasuryOverviewCubit>().load,
    );
    // Le serveur vérifie les droits ; l'écran ne fait que masquer les gestes.
    final canClose = PermissionGate.allowsAccess(context, kTreasuryCloseAccess);
    final canWrite = PermissionGate.allowsAccess(
      context,
      kTreasuryRegisterWriteAccess,
    );
    return ClosingScreen(
      key: _screen,
      online: online,
      callbacks: ClosingCallbacks(
        close: canClose ? actions.close : null,
        answer: canClose ? actions.answer : null,
        reopen: canWrite ? actions.reopen : null,
        openReport: actions.openReport,
        configure: canWrite
            ? () => TreasuryNavigation.openConfiguration(context)
            : null,
      ),
    );
  }
}
