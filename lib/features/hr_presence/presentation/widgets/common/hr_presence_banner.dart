import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau des quatre écrans RH · Présences : surtitre, titre, phrase,
/// actions à droite (dessous quand la page est étroite), puis les blocs de
/// l'écran — tuiles, onglets, jour affiché.
class HrPresenceBanner extends StatelessWidget {
  final String title;

  /// La phrase sous le titre ; `null` : aucune.
  final String? intro;

  /// La largeur reçue par la page : décide si les actions tiennent à droite.
  final double width;

  /// La pastille du réseau, puis les boutons.
  final List<Widget> actions;

  /// Les blocs sous la tête, séparés d'un même espace.
  final List<Widget> children;

  /// Registre et Récapitulatif : le liseré tricolore en pied et un trait sous
  /// la tête, au lieu du filet or en tête.
  final bool ledger;

  /// Le surtitre ; `null` — le défaut — : « RH · Présences ».
  final String? eyebrow;

  const HrPresenceBanner({
    super.key,
    required this.title,
    required this.width,
    this.intro,
    this.actions = const [],
    this.children = const [],
    this.ledger = false,
    this.eyebrow,
  });

  static const _wide = EdgeInsets.fromLTRB(
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerTop,
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerInsetV,
  );

  @override
  Widget build(BuildContext context) {
    final narrow = HrWindow.isNarrow(context);
    return KubaBanner(
      stripe: ledger,
      goldFilet: !ledger,
      child: Padding(
        padding: narrow ? EdgeInsets.zero : _wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(context, narrow),
            if (ledger && children.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              const Divider(
                height: 1,
                color: AppColors.calendarBannerTileBorder,
              ),
            ],
            for (final child in children) ...[
              const SizedBox(height: AppSpacing.lg),
              child,
            ],
          ],
        ),
      ),
    );
  }

  Widget _head(BuildContext context, bool narrow) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(
          eyebrow ?? AppLocalizations.of(context)!.hrPresenceEyebrow,
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppTypography.serifTitle.copyWith(
              color: AppColors.kubaBannerOn,
              fontSize: narrow
                  ? AppTypography.headlineMedium.fontSize
                  : AppTypography.headlineLarge.fontSize,
            ),
          ),
        ),
        if (intro case final text?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
      ],
    );
    if (actions.isEmpty) return texts;
    final trailing = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: actions,
    );
    if (width < AppBreakpoints.detailCompactMax) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          texts,
          const SizedBox(height: AppSpacing.md),
          trailing,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: texts),
        const SizedBox(width: AppSpacing.lg),
        trailing,
      ],
    );
  }
}
