import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:flutter/material.dart';

class AppTypography {
  AppTypography._();

  /// Plafond de l'agrandissement du texte demandé par le système. Au-delà de
  /// ×1,3, les hauteurs plancher (cartes KPI, bandeaux, catalogue) rognent le
  /// texte sur un téléphone ; en deçà, le réglage de l'utilisateur est servi
  /// tel quel.
  static const double maxTextScaleFactor = 1.3;

  static const displayLarge = TextStyle(
    fontFamily: 'Lora',
    fontSize: 40,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const displayMedium = TextStyle(
    fontFamily: 'Lora',
    fontSize: 32,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Un titre en toutes lettres : [displayMedium] sans chiffres tabulaires,
  /// qui élargissent aussi l'espace entre les mots de Lora.
  static const serifTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 32,
    fontWeight: FontWeight.w600,
  );

  /// Titre d'une fenêtre d'Inscriptions v2 sur le bandeau sombre (maquettes :
  /// 21, sans chiffres tabulaires, qui doublent l'espace entre les mots).
  static const serifDialogTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 21,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.textOnDark,
  );

  static const headlineLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );

  static const headlineMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 22,
    fontWeight: FontWeight.w600,
  );

  static const titleLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const titleMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const titleSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const bodyLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static const bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  static const bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );

  static const labelLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const labelMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  /// Le corps des listes et des cartes Finances v2 (maquette : 13), entre
  /// [bodySmall] et [bodyMedium] ; la graisse et la couleur par `copyWith`.
  static const finance = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    height: 1.3,
    letterSpacing: 0,
  );

  static const labelSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );

  /// L'interlettrage d'un surtitre en capitales (« FICHE DE L'AGENT ») : il
  /// aère un texte court que les capitales serrent.
  static const double eyebrowLetterSpacing = 1.2;

  /// L'interlettrage, plus discret, des intitulés en capitales d'un tableau
  /// ou d'une feuille (bulletin de paie) : lus en série, ils ne doivent pas
  /// s'étaler.
  static const double capsLetterSpacing = 0.6;

  /// Un surtitre : quelques mots en capitales au-dessus d'un titre. La
  /// couleur dépend du fond — à poser par `copyWith`.
  static const eyebrow = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: eyebrowLetterSpacing,
  );

  /// Un intitulé en capitales d'un tableau ou d'une feuille.
  static const labelCaps = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: capsLetterSpacing,
  );

  /// Le texte courant et les commandes du bandeau Résultats.
  static const resultsBannerText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const resultsBannerControl = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// « P3 », « Examen » : une case de la frise du bandeau Résultats.
  static const resultsFriseCode = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  /// Le nom d'un domaine ou d'une branche, dans la grille du bulletin.
  static const coteGridBand = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
  );

  /// Le nom d'un cours, et son barème dessous.
  static const coteGridCourse = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.15,
    letterSpacing: 0,
  );
  static const coteGridScale = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.1,
    letterSpacing: 0,
  );

  /// Un chiffre de la grille du bulletin : sommes, totaux, maxima.
  static const coteGridFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: 0,
  );

  /// La note d'une case du bulletin.
  static const coteGridNote = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: 0,
  );

  /// Un chiffre clé sur l'en-tête sombre du bulletin.
  static const coteHeaderKpi = TextStyle(
    fontFamily: 'Lora',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.5,
  );

  /// Le nom de l'élève sur ce même en-tête.
  static const coteHeaderName = TextStyle(
    fontFamily: 'Inter',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0,
  );

  /// Un élève et son pourcentage, dans la liste.
  static const coteListName = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.35,
    letterSpacing: 0,
  );

  /// Une touche du clavier (« Entrée »).
  static const coteKeyCap = TextStyle(
    fontFamily: 'Roboto Mono',
    fontSize: 10,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const money = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Formulaires — Lora pour chaleur éditoriale
  //
  // Le libellé d'un champ est en vrai gras (Lora Bold) : il se distingue de
  // la valeur saisie (Inter normal) au premier coup d'œil.
  static const labelFormLarge = TextStyle(
    fontFamily: 'Lora',
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );

  /// Libellé d'un champ sur poste (`AppBreakpoints.expanded` et plus) : un cran
  /// au-dessus, la distance de lecture d'un écran de bureau étant plus grande.
  static const labelFormDesktop = TextStyle(
    fontFamily: 'Lora',
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  /// Valeur saisie dans un champ sur poste (téléphone et tablette :
  /// [bodyMedium]).
  static const formValueDesktop = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );

  static const labelFormMedium = TextStyle(
    fontFamily: 'Lora',
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  static const formValueMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const formValueSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  // Numéro de pastille du stepper — chiffres tabulaires (largeur stable).
  /// L'année du bandeau « Année en cours » (maquette : serif 600 30).
  static const calendarHeroYear = TextStyle(
    fontFamily: 'Lora',
    fontSize: 30,
    fontWeight: FontWeight.w600,
    height: 1,
  );

  /// L'année d'une carte de calendrier (maquette : serif 600 18).
  static const calendarCardYear = TextStyle(
    fontFamily: 'Lora',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.1,
  );

  /// Le titre d'un calendrier ouvert (maquette : serif 600 26 ; replié 21).
  static const calendarDetailTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 1.1,
  );
  static const calendarDetailTitleCompact = TextStyle(
    fontFamily: 'Lora',
    fontSize: 21,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );

  /// Le chiffre d'une tuile du bandeau (maquette : serif 600 20).
  static const calendarTileValue = TextStyle(
    fontFamily: 'Lora',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1,
  );

  /// Un compteur à chiffres fixes (légende, listes).
  static const calendarCount = TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// L'intitulé d'une ligne d'élément : liste du mois (600 13), vue Liste
  /// (600 14).
  static const calendarRowTitleSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
  static const calendarRowTitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  /// Le libellé d'une bande du mois (maquette : 600 11).
  static const calendarBand = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  static const stepNumber = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Résultats ▸ Bulletins : le titre du bandeau (« Bulletins · Classe 7e A
  /// · 4ème période »), serif comme la maquette.
  static const bulletinsBandTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );

  /// Le titre du bandeau des pages Résultats, au téléphone.
  static const resultsBannerTitleCompact = TextStyle(
    fontFamily: 'Lora',
    fontSize: 21,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  /// Saisie des notes : le cours ouvert, l'élève montré au téléphone.
  static const coteBarTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  /// La note en grand, un élève à la fois.
  static const coteOneNote = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );

  /// Saisie des notes : le titre du bandeau (« Classe 7e A · 3ème période »).
  static const coteBandTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );

  // Résultats ▸ Tableau de bord v2 : tailles relevées sur la maquette.
  static const rdHeroTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 30,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.25,
  );
  static const rdHeroTitleCompact = TextStyle(
    fontFamily: 'Lora',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
  );
  static const rdTileFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 27,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const rdRingFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// La phrase sous le titre d'une carte (maquette : 12,5).
  static const rdCardNote = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// Les mentions sous un nom ou un chiffre (maquette : 11,5).
  static const resultsStepTag = TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    height: 1.4,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const rdMicro = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11.5,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const rdRateFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 54,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: -1,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const rdStatFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const rdSerif = TextStyle(
    fontFamily: 'Lora',
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0,
  );

  /// L'écran d'un élève à la cérémonie : son rang, puis son nom.
  static const TextStyle rpvCeremonyPlace = TextStyle(
    fontFamily: 'Inter',
    fontSize: 80,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: 0,
  );
  static const TextStyle rpvCeremonyName = TextStyle(
    fontFamily: 'Lora',
    fontSize: 76,
    fontWeight: FontWeight.w600,
    height: 1.15,
    letterSpacing: 0,
  );

  static const rdClassName = TextStyle(
    fontFamily: 'Lora',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
  );
  static const rdTab = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
  );
  static const rdFriseValue = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Dépenses v2 : tailles relevées sur la maquette.
  static const depHeroOver = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.6,
  );
  static const depHeroTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const depDialogTitle = TextStyle(
    fontFamily: 'Lora',
    fontSize: 21,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.kubaBannerOn,
  );
  static const depDialogAmount = TextStyle(
    fontFamily: 'Inter',
    fontSize: 30,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.kubaBannerOn,
  );
  static const depHeroText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13.5,
    height: 1.5,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const depControl = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12.5,
    height: 1.4,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
  static const depMicro = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11.5,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const depMonth = TextStyle(
    fontFamily: 'Inter',
    fontSize: 9,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
  static const depAction = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// Le chiffre d'une carte du Tableau de bord.
  static const depTdbFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const depTdbTitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const depTileFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20.5,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const depTileFigureNext = TextStyle(
    fontFamily: 'Inter',
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  // Agenda & Horaires v2.
  static const agendaTileFigure = TextStyle(
    fontFamily: 'Inter',
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const agendaTileFigureNarrow = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const agendaHeroYear = TextStyle(
    fontFamily: 'Lora',
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  // Calendrier d'une année v2 : le numéro d'un jour de l'agenda.
  static const agdYearDayNumber = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Agenda ▸ Calendriers scolaires v2.
  static const agdCalStrong = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
}
