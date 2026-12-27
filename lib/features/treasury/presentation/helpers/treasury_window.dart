import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';

/// La disposition étroite des écrans de la trésorerie (libellés courts,
/// onglets pleine largeur, bandeau resserré) : elle se décide sur la
/// **fenêtre**, pas sur la largeur reçue.
abstract final class TreasuryWindow {
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax;
}
