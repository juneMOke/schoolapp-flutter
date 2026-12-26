import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';

/// Un cadre blanc de la page : médaillon, titre, une phrase, un filet, puis
/// son contenu.
class SalaryPanel extends StatelessWidget {
  final IconData icon;
  final Color ink;
  final Color soft;
  final String title;
  final String hint;
  final Widget child;

  const SalaryPanel({
    super.key,
    required this.icon,
    required this.ink,
    required this.soft,
    required this.title,
    required this.hint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => ExpenseOverviewPanel(
    icon: icon,
    tone: ink,
    toneSoft: soft,
    title: title,
    subtitle: hint,
    child: child,
  );
}
