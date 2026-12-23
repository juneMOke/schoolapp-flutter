import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/keyboard/eteelo_submit_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_kuba_head.dart';

/// Ouvre une popin de l'encaissement : page floutée, au-dessus du menu,
/// montée de 14 px (feuille depuis le bas au téléphone).
Future<T?> showCollectPopin<T>(BuildContext context, Widget popin) =>
    etShowPopin<T>(context, (_) => popin, blurred: true, overShell: true);

/// La forme des popins de l'encaissement (maquettes 20 et 22) : tête kuba au
/// filet or, corps gris clair, pied blanc. Carte centrée ; feuille posée en
/// bas sous 760. Sur une fenêtre basse, tout défile ensemble.
class CollectPopin extends StatelessWidget {
  final String overtitle;
  final String title;

  /// Sous le titre, dans la tête (l'élève, le montant).
  final List<Widget> head;
  final Widget body;
  final List<Widget> actions;
  final double width;
  final bool danger;

  /// Vrai pendant une écriture : ni ×, ni Échap, ni appui dehors.
  final bool locked;
  final VoidCallback? onSubmit;

  /// Posé par-dessus toute la carte (le tampon « Paiement encaissé »).
  final Widget? overlay;

  const CollectPopin({
    super.key,
    required this.overtitle,
    required this.title,
    this.head = const [],
    required this.body,
    required this.actions,
    this.width = AppDimensions.finCollectPopinWidth,
    this.danger = false,
    this.locked = false,
    this.onSubmit,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sheet = size.width < AppBreakpoints.detailCompactMax;
    const radius = Radius.circular(AppDimensions.rtbPanelRadius);
    final shape = sheet
        ? const BorderRadius.vertical(top: radius)
        : const BorderRadius.all(radius);
    return PopScope(
      canPop: !locked,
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
          if (low)
            content
          else
            Flexible(child: SingleChildScrollView(child: content)),
          const Divider(height: 1, color: AppColors.border),
          _foot(context),
        ],
      );
      return low ? SingleChildScrollView(child: column) : column;
    },
  );

  Widget _head(BuildContext context) => CollectKubaHead(
    filet: true,
    danger: danger,
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.finCollectHeadSide,
      vertical: AppDimensions.finCollectHeadPadding,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KubaBannerOvertitle(overtitle, caps: false),
              Text(
                title,
                style: CollectLook.serif(
                  AppColors.kubaBannerOn,
                  AppDimensions.finCollectName,
                ),
              ),
              ...head,
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        CollectKubaClose(
          bordered: false,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: locked ? null : () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );

  Widget _foot(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppDimensions.finCollectHeadPadding,
      AppSpacing.md,
      AppDimensions.finCollectHeadPadding,
      AppSpacing.md + MediaQuery.paddingOf(context).bottom,
    ),
    child: Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: actions,
    ),
  );
}

/// Une carte blanche dans le corps d'une popin.
class CollectPopinCard extends StatelessWidget {
  final Widget child;

  const CollectPopinCard({super.key, required this.child});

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
