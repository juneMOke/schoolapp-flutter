import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_errors_sheet.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/home/presentation/widget/home_navigation_ui_tokens.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_switcher_button.dart';
import 'package:school_app_flutter/features/home/presentation/widget/top_bar_parts/top_bar_logout_button.dart';
import 'package:school_app_flutter/features/home/presentation/widget/top_bar_parts/top_bar_notification_button.dart';
import 'package:school_app_flutter/features/home/presentation/widget/top_bar_parts/top_bar_profile_menu_button.dart';

class TopBarActions extends StatelessWidget {
  final bool isCompact;

  const TopBarActions({super.key, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SchoolSwitcherButton(),
        // Pastille d'état de synchro globale (source : SyncStatusCubit racine).
        BlocBuilder<SyncStatusCubit, SyncStatusState>(
          builder: (context, state) => SyncIndicator(
            status: state.status,
            lastSyncAtMs: state.lastSyncAtMs,
            iconOnly: isCompact,
            onDark: true,
            // Seul chemin de sortie de l'état terminal `SYNC_ERROR` : sans lui
            // la pastille « Conflit » est un cul-de-sac, l'écriture rejetée
            // étant invisible et non rejouable.
            //
            // Ouvrable AUSSI quand la file est retenue sans être en erreur
            // (dépendance non satisfaite, écriture d'un autre compte) : sinon
            // « À envoyer » est un cul-de-sac symétrique, où l'explication de
            // l'attente existe en base mais n'est atteignable par aucun geste.
            //
            // Et quand la LECTURE est incomplète (ADR-015 F1) : « Partiellement
            // à jour » serait le troisième cul-de-sac de la série, celui qui
            // annonce un manque sans jamais dire lequel.
            onTap:
                state.status == SyncStatus.syncConflict ||
                    state.hasHeldWork ||
                    state.hasIncompleteRead
                ? () => showSyncErrorsSheet(context)
                : null,
          ),
        ),
        const SizedBox(width: HomeNavigationUiTokens.topBarActionsGap),
        // La cloche n'ouvre encore rien : sur un téléphone, elle prendrait au
        // titre la place d'un geste qui n'existe pas.
        if (!isCompact) ...[
          TopBarNotificationButton(onPressed: () {}),
          const SizedBox(width: HomeNavigationUiTokens.topBarActionsGap),
          const TopBarLogoutButton(),
          const SizedBox(width: HomeNavigationUiTokens.topBarActionsGap),
          Container(
            width: HomeNavigationUiTokens.topBarDividerWidth,
            height: HomeNavigationUiTokens.topBarDividerHeight,
            color: AppColors.textOnDark.withValues(alpha: 0.18),
          ),
          const SizedBox(width: HomeNavigationUiTokens.topBarActionsGap),
        ],
        const TopBarProfileMenuButton(),
        SizedBox(
          width: isCompact
              ? HomeNavigationUiTokens.topBarCompactActionsEndPadding
              : HomeNavigationUiTokens.topBarDesktopActionsEndPadding,
        ),
      ],
    );
  }
}
