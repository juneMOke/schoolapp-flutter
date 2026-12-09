import 'package:flutter/animation.dart';

/// Tokens motion UI globaux (animations + throttling d'actions UI).
/// Source unique pour les surfaces UI transverses (Home, Enrollment, Finance, ...).
class AppMotion {
  const AppMotion._();

  static const Duration micro = Duration(milliseconds: 130);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration entrance = Duration(milliseconds: 260);
  static const Duration layout = Duration(milliseconds: 280);
  // Entrée ample d'une page d'atterrissage (Accueil) : le contenu se pose au
  // lieu d'apparaître.
  static const Duration entranceSlow = Duration(milliseconds: 550);
  // Décalage entre deux éléments d'une entrée en cascade.
  static const Duration stagger = Duration(milliseconds: 60);
  static const Duration stepIn = Duration(milliseconds: 340);
  static const Duration pop = Duration(milliseconds: 420);

  /// Un reflet qui traverse une carte, une seule fois.
  static const Duration shine = Duration(milliseconds: 900);

  /// Une pulsation lente : l'anneau du dernier point d'une courbe.
  static const Duration pulse = Duration(milliseconds: 1800);
  static const Duration skeletonPulse = Duration(milliseconds: 1500);
  // Tour complet d'un indicateur en rotation (spinner « processing »).
  static const Duration spinnerCycle = Duration(milliseconds: 900);
  static const Duration actionCooldown = Duration(milliseconds: 600);
  static const Duration refreshCooldown = Duration(milliseconds: 700);
  static const Duration tooltipShowDuration = Duration(seconds: 3);
  // Photo de l'élève : la modale se ferme seule une fois la photo
  // enregistrée ; en séance, le flash laisse voir la photo avant l'élève
  // suivant.
  static const Duration photoSavedAutoClose = Duration(milliseconds: 1400);
  static const Duration photoSessionAdvance = Duration(milliseconds: 1500);
  // Retour Android à l'Accueil : le second appui dans cette fenêtre quitte
  // l'app ; le message qui l'annonce reste affiché le même temps.
  static const Duration exitConfirmWindow = Duration(seconds: 2);

  // Saisie des notes : l'envoi part après ce silence, pour regrouper les
  // cellules d'une même rafale de frappes.
  static const Duration autosaveDebounce = Duration(milliseconds: 700);
  // Saisie des notes : le temps qu'une cellule remplacée par une écriture plus
  // récente reste surlignée.
  static const Duration changedCellHighlight = Duration(seconds: 2);

  static const Curve inCurve = Curves.easeInCubic;
  static const Curve outCurve = Curves.easeOutCubic;
  static const Curve gentleOut = Curves.easeOut;
}
