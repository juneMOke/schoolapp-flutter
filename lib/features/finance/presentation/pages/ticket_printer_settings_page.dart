import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_copies_panel.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_printer_hero.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_printer_layout.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_printer_markers.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_printer_panel.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/ticket_printer/ticket_printer_settings_cubit.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_section.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Finances ▸ Imprimante de tickets : réglée une fois par tablette,
/// l'imprimante n'est plus demandée à chaque ticket.
class TicketPrinterSettingsPage extends StatelessWidget {
  const TicketPrinterSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<TicketPrinterSettingsCubit>()..load()),
      // Le carnet de reçus (FAC-01) : réglé une fois par tablette, comme
      // l'imprimante.
      if (getIt.isRegistered<TabletEnrollmentCubit>())
        BlocProvider(create: (_) => getIt<TabletEnrollmentCubit>()..load()),
      // Le registre de l'école : paresseux, il n'est lu (en ligne) que si la
      // direction voit la section.
      if (getIt.isRegistered<SchoolTabletsCubit>())
        BlocProvider(create: (_) => getIt<SchoolTabletsCubit>()..load()),
    ],
    child: const TightTextTheme(child: TicketPrinterSettingsView()),
  );
}

class TicketPrinterSettingsView extends StatefulWidget {
  const TicketPrinterSettingsView({super.key});

  @override
  State<TicketPrinterSettingsView> createState() =>
      _TicketPrinterSettingsViewState();
}

class _TicketPrinterSettingsViewState extends State<TicketPrinterSettingsView> {
  /// Au retour des réglages Android (permission, Bluetooth, appairage), la
  /// page relit ce qui a pu changer.
  late final _lifecycle = AppLifecycleListener(
    onResume: () {
      if (mounted) context.read<TicketPrinterSettingsCubit>().load();
    },
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  bool get _hasBook => getIt.isRegistered<TabletEnrollmentCubit>();

  bool get _seesRegistry =>
      getIt.isRegistered<SchoolTabletsCubit>() &&
      PermissionGate.allows(context, kDeviceEnrollAccess.requires);

  /// F5, Ctrl+R, la page tirée : tout ce que la page montre.
  Future<void> _refresh() => Future.wait([
    context.read<TicketPrinterSettingsCubit>().load(),
    if (_hasBook) context.read<TabletEnrollmentCubit>().load(),
    if (_seesRegistry) context.read<SchoolTabletsCubit>().load(),
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<TicketPrinterSettingsCubit>();
    return PageRefreshScope(
      onRefresh: _refresh,
      child: AppPageBackground(
        width: PageContentWidth.wide,
        scrollable: true,
        child:
            BlocBuilder<TicketPrinterSettingsCubit, TicketPrinterSettingsState>(
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hero(l10n, cubit, state),
                  const SizedBox(height: AppSpacing.lg),
                  state.loading
                      ? CashierPanel(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: EteeloListSkeleton(
                              rowCount: 3,
                              pillCount: 1,
                              semanticsLabel: l10n.ticketPrinterLoading,
                            ),
                          ),
                        )
                      : _panels(l10n, cubit, state),
                ],
              ),
            ),
      ),
    );
  }

  Widget _hero(
    AppLocalizations l10n,
    TicketPrinterSettingsCubit cubit,
    TicketPrinterSettingsState state,
  ) {
    if (state.loading) return const TicketPrinterHero(markers: []);
    final markers = [
      ticketPrinterMarker(l10n, state, thermal: cubit.thermal),
      ticketCopiesMarker(l10n, state),
    ];
    if (!_hasBook) return TicketPrinterHero(markers: markers);
    return BlocBuilder<TabletEnrollmentCubit, TabletEnrollmentState>(
      builder: (context, book) => TicketPrinterHero(
        markers: [...markers, ?receiptBookMarker(l10n, book)],
      ),
    );
  }

  Widget _panels(
    AppLocalizations l10n,
    TicketPrinterSettingsCubit cubit,
    TicketPrinterSettingsState state,
  ) => TicketPrinterLayout(
    bookUnderPrinter: !cubit.thermal,
    printer: TicketPrinterPanel(
      state: state,
      thermal: cubit.thermal,
      onSelect: cubit.select,
      onAllow: cubit.requestPermission,
      onOpenSettings: cubit.openSystemSettings,
      onReload: cubit.load,
      onTest: () => cubit.testPrint([
        l10n.ticketPrinterTestHeading,
        state.selected?.label ?? '',
        l10n.ticketPrinterTestBody,
      ]),
    ),
    copies: TicketCopiesPanel(
      copies: state.copies,
      fromDevice: state.copiesFromDevice,
      onChanged: cubit.copiesChanged,
      onUseSchool: cubit.useSchoolCopies,
    ),
    receiptBook: _hasBook ? const TabletEnrollmentSection() : null,
    registry: getIt.isRegistered<SchoolTabletsCubit>()
        ? PermissionGate.access(
            kDeviceEnrollAccess,
            child: const SchoolTabletsSection(),
          )
        : null,
  );
}
