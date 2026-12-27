/// Cotes de « Mes écoles » et du sélecteur (maquette 01-54).
abstract final class MySchoolsDimensions {
  // Sélecteur de la barre du haut.
  static const double switcherHeight = 44;
  static const double switcherWidth = 240;
  static const double switcherBadge = 32;
  static const double switcherRadius = 12;

  /// Sous cette largeur de fenêtre, l'écusson seul (R15).
  static const double switcherFullMin = 1000;
  static const double menuWidth = 340;
  static const double menuGap = 8;
  static const double menuMaxHeight = 448;
  static const double menuRow = 48;
  static const double menuRadius = 16;
  static const double menuDrop = 6;

  /// Au-delà, la liste se cherche (R15).
  static const int searchFrom = 6;

  // Page.
  static const double pageMax = 1240;

  /// Sous cette largeur, disposition étroite (§04.1).
  static const double narrowMax = 700;
  static const double cardMin = 340;
  static const double cardBadge = 50;
  static const double cardBadgeRadius = 14;
  static const double cardGap = 17;
  static const double cardButton = 40;
  static const double bannerBadge = 52;
  static const int bannerBadges = 5;
  static const double tabUnderline = 3;
  static const double gauge = 5;
  static const double cardHoverLift = 4;
  static const double stripHeight = 3;

  // Fiche.
  static const double sheetWidth = 560;
  static const double sheetSlide = 48;

  /// Des cartes jusqu'à ce nombre, une liste au-delà (A5).
  static const int cardsUpTo = 8;
}
