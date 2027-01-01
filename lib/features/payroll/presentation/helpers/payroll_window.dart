import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';

/// La disposition étroite des écrans v2 de la paie (§4.1) : elle se décide
/// sur la **fenêtre**, tableaux en cartes et bandeau empilé.
abstract final class PayrollWindow {
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
}
