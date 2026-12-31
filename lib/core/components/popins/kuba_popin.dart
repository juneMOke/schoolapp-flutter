import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/keyboard/eteelo_submit_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/navigation/discard_changes_confirmation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/popins/kuba_head.dart';

/// Ouvre une popin au motif kuba : page floutée, au-dessus du menu,
/// montée de 14 px (feuille depuis le bas au téléphone).
Future<T?> showKubaPopin<T>(BuildContext context, Widget popin) =>
    etShowPopin<T>(context, (_) => popin, blurred: true, overShell: true);

/// La forme des popins v2 (Finances, Boutique) : tête kuba au
/// filet or, corps gris clair, pied blanc. Carte centrée ; feuille posée en
/// bas sous 760. Sur une fenêtre basse, tout défile ensemble.
class KubaPopin extends StatelessWidget {
  final String overtitle;
  final String title;

  /// Une tuile avant les titres (la classe, le type d'épreuve) ; `null` par
  /// défaut.
  final Widget? leading;

  /// Sous le titre, dans la tête (l'élève, le montant).
  final List<Widget> head;

  /// Une ligne sur toute la largeur de l'en-tête, sous le bouton de fermeture.
  final Widget? headFoot;

  /// Une bande fixe entre la tête et le corps (les étapes d'un assistant) ;
  /// `null` par défaut.
  final Widget? bar;
  final Widget body;
  final List<Widget> actions;
  final double width;
  final bool danger;

  /// Vrai pendant une écriture : ni ×, ni Échap, ni appui dehors.
  final bool locked;
  final VoidCallback? onSubmit;

  /// Posé par-dessus toute la carte (le tampon « Paiement encaissé »).
  final Widget? overlay;

  /// Remplace la rangée d'[actions] quand le pied dit plus que des boutons
  /// (sous-total d'un ajout au panier) ; `null` par défaut.
  final Widget? foot;

  /// Une saisie serait perdue : fermer (×, retour) la demande d'abord.
  final bool unsaved;

  const KubaPopin({
    super.key,
    required this.overtitle,
    required this.title,
    this.leading,
    this.head = const [],
    this.headFoot,
    this.bar,
    required this.body,
    this.actions = const [],
    this.width = AppDimensions.finCollectPopinWidth,
    this.danger = false,
    this.locked = false,
    this.onSubmit,
    this.overlay,
    this.foot,
    this.unsaved = false,
  });

  Future<void> _askThenClose(BuildContext context) async {
    final navigator = Navigator.of(context);
    if (await confirmDiscardChanges(context) && navigator.mounted) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sheet = size.width < AppBreakpoints.detailCompactMax;
    const radius = Radius.circular(AppDimensions.rtbPanelRadius);
    final shape = sheet
        ? const BorderRadius.vertical(top: radius)
        : const BorderRadius.all(radius);
    return PopScope(
      canPop: !locked && !unsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && unsaved && !locked) unawaited(_askThenClose(context));
      },
      child: Padding(
        // Le clavier pousse la popin au lieu de la couvrir.
        padding: MediaQuery.viewInsetsOf(context),
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: sheet ? Alignment.bottomCenter : Alignment.center,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: sheet ? double.infinity : width,
                maxHeight: size.height * AppDimensions.finCollectPopinMaxPart,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: shape,
                  boxShadow: AppElevation.shadowPop,
                ),
                child: Material(
                  color: AppColors.surfaceRaised,
                  borderRadius: shape,
                  clipBehavior: Clip.antiAlias,
                  child: EteeloSubmitShortcut(
                    onSubmit: locked ? null : onSubmit,
                    child: Stack(
                      children: [
                        _layout(context),
                        if (overlay case final o?) Positioned.fill(child: o),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final low =
          box.maxHeight / scale < AppDimensions.finCollectPopinPinnedMin;
      final content = ColoredBox(
        color: AppColors.finCollectPopinBody,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: body,
        ),
      );
      final column = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context),
          ?bar,
          if (low)
            content
          else
            Flexible(child: SingleChildScrollView(child: content)),
          // Sans action ni pied, la popin se ferme sur son corps.
          if (foot != null || actions.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.border),
            _foot(context),
          ],
        ],
      );
      return low ? SingleChildScrollView(child: column) : column;
    },
  );

  Widget _head(BuildContext context) => KubaHead(
    filet: true,
    danger: danger,
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.finCollectHeadSide,
      vertical: AppDimensions.finCollectHeadPadding,
    ),
    child: headFoot == null
        ? _titles(context)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [_titles(context), headFoot!],
          ),
  );

  Widget _titles(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Texte agrandi au téléphone : la largeur va au titre.
      if (leading case final tile?
          when !(MediaQuery.sizeOf(context).width <
                  AppBreakpoints.dialogCompactMax &&
              MediaQuery.textScalerOf(context).scale(1) > 1.2)) ...[
        tile,
        const SizedBox(width: AppSpacing.md),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KubaBannerOvertitle(overtitle, caps: false),
            Text(
              title,
              style: AppTypography.serifTitle.copyWith(
                color: AppColors.kubaBannerOn,
                fontSize: AppDimensions.finCollectName,
                fontWeight: FontWeight.w600,
              ),
            ),
            ...head,
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      KubaClose(
        bordered: false,
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: locked
            ? null
            : unsaved
            ? () => _askThenClose(context)
            : () => Navigator.of(context).pop(),
      ),
    ],
  );

  Widget _foot(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppDimensions.finCollectHeadPadding,
      AppSpacing.md,
      AppDimensions.finCollectHeadPadding,
      AppSpacing.md + MediaQuery.paddingOf(context).bottom,
    ),
    child:
        foot ??
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: actions,
        ),
  );
}

/// Une carte blanche dans le corps d'une popin.
class KubaPopinCard extends StatelessWidget {
  final Widget child;

  const KubaPopinCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: const BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brLg,
      border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
      boxShadow: AppElevation.shadowCard,
    ),
    child: child,
  );
}
