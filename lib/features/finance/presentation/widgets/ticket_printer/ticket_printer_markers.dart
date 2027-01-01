import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/ticket_printer/ticket_printer_settings_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/ticket_printer/ticket_printer_hero.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où partent les tickets, en un mot : le nom de l'imprimante, ou ce qui
/// manque pour en avoir une.
TicketPrinterMarker ticketPrinterMarker(
  AppLocalizations l10n,
  TicketPrinterSettingsState state, {
  required bool thermal,
}) {
  final todo = !thermal ? null : _todo(l10n, state);
  return TicketPrinterMarker(
    icon: Icons.print_outlined,
    label: l10n.ticketPrinterTitle,
    value: !thermal
        ? l10n.finPrinterSystem
        : todo ?? _name(l10n, state.selected!.name),
    detail: !thermal
        ? l10n.finPrinterSystemDetail
        : todo == null
        ? l10n.finPrinterReadyDetail
        : l10n.finPrinterTodoDetail,
    ready: todo == null,
  );
}

String _name(AppLocalizations l10n, String name) =>
    name.isEmpty ? l10n.ticketPrinterUnnamed : name;

String? _todo(AppLocalizations l10n, TicketPrinterSettingsState state) {
  if (state.missing.isNotEmpty) return l10n.finPrinterToAllow;
  return switch (state.problem) {
    ThermalPrinterProblem.bluetoothOff => l10n.finPrinterBluetoothOff,
    ThermalPrinterProblem.noPrinterSelected => l10n.finPrinterNonePaired,
    ThermalPrinterProblem.unreachable ||
    ThermalPrinterProblem.permissionDenied => l10n.finPrinterUnreadable,
    null when state.selected == null || state.selectedGone =>
      l10n.finPrinterToChoose,
    null => null,
  };
}

/// Les exemplaires par défaut, et d'où ils viennent.
TicketPrinterMarker ticketCopiesMarker(
  AppLocalizations l10n,
  TicketPrinterSettingsState state,
) => TicketPrinterMarker(
  icon: Icons.content_copy_outlined,
  label: l10n.ticketCopiesLabel,
  value: '${state.copies}',
  detail: state.copiesFromDevice
      ? l10n.finPrinterCopiesDevice
      : l10n.finPrinterCopiesDefault,
  ready: true,
);

/// Le carnet de reçus : le code de caisse de l'appareil, s'il en a un.
TicketPrinterMarker? receiptBookMarker(
  AppLocalizations l10n,
  TabletEnrollmentState state,
) {
  if (state.loading) return null;
  final enrollment = state.enrollment;
  final active = enrollment != null && !enrollment.isRevoked;
  return TicketPrinterMarker(
    icon: Icons.receipt_long_outlined,
    label: l10n.tabletEnrollmentTitle,
    value: active
        ? l10n.finPrinterTill(enrollment.code)
        : enrollment == null
        ? l10n.finPrinterNotEnrolled
        : l10n.finPrinterRevoked,
    detail: active ? enrollment.label : l10n.finPrinterProvisional,
    ready: active,
  );
}
