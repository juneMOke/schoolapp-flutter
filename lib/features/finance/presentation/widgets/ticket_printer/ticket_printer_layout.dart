import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Les panneaux de la page : l'imprimante à gauche, les exemplaires et le
/// carnet à droite, le registre de l'école dessous. Sous
/// [AppBreakpoints.sideBySideMin], une colonne, dans cet ordre.
///
/// Chaque panneau garde son état d'une disposition à l'autre : tourner la
/// tablette n'efface pas le nom de caisse en cours de frappe.
class TicketPrinterLayout extends StatefulWidget {
  final Widget printer;
  final Widget copies;
  final Widget? receiptBook;
  final Widget? registry;

  /// Le carnet passe sous l'imprimante : son panneau est court (poste).
  final bool bookUnderPrinter;

  const TicketPrinterLayout({
    super.key,
    required this.printer,
    required this.copies,
    this.receiptBook,
    this.registry,
    this.bookUnderPrinter = false,
  });

  @override
  State<TicketPrinterLayout> createState() => _TicketPrinterLayoutState();
}

class _TicketPrinterLayoutState extends State<TicketPrinterLayout> {
  final _keys = List.generate(4, (_) => GlobalKey());

  Widget _panel(int rank, Widget child) => EtRiseIn(
    key: _keys[rank],
    delay: etCascadeDelay(rank, step: AppMotion.panelStep),
    child: child,
  );

  static Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: children,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final printer = _panel(0, widget.printer);
      final copies = _panel(1, widget.copies);
      final book = switch (widget.receiptBook) {
        final book? => _panel(2, book),
        null => null,
      };
      final registry = switch (widget.registry) {
        final registry? => _panel(3, registry),
        null => null,
      };
      if (box.maxWidth < AppBreakpoints.sideBySideMin) {
        return _column([printer, copies, ?book, ?registry]);
      }
      final under = widget.bookUnderPrinter;
      return _column([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.lg,
          children: [
            Expanded(child: _column([printer, if (under) ?book])),
            Expanded(child: _column([copies, if (!under) ?book])),
          ],
        ),
        ?registry,
      ]);
    },
  );
}
