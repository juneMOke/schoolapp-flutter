import 'dart:math' as math;

/// Les mesures de l'écran « Dossier d'un élève » (spec v2.1, maquette
/// `PiDossierView`). Gardées ici plutôt que dans `AppDimensions` : elles ne
/// servent qu'à cet écran.
abstract final class PdDim {
  /// Zone qui défile : 1 200 dp au plus, centrée (§4.1).
  static const double maxWidth = 1200;

  /// Colonne latérale (À compléter · actions · historique), dès 976 (Q10).
  static const double sideWidth = 320;

  // ── Dossier en fenêtre (spec v2.2, R15, M8) ───────────────────────────
  /// La fenêtre : 1 180 dp au plus, coins arrondis, marges autour.
  static const double windowMaxWidth = 1180;
  static const double windowRadius = 20;
  static const double windowMargin = 24;
  static const double windowMarginPhone = 12;

  /// La fenêtre monte de 18 dp en paraissant.
  static const double windowRise = 18;

  /// Flou du voile posé sur l'écran du dessous.
  static const double windowVeilBlur = 6;

  /// Écart entre deux blocs de la page.
  static const double blockGap = 16;

  // ── A · carte d'élève ──────────────────────────────────────────────────
  static const double photoWidth = 124;
  static const double photoHeight = 148;
  static const double photoCompactWidth = 84;
  static const double photoCompactHeight = 100;
  static const double photoRadius = 16;
  static const double photoBorder = 3;
  static const double cardAccent = 3;
  static const double cardInset = 28;
  static const double cardInsetCompact = 16;
  static const double nameSize = 34;
  static const double nameSizeCompact = 26;
  static const double initialsSize = 36;
  static const double chipHeight = 28;
  static const double chipDot = 8;
  static const double landmarkBar = 4;
  static const double landmarkIcon = 14;
  static const double callButton = 28;
  static const double callGlyph = 16;

  /// Sous ce plafond de largeur de carte, la photo passe au-dessus du nom.
  static const double cardSideBySideMin = 420;

  // ── C · sections ───────────────────────────────────────────────────────
  static const double sectionAccent = 4;
  static const double sectionIcon = 36;
  static const double sectionGlyph = 18;
  static const double sectionDot = 8;
  static const double editHeight = 36;
  static const double editGlyph = 15;
  static const double cellGap = 18;
  static const double tileIcon = 32;
  static const double guardianAvatar = 44;
  static const double guardianCardMaxWidth = 420;
  static const double feeBar = 8;
  static const double feePillHeight = 22;
  static const double dashWidth = 5;
  static const double dashGap = 4;

  // ── B, D, E ────────────────────────────────────────────────────────────
  static const double todoIcon = 32;

  /// M6 : la ligne « À compléter » glisse de 3 au survol.
  static const double todoSlide = 3;
  static const double historyDot = 28;
  static const double historyGlyph = 14;
  static const double historyLine = 1.5;
  static const double bottomBarPadding = 12;

  // ── Mouvement (M1, M5) ─────────────────────────────────────────────────
  /// M1 : les sections montent de 18 et passent de 0,99 à 1.
  static const double openRise = 18;
  static const double openFromScale = 0.99;

  /// M1 : la photo arrive tournée de −4° à 0,85, puis se pose.
  static const double photoFromTurn = -4 * math.pi / 180;
  static const double photoFromScale = 0.85;

  /// M5 : ombre au survol (0 12 28) ; « Modifier » de 0,8 à 1.
  static const double hoverShadowY = 12;
  static const double hoverShadowBlur = 28;
  static const double editRestOpacity = 0.8;

  // ── Modification (M2 à M4) ─────────────────────────────────────────────
  /// M2 : le bord d'une section ouverte, à la teinte du bloc.
  static const double editBorder = 1.5;

  /// La part de la fenêtre que le badge « En modification » peut prendre.
  static const double editBadgeShare = 0.4;

  /// La fenêtre « Quitter sans enregistrer ? » (img14).
  static const double leaveDialogMaxWidth = 500;

  /// M3 : le message rouge tremble (−5, +5, −3).
  static const List<double> shakeOffsets = [0, -5, 5, -3, 0];

  /// M2 : la barre d'enregistrement monte du bas.
  static const double barRise = 24;

  /// Barre sombre « Modifier le dossier » : hauteur de la zone d'actions.
  static const double editBarIcon = 18;

  /// Ombre au repos d'une carte.
  static const double restShadowY = 2;
  static const double restShadowBlur = 8;

  /// Teinte des fonds pâles (part de l'accent).
  static const int softPercent = 10;
  static const int faintPercent = 5;
  static const int linePercent = 30;
}
