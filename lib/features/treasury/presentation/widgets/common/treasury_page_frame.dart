import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_reconnect.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le cadre commun des trois pages de la trésorerie : le fond, la relecture
/// (page tirée, F5, retour du réseau, file d'envoi vidée) et l'état du réseau.
class TreasuryPageFrame extends StatelessWidget {
  final String title;
  final Future<void> Function() onRefresh;

  /// Faux pour un écran qui tient lui-même son F5.
  final bool keyboard;
  final Widget Function(BuildContext context, bool online) builder;

  const TreasuryPageFrame({
    super.key,
    required this.title,
    required this.onRefresh,
    required this.builder,
    this.keyboard = true,
  });

  @override
  Widget build(BuildContext context) => TightTextTheme(
    child: PageRefreshScope(
      keyboard: keyboard,
      // La file d'envoi vidée, le compteur « pas encore envoyés » tombe.
      refreshOnSynced: true,
      onRefresh: onRefresh,
      child: DashboardMotionScope(
        motion: DashboardMotion.v21,
        child: AppPageBackground(
          width: PageContentWidth.wide,
          scrollable: true,
          // Dans la coquille, sa barre d'en-tête nomme déjà l'écran.
          appBar: ShellChrome.wraps(context)
              ? null
              : ModuleTopBar(
                  eyebrow: AppLocalizations.of(context)!.menuTreasury,
                  title: title,
                ),
          child: OnlineOnly(
            builder: (context, online) => TreasuryReconnect(
              online: online,
              onReconnect: () => unawaited(onRefresh()),
              child: builder(context, online),
            ),
          ),
        ),
      ),
    ),
  );
}
