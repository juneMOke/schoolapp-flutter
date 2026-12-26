import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_frame.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_header.dart';

/// Le cadre des fenêtres salaires : bandeau sombre, corps défilant, pied, et
/// le tampon qui confirme le geste par-dessus.
class SalaryDialogFrame extends StatelessWidget {
  final double maxWidth;
  final String eyebrow;
  final String title;
  final String? hint;
  final Widget? headerBottom;

  /// La lueur du bandeau ; `null` : bleue.
  final Color? glow;
  final Widget body;
  final List<Widget> actions;

  /// À gauche du pied : un lien, un total.
  final Widget? leading;

  /// Le tampon « Versé · {montant} ».
  final Widget? overlay;

  const SalaryDialogFrame({
    super.key,
    required this.maxWidth,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.actions,
    this.hint,
    this.headerBottom,
    this.glow,
    this.leading,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) => ExpenseDialogFrame(
    maxWidth: maxWidth,
    wrap: (child) => Stack(
      children: [
        child,
        if (overlay case final overlay?) Positioned.fill(child: overlay),
      ],
    ),
    header: ExpenseDialogHeader(
      eyebrow: eyebrow,
      title: title,
      hint: hint,
      glow: glow,
      onClose: () => Navigator.of(context).pop(),
      bottom: headerBottom,
    ),
    body: body,
    leading: leading,
    actions: actions,
  );
}
