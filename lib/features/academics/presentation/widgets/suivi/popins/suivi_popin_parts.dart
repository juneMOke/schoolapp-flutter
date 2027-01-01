import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied d'un aperçu : ‹ › « 1 sur 4 », et l'ouverture.
class PopinPager extends StatelessWidget {
  final int index;
  final int count;
  final ValueChanged<int> onIndex;
  final String label;

  /// Nul : le geste est éteint.
  final VoidCallback? onOpen;
  final IconData icon;

  /// Le geste est en route.
  final bool busy;

  /// Un bouton avant l'ouverture (« Fermer ») ; aucun par défaut.
  final Widget? secondary;

  /// `null` : « Précédent », « Suivant ».
  final String? previousTooltip;
  final String? nextTooltip;

  const PopinPager({
    super.key,
    required this.index,
    required this.count,
    required this.onIndex,
    required this.label,
    required this.onOpen,
    this.icon = Icons.assignment_outlined,
    this.busy = false,
    this.secondary,
    this.previousTooltip,
    this.nextTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget arrow(IconData icon, String tooltip, int target) => IconButton(
      tooltip: tooltip,
      onPressed: target < 0 || target >= count ? null : () => onIndex(target),
      icon: Icon(icon),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.bleuProfond,
        fixedSize: const Size.square(AppDimensions.minTouchTarget),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: AppColors.border),
        ),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        if (count > 1)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              arrow(
                Icons.chevron_left_rounded,
                previousTooltip ?? l10n.crsEvPrevious,
                index - 1,
              ),
              arrow(
                Icons.chevron_right_rounded,
                nextTooltip ?? l10n.crsEvNextOne,
                index + 1,
              ),
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.crsEvPosition(index + 1, count),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          const SizedBox.shrink(),
        if (secondary case final secondary?)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [secondary, _action],
          )
        else
          _action,
      ],
    );
  }

  Widget get _action =>
      KubaButton(label: label, icon: icon, busy: busy, onPressed: onOpen);
}

/// L'encart crème en tête d'un aperçu : ce qui attend l'enseignant.
class PopinNotice extends StatelessWidget {
  final Widget child;

  const PopinNotice({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.crsNoticeFrom, AppColors.crsNoticeTo],
      ),
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.crsNoticeBorder),
    ),
    child: child,
  );
}

/// Le titre d'une carte d'aperçu : icône, titre, précision.
class PopinCardTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? detail;

  const PopinCardTitle({
    super.key,
    required this.icon,
    required this.title,
    this.detail,
  });

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.sm,
    children: [
      Icon(
        icon,
        size: AppDimensions.agendaActionIcon,
        color: AppColors.bleuArdoise,
      ),
      Flexible(
        child: Semantics(
          header: true,
          child: Text(title, style: AppTypography.titleSmall),
        ),
      ),
      if (detail case final detail?)
        Text(
          detail,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
    ],
  );
}
