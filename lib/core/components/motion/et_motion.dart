import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Les fondations du kit de mouvement ETEELO (Claude Design, 17/12/2026).
///
/// Les motifs `Et*` reproduisent la maquette ; les specs v2 (§6.2) et le
/// registre `docs/motion/motion_moments.json` y renvoient par leur nom.
/// Règles communes, toute l'app :
/// 1. rien n'apparaît, ne disparaît ni ne change d'état d'un coup ;
/// 2. mouvement réduit (`MediaQuery.disableAnimations`) : tout devient
///    instantané, sans rien retirer d'autre (textes, badges, annonces) ;
/// 3. tablettes d'abord : ce que le survol montre existe aussi à l'appui ou
///    au repos ;
/// 4. rien ne bloque la saisie plus de 300 ms, sauf la confirmation tenue
///    d'un geste (≈ 1,1 s, voulue).

/// Vrai si l'utilisateur a demandé moins d'animations (réglage système).
bool etReduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// La durée à utiliser : zéro en mouvement réduit.
Duration etDuration(BuildContext context, Duration d) =>
    etReduceMotion(context) ? Duration.zero : d;

/// Le délai d'un élément dans une cascade : [step] par rang, au plus
/// [maxSteps] rangs décalés.
Duration etCascadeDelay(
  int index, {
  Duration step = AppMotion.cascadeStep,
  int maxSteps = AppMotion.cascadeMaxSteps,
}) => step * (index < maxSteps ? index : maxSteps);

/// Les couleurs d'un geste : encre ([strong]) et fond doux ([soft]).
enum EtTone {
  ok(AppColors.gestureOk, AppColors.gestureOkSoft),
  info(AppColors.info, AppColors.gestureInfoSoft),
  warn(AppColors.gestureWarn, AppColors.gestureWarnSoft),
  danger(AppColors.error, AppColors.gestureDangerSoft),
  neutral(AppColors.gestureNeutral, AppColors.gestureNeutralSoft);

  const EtTone(this.strong, this.soft);
  final Color strong;
  final Color soft;
}
