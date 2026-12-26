import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';

/// La disposition étroite des écrans RH · Personnel (spec §4.1) : elle se
/// décide sur la **fenêtre**, pas sur la largeur reçue — une 7″ en portrait
/// garde ses libellés entiers.
abstract final class HrWindow {
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax;
}
