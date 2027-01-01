import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/documents/data/printing/thermal_printer_permission.dart';
import 'package:school_app_flutter/features/documents/domain/printing/thermal_printer.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_print_flow.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_panel.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/ticket_printer/ticket_printer_settings_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_printer_notice.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_option_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'imprimante de ce guichet. Une seule étape à la fois : ce qui empêche
/// d'imprimer d'abord (autorisation, Bluetooth, appairage) avec son geste,
/// puis le choix parmi les appairées, puis le ticket d'essai.
class TicketPrinterPanel extends StatelessWidget {
  final TicketPrinterSettingsState state;
  final bool thermal;
  final ValueChanged<ThermalPrinter> onSelect;
  final VoidCallback onTest;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;
  final Future<void> Function() onReload;

  const TicketPrinterPanel({
    super.key,
    required this.state,
    required this.thermal,
    required this.onSelect,
    required this.onTest,
    required this.onAllow,
    required this.onOpenSettings,
    required this.onReload,
  });

  /// Les noms Android, tels que l'administrateur les retrouve dans sa console.
  static String androidName(NearbyPermission permission) =>
      switch (permission) {
        NearbyPermission.connect => 'BLUETOOTH_CONNECT',
        NearbyPermission.scan => 'BLUETOOTH_SCAN',
      };

  bool get _sending => state.test == TicketPrinterTest.sending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = state.selected;
    final canTest =
        thermal &&
        selected != null &&
        state.printers.isNotEmpty &&
        !state.selectedGone;
    return FinFeesPanel(
      icon: Icons.print_outlined,
      title: l10n.ticketPrinterTitle,
      subtitle: thermal
          ? l10n.finPrinterPanelHint
          : l10n.finPrinterSystemPanelHint,
      action: thermal && state.missing.isEmpty
          ? _ReloadButton(onReload: _sending ? null : onReload)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?_notice(l10n),
          for (final (i, printer) in state.printers.indexed)
            Padding(
              padding: EdgeInsets.only(
                top: i == 0 && _notice(l10n) == null ? 0 : AppSpacing.sm,
              ),
              child: EtRiseIn(
                key: ValueKey(printer.macAddress),
                delay: etCascadeDelay(i, step: AppMotion.panelStep),
                child: _printer(context, l10n, printer),
              ),
            ),
          if (canTest) ..._test(l10n, selected),
        ],
      ),
    );
  }

  Widget _printer(
    BuildContext context,
    AppLocalizations l10n,
    ThermalPrinter printer,
  ) => AnimatedOpacity(
    duration: etReduceMotion(context) ? Duration.zero : AppMotion.medium,
    opacity: _sending && printer != state.selected
        ? AppDimensions.ticketPrinterHeldOpacity
        : 1,
    child: TicketFormatCard(
      icon: Icons.print_outlined,
      title: printer.name.isEmpty ? l10n.ticketPrinterUnnamed : printer.name,
      // Deux NT-8003DD d'une même école portent le même nom : l'adresse les
      // distingue, elle reste visible.
      hint: printer.macAddress,
      selected: printer.macAddress == state.selected?.macAddress,
      // L'essai en cours garde la liaison : pas de changement pendant.
      onTap: () {
        if (!_sending) onSelect(printer);
      },
    ),
  );

  Widget? _notice(AppLocalizations l10n) {
    if (!thermal) {
      return TicketPrinterNotice(
        tone: EtTone.info,
        icon: Icons.info_outline_rounded,
        text: l10n.ticketPrinterSpoolerNote,
      );
    }
    if (state.missing.isNotEmpty) return _permission(l10n);
    final (tone, icon, text) = switch (state.problem) {
      ThermalPrinterProblem.bluetoothOff => (
        EtTone.warn,
        Icons.bluetooth_disabled_rounded,
        l10n.ticketPrinterBluetoothOffHint,
      ),
      ThermalPrinterProblem.noPrinterSelected => (
        EtTone.warn,
        Icons.bluetooth_searching_rounded,
        l10n.ticketPrinterPairHint,
      ),
      ThermalPrinterProblem.unreachable ||
      ThermalPrinterProblem.permissionDenied => (
        EtTone.danger,
        Icons.error_outline_rounded,
        l10n.ticketPrinterUnreachableHint,
      ),
      null when state.selectedGone => (
        EtTone.warn,
        Icons.print_disabled_outlined,
        l10n.ticketPrinterGone(state.selected!.label),
      ),
      null when state.selected == null => (
        EtTone.info,
        Icons.touch_app_outlined,
        l10n.ticketPrinterChoose,
      ),
      null => (EtTone.info, null, ''),
    };
    if (icon == null) return null;
    return TicketPrinterNotice(
      key: ValueKey(icon),
      tone: tone,
      icon: icon,
      text: text,
    );
  }

  Widget _permission(AppLocalizations l10n) => TicketPrinterNotice(
    key: const ValueKey('ticket-printer-permission'),
    tone: EtTone.warn,
    icon: Icons.lock_outline_rounded,
    text: l10n.ticketPrinterPermissionMissing(
      state.missing.map(androidName).join(', '),
    ),
    detail: l10n.ticketPrinterPermissionManagedHint,
    actions: [
      // Refusée définitivement, Android n'affiche plus rien : le bouton qui
      // redemanderait ne ferait rien.
      if (!state.blocked)
        ReaderButton(
          label: l10n.ticketPrinterPermissionAllow,
          icon: Icons.bluetooth_rounded,
          tone: ReaderButtonTone.primary,
          onPressed: onAllow,
        ),
      ReaderButton(
        label: l10n.ticketPrinterPermissionOpenSettings,
        icon: Icons.settings_outlined,
        onPressed: onOpenSettings,
      ),
    ],
  );

  List<Widget> _test(AppLocalizations l10n, ThermalPrinter selected) {
    final problem = state.testProblem;
    return [
      const SizedBox(height: AppSpacing.md),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ReaderButton(
          label: l10n.ticketPrinterTestPrint,
          icon: Icons.receipt_long_outlined,
          busy: _sending,
          onPressed: _sending ? null : onTest,
        ),
      ),
      if (state.test == TicketPrinterTest.sent) ...[
        const SizedBox(height: AppSpacing.sm),
        TicketPrinterNotice(
          tone: EtTone.ok,
          icon: Icons.check_circle_outline_rounded,
          text: l10n.ticketPrinterTestSent(
            (state.testPrinter ?? selected).label,
          ),
          // L'envoi est parti ; le papier, lui, ne se constate pas d'ici.
          detail: l10n.finPrinterTestNothing,
        ),
      ],
      if (state.test == TicketPrinterTest.failed && problem != null) ...[
        const SizedBox(height: AppSpacing.sm),
        EtShake(
          attempt: 0,
          child: TicketPrinterNotice(
            tone: EtTone.danger,
            icon: Icons.error_outline_rounded,
            text: l10n.ticketPrinterTestFailed(
              thermalPrinterProblemCause(l10n, problem),
            ),
          ),
        ),
      ],
    ];
  }
}

/// « Relire la liste » : l'imprimante vient d'être allumée ou appairée.
class _ReloadButton extends StatefulWidget {
  final Future<void> Function()? onReload;

  const _ReloadButton({required this.onReload});

  @override
  State<_ReloadButton> createState() => _ReloadButtonState();
}

class _ReloadButtonState extends State<_ReloadButton> {
  bool _busy = false;

  Future<void> _reload(Future<void> Function() reload) async {
    setState(() => _busy = true);
    try {
      await reload();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reload = widget.onReload;
    return ReaderButton(
      label: AppLocalizations.of(context)!.finPrinterReload,
      icon: Icons.refresh_rounded,
      height: AppDimensions.finReceiptSmallButton,
      busy: _busy,
      onPressed: _busy || reload == null ? null : () => _reload(reload),
    );
  }
}
