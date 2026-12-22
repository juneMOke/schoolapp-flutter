import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_layout.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_navigation_provider.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell_location_sync.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell_tab_title.dart';

class HomePage extends StatelessWidget {
  /// L'écran porté par l'adresse (`/home/{sousMenu}`) ; `null` : l'Accueil.
  final String? subMenuId;

  const HomePage({super.key, this.subMenuId});

  @override
  Widget build(BuildContext context) => ShellNavigationProvider(
    subMenuId: subMenuId,
    child: ShellLocationSync(
      subMenuId: subMenuId,
      child: const ShellTabTitle(child: ShellLayout()),
    ),
  );
}
