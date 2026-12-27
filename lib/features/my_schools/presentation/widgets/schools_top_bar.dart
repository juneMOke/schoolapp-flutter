import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:school_app_flutter/core/branding/branding_assets.dart';
import 'package:school_app_flutter/core/components/app_bars/dark_bar_parts.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/home/presentation/widget/home_navigation_ui_tokens.dart';
import 'package:school_app_flutter/features/home/presentation/widget/top_bar_parts/top_bar_logout_button.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre de « Mes écoles » : l'application, pas une école — ni sélecteur, ni
/// synchronisation, ni menu.
class SchoolsTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String userInitials;

  /// « Équipe ETEELO », la pastille d'or.
  final bool isTeam;

  const SchoolsTopBar({
    super.key,
    required this.title,
    required this.userInitials,
    this.isTeam = false,
  });

  static const double _logo = 38;

  @override
  Size get preferredSize => const Size.fromHeight(AppDimensions.topBarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Au téléphone, le titre « Écoles clientes » dit déjà qui regarde.
    final hasPill =
        isTeam &&
        MediaQuery.sizeOf(context).width >= MySchoolsDimensions.narrowMax;
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: AppDimensions.topBarHeight,
      titleSpacing: AppSpacing.xl,
      flexibleSpace: const KubaTopBarBackground(),
      title: Row(
        children: [
          ExcludeSemantics(
            child: SvgPicture.asset(
              BrandingAssets.symboleDarkBg,
              width: _logo,
              height: _logo,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.schoolApp,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.badge.copyWith(
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.3,
                    color: AppColors.orDoux,
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: AppColors.textOnDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (hasPill) const _TeamPill(),
        const TopBarLogoutButton(),
        const SizedBox(width: AppSpacing.md),
        Container(
          width: HomeNavigationUiTokens.topBarDividerWidth,
          height: HomeNavigationUiTokens.topBarDividerHeight,
          color: AppColors.textOnDark.withValues(alpha: 0.18),
        ),
        const SizedBox(width: AppSpacing.md),
        ExcludeSemantics(
          child: CircleAvatar(
            radius: HomeNavigationUiTokens.topBarActionSize / 2 - 2,
            backgroundColor: AppColors.textOnDark.withValues(alpha: 0.18),
            child: Text(
              userInitials,
              textScaler: TextScaler.noScaling,
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xl),
      ],
    );
  }
}

class _TeamPill extends StatelessWidget {
  const _TeamPill();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.md),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.orDoux.withValues(alpha: 0.14),
        borderRadius: AppRadius.brPill,
        border: Border.all(color: AppColors.orDoux.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 14,
              color: AppColors.orDoux,
            ),
            const SizedBox(width: AppSpacing.tight),
            Text(
              AppLocalizations.of(context)!.msTeam,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.orDoux,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
