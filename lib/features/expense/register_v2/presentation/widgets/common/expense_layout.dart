import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Les seuils des écrans Dépenses (spec §04.1) : étroit sous 760 de largeur
/// *reçue par la page*, donc menu latéral déduit dès qu'il est affiché.
abstract final class ExpenseLayout {
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width <
      AppBreakpoints.detailCompactMax + AppTheme.sidebarCollapsedWidth;

  static bool isPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.phoneNarrowMax;

  /// L'air en tête de page ; `null` : celui de toutes les pages.
  static double? pageTop(BuildContext context) =>
      isPhone(context) ? AppSpacing.lg : null;
}
