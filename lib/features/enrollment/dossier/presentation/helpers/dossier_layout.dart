import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';

/// Les paliers du dossier (§4.1, Q10, Q11), mesurés sur l'écran entier.
class DossierLayout {
  /// Sous 760 : disposition téléphone (repères 2 × 2, « À compléter » avant
  /// les sections, barre basse à libellés courts).
  final bool phone;

  /// Dès 976 (Q10) : colonne latérale de 320 dp, plus de barre basse.
  final bool side;

  /// Sous 480 de haut (Q11) : carte d'élève réduite.
  final bool low;

  /// « Fiche d'inscription » aussi dans la barre du haut (dès 900).
  final bool sheetInTopBar;

  const DossierLayout({
    required this.phone,
    required this.side,
    required this.low,
    required this.sheetInTopBar,
  });

  factory DossierLayout.of(Size size) => DossierLayout(
    phone: size.width < AppBreakpoints.detailCompactMax,
    side: size.width >= AppBreakpoints.sideBySideMin,
    low: size.height < AppBreakpoints.bannerCompactMaxHeight,
    sheetInTopBar:
        size.width >= AppBreakpoints.enrollmentJourneyActionLabelsMin,
  );

  static DossierLayout ofContext(BuildContext context) =>
      DossierLayout.of(MediaQuery.sizeOf(context));
}

/// Colonnes d'une grille de champs selon la largeur de la carte (Q10,
/// décision du 17/12) : une sous 560, deux jusqu'au seuil de trois de
/// l'assistant (640), trois au-delà — en lecture comme en modification.
int dossierFieldColumns(double cardWidth) =>
    cardWidth >= AppBreakpoints.asstFormGridThreeColMin
    ? 3
    : (cardWidth >= AppBreakpoints.formGridTwoColMin ? 2 : 1);

/// Carte assez large pour poser côte à côte (scolarité, pièces, frais).
bool dossierWideCard(double cardWidth) =>
    cardWidth >= AppBreakpoints.asstFormGridThreeColMin;
