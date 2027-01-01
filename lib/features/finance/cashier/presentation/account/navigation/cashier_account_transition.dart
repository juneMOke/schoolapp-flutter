import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_navigation_mode.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_side_menu_frame.dart';

/// Une page de l'encaissement (compte, encaisser) : elle garde le menu de
/// l'école et la barre d'en-tête, comme dans la maquette.
///
/// Dès 760, seul le contenu bouge : il glisse de 28 px depuis la droite
/// (M3, M7), le menu reste en place ; au retour la page part d'un coup et
/// c'est celle d'avant qui revient de la gauche ([CashierReturnGlide]).
/// Dessous, un volet plein écran monte sur un voile (M4).
CustomTransitionPage<T> cashierPage<T>(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  final wide = _menuStays(context);
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: wide ? AppMotion.stepIn : AppMotion.layout,
    reverseTransitionDuration: wide ? Duration.zero : AppMotion.standard,
    transitionsBuilder: wide ? _still : _narrowTransition,
    child: ShellSideMenuFrame(
      subMenuId: MenuConstants.facturationsId,
      topBar: true,
      // Même arbre dans les deux formes : une rotation ne recrée jamais la
      // page, et la saisie en cours survit.
      child: TightTextTheme(child: _EnterGlide(child: child)),
    ),
  );
}

/// Le menu reste à côté de la page : elle bouge seule, sans voile. Sinon
/// (téléphone) elle recouvre tout l'écran. Lu sur la fenêtre : dans le cadre
/// du menu, `MediaQuery` ne donne que la largeur de la page.
bool _menuStays(BuildContext context) {
  final view = View.of(context);
  return !ShellNavigationMode.forWidth(
    view.physicalSize.width / view.devicePixelRatio,
  ).isDrawer;
}

/// Marge haute d'une page à fil d'Ariane : la rangée fait déjà 48. `null`
/// sous 760, où il n'y a pas de fil.
double? cashierCrumbTop(BuildContext context) =>
    MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax
    ? null
    : AppSpacing.xs;

Widget _still(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) => child;

/// M4 : voile en fondu ; le volet monte de 40 px au téléphone, glisse de
/// 40 px depuis la droite en tablette portrait. Mouvement réduit : en place.
Widget _narrowTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (etReduceMotion(context)) return child;
  final phone =
      MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax;
  const slide = AppDimensions.finBillAccountSlideNarrow;
  return Stack(
    fit: StackFit.expand,
    children: [
      FadeTransition(
        opacity: animation,
        child: const ColoredBox(color: AppColors.motionScrim),
      ),
      _Glide(
        animation: animation,
        from: phone ? const Offset(0, slide) : const Offset(slide, 0),
        child: child,
      ),
    ],
  );
}

/// Le contenu qui arrive avec sa page (M3, M7).
class _EnterGlide extends StatelessWidget {
  final Widget child;

  const _EnterGlide({required this.child});

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    // Le fond de la page, sous le contenu encore transparent.
    return ColoredBox(
      color: AppColors.surface,
      child: _Glide(
        // Mouvement réduit, ou volet plein écran : en place, dans le
        // même arbre.
        animation:
            animation == null || etReduceMotion(context) || !_menuStays(context)
            ? kAlwaysCompleteAnimation
            : animation,
        // Une page étroite à côté du menu (tablette portrait) monte
        // comme un volet ; une page large glisse de la droite.
        from: MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax
            ? const Offset(0, AppDimensions.finBillAccountSlideNarrow)
            : const Offset(AppDimensions.finBillAccountSlideWide, 0),
        child: child,
      ),
    );
  }
}

/// La page d'avant, qui revient de la gauche quand on ferme la suivante
/// (M5) : rejoué à chaque nouveau [trigger], jamais à l'ouverture.
class CashierReturnGlide extends StatefulWidget {
  final int trigger;
  final Widget child;

  const CashierReturnGlide({
    super.key,
    required this.trigger,
    required this.child,
  });

  @override
  State<CashierReturnGlide> createState() => _CashierReturnGlideState();
}

class _CashierReturnGlideState extends State<CashierReturnGlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.stepIn,
    value: 1,
  );

  @override
  void didUpdateWidget(CashierReturnGlide old) {
    super.didUpdateWidget(old);
    if (old.trigger == widget.trigger || etReduceMotion(context)) return;
    // Au téléphone, le volet redescend sur une page immobile (M4).
    if (!_menuStays(context)) return;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Glide(
    animation: _c,
    from: const Offset(-AppDimensions.finBillAccountSlideWide, 0),
    child: widget.child,
  );
}

class _Glide extends StatelessWidget {
  final Animation<double> animation;
  final Offset from;
  final Widget child;

  const _Glide({
    required this.animation,
    required this.from,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = AppMotion.spring.transform(animation.value.clamp(0.0, 1.0));
      return Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(offset: from * (1 - t), child: child),
      );
    },
  );
}
