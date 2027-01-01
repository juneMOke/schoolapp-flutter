import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_scope.dart';

/// L'entrée du sous-menu `fin-dash` : la page et ses cubits.
class FinDashScreen extends StatelessWidget {
  const FinDashScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TightTextTheme(child: FinDashScope(child: FinDashPage()));
}
