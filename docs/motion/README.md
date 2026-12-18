# Mouvement — kit ETEELO intégré au socle

Kit de Claude Design du 17/12/2026, intégré le même jour. Source : les specs
front v2 (§6.2 « Mouvement et retours ») et la maquette du Design System.

| Où | Quoi |
|---|---|
| `lib/core/theme/app_motion.dart` | jetons de durée et de courbe (dont `emphasis` 420, `travel` 720, `highlight` 900, `confirm` 1 100, `spring`) |
| `lib/core/constants/app_dimensions.dart` | distances et échelles (`motion*`) |
| `lib/core/theme/tokens/app_colors.dart` | couleurs de geste (`gesture*`), voiles (`motionScrim`, `motionConfirmVeil`) |
| `lib/core/components/motion/et_*.dart` | les 12 motifs du kit (tableau ci-dessous) |
| `test/core/components/motion/et_motion_patterns_test.dart` | leurs durées, courbes et états aux instants des pellicules |
| `docs/motion/motion_moments.json` | les 103 moments des 11 specs v2, et les pistes chiffrées des gestes clés (`tracks`) |

Les vidéos du kit (27 gestes, vitesse réelle puis ralenti ×4 avec compteur en
ms) ne sont pas versionnées : elles restent dans le dossier du kit livré par
Claude Design.

## Règles communes (toute l'app)

1. Rien n'apparaît, ne disparaît ni ne change d'état d'un coup : chaque changement visible a une entrée **et** une sortie.
2. Popin : voile en fondu ; la carte monte de 14 dp et passe de 0,97 à 1 (280 ms, ressort doux) ; sortie 220 ms. Sous 760 dp : feuille qui monte de 40 dp. → `EtPopinRoute`.
3. Geste depuis une popin : confirmation dans la popin (voile, tampon, coche), tenue 1 100 ms, fondu 200 ms, fermeture, mise à jour de la liste, puis **éclat** de la ligne concernée. → `EtConfirmOverlay` + `EtFlash`.
4. Geste sur une ligne qui quitte la liste : la ligne s'illumine, glisse de 28 dp et s'efface (500 ms) **avant** que la liste change. → `EteeloRowLeave`.
5. Mouvement réduit (`MediaQuery.disableAnimations`) : tout devient instantané, sans rien retirer d'autre (textes, badges, annonces, ordre des étapes).
6. Tablettes d'abord : le survol n'existe pas au doigt. Tout ce que le survol montre existe à l'appui ou au repos ; l'état « appui » est obligatoire. → `EtPressable`.
7. Rien ne bloque la saisie plus de 300 ms, sauf la confirmation d'un geste (≈ 1,1 s, voulue).

## Motifs

| Motif | Fichier | Maquette | Déjà dans le socle |
|---|---|---|---|
| `EtRiseIn`, `etCascade` | `et_rise_in.dart` | `rtbRise`, `pc-up`, `itbRowIn`, `pdIn` | `ResultsCascade`, `EteeloEntrance`, `DashboardArrival` (tempo des tableaux de bord) |
| `EtBump`, `EtShake`, `EtPulse` | `et_feedback.dart` | `bqpBump`, `pcShake`, arrivée de `bqpFly` | — |
| `EtFlash`, `EtHalo` | `et_flash_halo.dart` | `etFx.flash`, `fbmFlash` | `EteeloRowFlash` (tables) |
| `EtPopinRoute`, `etShowPopin`, `EtStepSwitcher` | `et_popin_route.dart` | `dsbPop`, `pcInR`/`pcInL` | — |
| `EtCountUp` | `et_count_up.dart` | `RtbCount` | `ResultsCount` (tableaux de bord) |
| `EtConfirmOverlay` | `et_confirm_overlay.dart` | `DsbModal.done` | — |
| `etFlyToCart` | `et_fly_to_cart.dart` | `bqpFly` | — |
| `EtPressable` | `et_pressable.dart` | `:active`, `:focus-visible` | — |

Un écran déjà branché sur un équivalent du socle le garde ; un geste neuf
prend le motif du kit.

## Coder le mouvement d'un écran

1. Filtrer `motion_moments.json` sur la spec de l'écran (champ `spec`) : chaque moment donne déclencheur, de → à, durées, jeton, enchaînement, mouvement réduit, motif.
2. N'utiliser que les jetons du socle et les motifs ci-dessus : aucune durée ni courbe en dur (le hook pre-commit le vérifie).
3. Pour les gestes clés, suivre les pistes chiffrées de `tracks` (début et durée de chaque élément).
4. Un moment `"ecart_a_trancher": true` prend le « défaut si pas de réponse » de la question ❓ de la spec.
5. **Ordre de vérité** : maquette rendue (vidéo, pellicule) > ce registre > le texte de la spec.
6. Tester chaque geste : avancer l'horloge par images de 16 ms aux instants de la pellicule, vérifier opacité, position, échelle.

## Choix en suspens

Le kit propose de ranger les durées de 340 à 600 ms de la maquette sur
`emphasis` (420 ms). Ce rangement n'est pas appliqué : les écrans déjà codés
gardent la durée de la maquette (cascade de liste 600 ms, panneaux 600 ms,
onglets 450 ms), jusqu'à une revue sur tablette.
