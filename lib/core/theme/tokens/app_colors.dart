import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Groupe 1 - couleurs de marque
  static const bleuArdoise = Color(0xFF1B4D6B);
  static const bleuProfond = Color(0xFF0E2D42);
  static const terreCuite = Color(0xFFB85C2C);
  static const orDoux = Color(0xFFD9A24E);
  // Dossier discipline (coquille fiche élève) — accents d'onglet & teintes de
  // panneau (terre-cuite Discipline, bleu-ardoise Présence).
  static const terreCuiteDark = Color(0xFF9A4A21);
  static const terreCuiteSoft = Color(0xFFF7EBE3);

  /// Terre cuite à 70 % — les barres « non mises en avant » du graphique
  /// d'évolution des dépenses.
  static const terreCuiteMuted = Color(0xB3B85C2C);
  static const bleuArdoiseSoft = Color(0xFFEBF2F7);

  /// Bleu ardoise éclairci — dernier arrêt des dégradés de surface sombre
  /// (bandeau d'accueil), pour que la lumière file vers la droite.
  static const bleuArdoiseLight = Color(0xFF23587A);
  static const vertSavane = Color(0xFF3D6B4A);
  static const blancCasse = Color(0xFFFAFAF7);
  static const papier = Color(0xFFF1EDE2);
  static const noirChaud = Color(0xFF2C2A26);

  // Groupe 2 - couleurs semantiques
  static const success = vertSavane;
  static const warning = Color(0xFFD68910);

  /// L'encre de [warning] : [warning] fonde une pastille mais ne s'écrit pas
  /// sur blanc (2,8:1), et l'ocre `#A66A00` de la maquette n'y tient que
  /// 4,48:1 — sous le seuil. 5,7:1 sur blanc, 5,4:1 sur le fond de page,
  /// 4,9:1 sur papier.
  static const warningInk = Color(0xFF8F5C00);
  static const error = Color(0xFFC0392B);
  static const info = Color(0xFF2E6E8E);

  /// Couleurs de geste (règle commune du mouvement, spec v2.1 §6.2) : encre
  /// et fond doux. ok = [success], info = [info], danger = [error].
  static const gestureInfoSoft = Color(0xFFE6F1F7);
  static const gestureDangerSoft = Color(0xFFFBEAE7);
  static const gestureShadow = Color(0x1F0F2233);

  /// Couleurs de geste du kit de mouvement (`EtTone`) : encre et fond doux.
  static const gestureOk = Color(0xFF2F7A4A);
  static const gestureOkSoft = Color(0xFFE7F4EC);
  static const gestureWarn = Color(0xFFA66A00);
  static const gestureWarnSoft = Color(0xFFFBF1DF);
  static const gestureNeutral = Color(0xFF5E6E7A);
  static const gestureNeutralSoft = Color(0xFFEEF2F5);

  /// Reflet d'un bouton principal (`EtShine`) ; ombre d'une carte soulevée.
  static const motionShine = Color(0x59FFFFFF);
  static const motionShineClear = Color(0x00FFFFFF);

  /// Encaisser v2 : fond des groupes, de la bascule $/FC et des popins, bord
  /// d'un champ ; halo de la page « Paiement encaissé » ; fin du bandeau
  /// d'une popin d'abandon.
  static const finCollectLateWash = Color(0xFFFDF1EE);
  static const finCollectLateInk = Color(0xFFB03A2E);
  static const finCollectNextWash = Color(0xFFF4F7F9);
  static const finCollectNextInk = Color(0xFF33424D);
  static const finCollectIdleInk = Color(0xFF6F7F8B);
  static const finCollectSwitch = Color(0xFFEEF2F5);
  static const finCollectFieldBorder = Color(0xFFC7D6E1);
  static const finCollectFieldTint = Color(0xFFF6FAFC);
  static const finCollectCheckBorder = Color(0xFFB4C1CB);
  static const finCollectPopinBody = Color(0xFFF6F8FB);
  static const finCollectDoneWash = Color(0xFFE9F5EC);
  static const finCollectAbandonEnd = Color(0xFF31475C);
  static const motionLiftShadow = Color(0x1F0E2D42);
  static const motionLiftShadowNone = Color(0x000E2D42);

  /// Voile d'une popin (bleu profond à 55 %) ; voile d'une confirmation
  /// tenue (gris très clair à 88 %).
  static const motionScrim = Color(0x8C0E2D42);
  static const motionConfirmVeil = Color(0xE0F6F8FA);

  /// Le fond d'une ligne survolée d'un tableau de bord (M4) et sa forme
  /// transparente, pour un fondu sans saut de teinte.
  static const rowHoverWash = Color(0xFFF4F7FA);

  /// Fond chaud d'une ligne d'élève survolée (kit de mouvement, Première
  /// inscription M3 : #FBF3EE).
  static const rowHoverWarm = Color(0xFFFBF3EE);
  static const rowHoverWashNone = Color(0x00F4F7FA);

  // Groupe 3 - couleurs fonctionnelles
  static const textPrimary = noirChaud;
  static const textSecondary = Color(0xFF5C5852);
  static const textMuted = Color(0xFF8C8478);
  static const textOnDark = blancCasse;
  static const surface = blancCasse;
  static const surfaceAlt = papier;
  static const surfaceCool = Color(0xFFF1F5F3);
  static const surfaceRaised = Color(0xFFFFFFFF);

  /// Pastille d'un code (matricule) : gris froid de la maquette v2, qui se
  /// détache sur une ligne claire comme sur une ligne éclairée (pêche).
  static const codeChipSurface = Color(0xFFEFF3F6);
  static const codeChipBorder = Color(0xFFD0D9E0);
  static const surfaceDark = bleuProfond;
  static const border = Color(0xFFE3DFD2);
  static const borderStrong = Color(0xFFC9C3B0);
  static const stateHover = Color(0x0F1B4D6B);
  static const statePressed = Color(0x1F1B4D6B);
  static const stateFocus = Color(0x331B4D6B);
  // Focus clavier sur une surface sombre (barre latérale, barres d'en-tête) :
  // `stateFocus`, bleu ardoise à 20 %, y disparaît. Blanc cassé à 24 %, nettement
  // au-dessus du survol (6 %) et de l'appui (10 %) des mêmes surfaces.
  static const stateFocusOnDark = Color(0x3DFAFAF7);

  /// Survol sur une surface sombre : blanc cassé à 6 %. [stateHover], bleu
  /// ardoise, y est invisible.
  static const stateHoverOnDark = Color(0x0FFAFAF7);

  /// Appui sur une surface sombre : blanc cassé à 10 %.
  static const statePressedOnDark = Color(0x1AFAFAF7);

  // Pastille de synchronisation posée sur la barre du haut (dégradé
  // `bleuProfond` → `bleuArdoise`). Le texte y est [textOnDark] ; ces teintes
  // claires ne portent que l'icône et le voile : ≥ 3:1 même au survol, là où
  // `success`, `info` et `error` tombent sous 2:1.
  static const syncSuccessOnDark = Color(0xFF9FD9B4);
  static const syncInfoOnDark = Color(0xFF9CCBE3);
  static const syncWarningOnDark = Color(0xFFF2B84B);
  static const syncErrorOnDark = Color(0xFFF4B4A8);
  static const stateDisabled = border;

  /// Anneau de focus clavier d'un bouton : opaque, séparé du bouton par un
  /// liseré de [surface]. Le voile `stateFocus` (20 %) restait sous le
  /// contraste de 3:1 qu'un indicateur de focus doit tenir.
  static const focusRing = bleuArdoise;

  // Buttons / FAB
  static const fabBackground = Color(0xFFA64F25);

  // Finance detail palette
  static const financeDetailCard = surfaceRaised;
  static const financeDetailMutedSurface = Color(0xFFF5F8FF);
  static const financeDetailAccent = Color(0xFF1A73E8);
  static const financeDetailAccentSoft = Color(0xFFE8F0FE);
  static const financeDetailSecondaryAccent = Color(0xFF3F51B5);
  static const financeDetailSecondaryAccentSoft = Color(0xFFEAF0FF);
  static const financeDetailSuccessSoft = Color(0xFFDCFCE7);
  static const financeDetailWarningSoft = Color(0xFFEAF0FF);
  static const financeDetailDangerSoft = Color(0xFFFEE2E2);
  static const financeDetailShadow = Color(0x14243352);

  // Finance - Paiements
  static const financeDetailPaymentsAccent = Color(0xFF6366F1);
  static const financeDetailPaymentsAccentLight = Color(0xFF818CF8);
  static const financeDetailPaymentsAccentSoft = Color(0xFFEDE9FE);

  // Finance - Charges
  static const financeDetailChargesAccent = Color(0xFF10B981);
  static const financeDetailChargesAccentSoft = Color(0xFFD1FAE5);

  // Finance - Info charge
  static const financeDetailChargeInfoAccent = Color(0xFFEA580C);
  static const financeDetailChargeInfoAccentSoft = Color(0xFFFFF7ED);
  static const financeDetailChargeInfoSurface = Color(0xFFFFFAF5);
  static const financeDetailChargeInfoSurfaceAlt = surfaceRaised;

  /// L'ambre de la **caisse** — la teinte du paiement croisé.
  ///
  /// Distincte de [financeDetailAmber] (#D97706), qui sert le détail d'un
  /// paiement : la spec Encaissements donne ce couple-ci, et deux ambres
  /// voisines valent mieux qu'une approximation sur un écran qui signale une
  /// conversion.
  static const financeCrossedAccent = Color(0xFFA66A00);
  static const financeCrossedSurface = Color(0xFFFBF3E3);

  // Finance - Meta
  static const financeDetailAmber = Color(0xFFD97706);
  static const financeDetailAmberSoft = Color(0xFFFEF3C7);
  static const financeDetailTeal = Color(0xFF0891B2);
  static const financeDetailTealSoft = Color(0xFFE0F2FE);

  // Finance detail section tones
  static const financeDetailStudentSurface = Color(0xFFF7FCF8);
  static const financeDetailStudentSurfaceAlt = surfaceRaised;
  static const financeDetailInfoSurface = Color(0xFFF6F9FF);
  static const financeDetailInfoSurfaceAlt = surfaceRaised;
  static const financeDetailPaymentsSurface = Color(0xFFF5F3FF);
  static const financeDetailPaymentsSurfaceAlt = surfaceRaised;
  static const financeDetailChargesSurface = Color(0xFFF0FDF9);
  static const financeDetailChargesSurfaceAlt = surfaceRaised;
  static const financeDetailStudentTitle = Color(0xFF2E7D32);
  static const financeDetailInfoTitle = Color(0xFF1A73E8);
  static const financeDetailPaymentsTitle = Color(0xFF3F51B5);
  static const financeDetailChargesTitle = Color(0xFF2E7D32);
  // Enrollment stats dashboard palette
  static const enrollmentStatsAccent = bleuArdoise;
  static const enrollmentStatsAccentSoft = Color(0xFFEBF2F7);
  // ⚠️ Type d'inscription : Première = bleu ardoise, Réinscription = vert
  // savane. C'était l'inverse, ce qui contredisait la spec sur les DEUX
  // lectures — les cartes KPI (« Premières » #1B4D6B, « Réinscriptions »
  // #3D6B4A) et la barre « Par type d'inscription ». Les tokens portent le
  // sens, donc les corriger ici corrige la bande KPI, la barre, la liste du
  // jour et les pastilles de statut d'un seul geste.
  static const enrollmentStatsFirst = bleuArdoise;

  // Onglet Presence — degrade teinte de la zone de synthese (bleu pale -> creme).
  static const presenceSummaryTintTop = Color(0xFFEDF3F8);
  static const presenceSummaryTintBottom = Color(0xFFF6F3EC);
  static const enrollmentStatsFirstSoft = Color(0xFFEBF2F7);
  static const enrollmentStatsRe = vertSavane;
  static const enrollmentStatsReSoft = Color(0xFFEDF5EF);
  static const enrollmentStatsPre = info;
  static const enrollmentStatsPreSoft = Color(0xFFE8F3F7);
  static const enrollmentStatsInProgress = textMuted;
  static const enrollmentStatsInProgressSoft = Color(0xFFF2F0EC);
  static const enrollmentStatsMale = bleuArdoise;
  static const enrollmentStatsFemale = Color(0xFF9D174D);

  // Tableau de bord Inscriptions v2 — les jauges claires du bandeau sombre.
  static const enrollmentBannerGaugeGirls = Color(0xFFEFA3C1);
  static const enrollmentBannerGaugeNew = Color(0xFF9CC3DD);
  static const enrollmentBannerGaugeComplete = feeStatusPaidOnDark;
  // Le plateau sombre des onglets, et le compteur de l'onglet choisi.
  static const enrollmentBannerTabTray = Color(0x40061724);
  static const enrollmentBannerTabBadgeSelected = Color(0x140E2D42);

  // Le bandeau sombre des pages Résultats v2 : listes, pastilles de classe,
  // frise des étapes.
  static const resultsBannerField = Color(0x800A2233);
  static const resultsBannerLine = Color(0x38FAFAF7);
  static const resultsBannerSaved = feeStatusPaidOnDark;
  static const resultsBannerWarning = Color(0xFFF0CF8E);
  static const resultsBannerDanger = Color(0xFFF3A99C);
  static const resultsBannerClosedSurface = Color(0x268FD0A3);
  static const resultsBannerClosedLine = Color(0x738FD0A3);
  static const resultsFriseTrack = Color(0x26FAFAF7);
  static const resultsFriseOnGoldTrack = Color(0x330E2D42);

  static const enrollmentStatsCardSurface = surfaceRaised;
  static const enrollmentStatsChartGrid = border;

  /// Barre normale du rythme des inscriptions.
  ///
  /// ⚠️ NE PAS reprendre `enrollmentStatsPreSoft` (#E8F3F7) ici : c'est un
  /// token de **surface**, un fond quasi blanc. Employé comme remplissage, il
  /// donnait des barres si pâles que le relief du bucket courant s'y noyait.
  ///
  /// ⚠️ Et ne pas revenir non plus à `#A9C4D6`, qui l'a remplacé : la première
  /// correction allait dans le bon sens mais s'est arrêtée à **1,82:1 sur
  /// blanc et 1,54:1 sur la carte teintée** — une barre est un objet
  /// graphique, elle doit tenir 3:1 contre son fond. `#5F8297` donne 4,10 et
  /// 3,47. Le relief du bucket courant, lui, ne repose pas sur l'écart entre
  /// les deux teintes (2,2:1) mais sur la valeur écrite au sommet de chaque
  /// barre — `showValueLabels` est activé sur ce graphique.
  static const enrollmentStatsPaceBar = Color(0xFF5F8297);

  // Teintes de cycle du tableau de bord des inscriptions.
  //
  // ⚠️ Le code de cycle n'est PAS un enum : il vient de
  // `school_level_groups.code`, unique par année scolaire, donc **configuré
  // par chaque école**. Ces trois teintes couvrent les cycles usuels ; tout
  // code inconnu retombe sur la palette de repli (cf. enrollment_cycle_palette).
  static const enrollmentStatsCycleMaternelle = insOcre;
  static const enrollmentStatsCyclePrimaire = bleuArdoise;
  static const enrollmentStatsCycleSecondaire = vertSavane;

  // Disciplines — tableau de bord des presences (etats present/justifie/non
  // justifie + tints doux des cartes KPI, et l'or du donut des motifs).
  static const presenceStatePresentSoft = Color(0xFFE7F2EC);
  static const presenceStateJustifiedSoft = Color(0xFFFBF1DF);
  static const presenceStateUnjustifiedSoft = Color(0xFFFBEAE8);
  static const attendanceOverviewRecordedSoft = enrollmentStatsAccentSoft;
  static const absenceReasonGold = Color(0xFFD9A24E);

  static const financeDetailChargeRowPaid = Color(0xFFF1FAF2);
  static const financeDetailChargeRowPartial = Color(0xFFFFF7F0);
  static const financeDetailChargeRowDue = Color(0xFFFFF1F3);

  // Statut de frais — spec Facturation §20 (source unique badge / barre / icône).
  // Soldé = vert-savane · Partiel = #A66A00 · Impayé = #C0392B (= error).
  static const feeStatusPaid = vertSavane;
  static const feeStatusPaidSoft = Color(0xFFEDF5EF);

  /// Vert du « payé » éclairci pour un fond sombre (AppBar des dossiers) :
  /// ≥ 3:1 sur `bleuProfond`, là où `feeStatusPaid` tombe à ~2,3:1.
  static const feeStatusPaidOnDark = Color(0xFF8FC79E);
  static const feeStatusPaidBorder = Color(0xFFCFE3D4);
  static const feeStatusPartial = Color(0xFFA66A00);
  static const feeStatusPartialSoft = Color(0xFFFBF1DF);
  static const feeStatusPartialBorder = Color(0xFFEAD9B0);

  /// L'**encre** de la famille ambre, à distinguer de sa teinte de fond :
  /// `feeStatusPartial` fonde un pavé, mais ne s'écrit qu'à 3,83 sur le papier
  /// — sous le seuil. Cette encre y passe à 5,44, et c'est elle qu'il faut dès
  /// qu'un mot ambre se pose sur une surface neutre.
  static const feeStatusPartialInk = Color(0xFF7A5A16);
  static const feeStatusDue = error;
  static const feeStatusDueSoft = Color(0xFFFBEAE7);

  /// Rouge du « dû » éclairci pour un fond sombre : ≥ 3:1 sur `bleuProfond`,
  /// là où `feeStatusDue` tombe à ~2,6:1.
  static const feeStatusDueOnDark = Color(0xFFF1948A);
  static const feeStatusDueBorder = Color(0xFFF0CDC7);

  // Facturation — bandeau d'aide bi-mode & teintes utilitaires (spec §01).
  static const billingHelpSurface = Color(0xFFEBF2F7);
  static const billingHelpBorder = Color(0xFFCFE0EA);
  static const billingPaymentMedallionSoft = Color(0xFFEDF5EF);

  // Connexion — bandeaux d'erreur en place (spec §08 : une tonalité par type).
  // Rouge = 401/500 · Bleu ardoise = réseau · Ambre = 403/429.
  static const loginBannerErrorSurface = Color(0xFFFBEAE7);
  static const loginBannerErrorBorder = Color(0xFFE7B8B0);
  static const loginBannerErrorText = Color(0xFF8A2C20);
  static const loginBannerNetworkSurface = Color(0xFFEBF2F7);
  static const loginBannerNetworkBorder = Color(0xFFCFE0EA);
  static const loginBannerNetworkText = Color(0xFF2B566F);
  static const loginBannerWarningSurface = Color(0xFFFBF0E0);
  static const loginBannerWarningBorder = Color(0xFFECD4A6);
  static const loginBannerWarningText = Color(0xFF7A5A16);

  // Disciplinary detail palette
  static const disciplinaryDetailCard = surfaceRaised;
  static const disciplinaryDetailAccent = Color(0xFFDC2626);
  static const disciplinaryDetailAccentSoft = Color(0xFFFEE2E2);
  static const disciplinaryDetailTeal = Color(0xFF0891B2);
  static const disciplinaryDetailTealSoft = Color(0xFFE0F2FE);
  static const disciplinaryDetailInfoSurface = Color(0xFFF8F1F6);
  static const disciplinaryDetailShadow = Color(0x14243352);

  // Classes organisation palette
  static const classesHeroGradientStart = Color(0xFFEAF2FF);
  static const classesHeroGradientEnd = Color(0xFFF2F8FF);
  static const classesSectionSurface = Color(0xFFF9FBFF);
  static const classesInfoBannerSurface = Color(0xFFEEF4FF);
  static const classesInfoBannerBorder = Color(0xFFD7E4FF);
  static const classesClassroomSurface = Color(0xFFF7FAFF);
  static const classesMemberSurface = Color(0xFFF1F6FF);
  static const classesChipGirlsBg = Color(0xFFFCE7F3);
  static const classesChipGirlsFg = Color(0xFF9D174D);
  static const classesChipBoysBg = Color(0xFFE0ECFF);
  static const classesChipBoysFg = Color(0xFF1D4ED8);
  static const classesChipTotalBg = Color(0xFFE8F5E9);
  static const classesChipTotalFg = Color(0xFF1B5E20);
  static const classesFocusRing = Color(0xFF1A73E8);
  static const classesDisabledBg = Color(0xFFE5E7EB);

  // ---- Accueil — palette des pavés modules (spec Accueil-Couleurs) ----
  //
  // Depuis la variante « blocs », un module n'est plus une carte blanche à
  // accent discret mais un PAVÉ PLEIN. La palette est **fermée à cinq fonds**
  // — quatre bleus, une terre cuite —, tous assez sombres pour porter une
  // encre crème au-dessus de 4,5:1. Introduire un sixième fond est un écart à
  // refuser en revue (§09) : dix teintes, c'est plus aucune hiérarchie.
  //
  // Le mappage module → fond vit dans `AccueilModuleTones.table`, jamais dans
  // un widget, et `accueil_module_tones_test.dart` remesure chaque couple
  // encre/fond à chaque exécution.
  static const accueilBlocBleuProfond = bleuProfond; // #0E2D42 — 13,6:1
  static const accueilBlocBleuEncre = Color(0xFF123A53); // 11,4:1
  static const accueilBlocBleuArdoise = bleuArdoise; // #1B4D6B — 8,7:1
  static const accueilBlocBleuArdoiseB = Color(0xFF164760); // 9,5:1

  /// Terre cuite assombrie des pavés.
  ///
  /// ⚠️ La spec §02 écrit `#8F421E`, valeur que ce token **n'adopte pas**. Aux
  /// voiles du §06, `#8F421E` fait tomber le libellé de la pastille « Tableau
  /// de bord » à 4,43:1 au repos et 3,70:1 au survol — sous le seuil de 4,5:1
  /// que la spec pose au §04 et fait respecter au §09. La contradiction est
  /// interne à la spec, qui n'a mesuré la pastille que sur `#1B4D6B` et jamais
  /// en survol. `#6E3215` la lève sans toucher à une seule encre.
  ///
  /// Ne pas la remonter vers `#8F421E` sans redescendre d'autant les voiles de
  /// `AccueilUiTokens` : le test de contraste échouera, et c'est son rôle.
  static const accueilBlocTerreFoncee = Color(0xFF6E3215);

  // Encres des pavés — toutes OPAQUES. Le réflexe `blanc à 70 %` est proscrit
  // (§09) : il passe sous le seuil dès que le fond s'éclaircit.
  static const accueilBlocInkMain = blancCasse; // #FAFAF7 — titre, flèche
  static const accueilBlocInkBody = Color(0xFFFAF4EF); // description
  static const accueilBlocInkMeta = Color(0xFFF0E0D2); // « N pages »

  /// Or de marque — glyphe de médaillon des pavés bleus **uniquement**. Il ne
  /// colore jamais un texte : 2,4 à 2,9:1 selon le fond (§04). Toléré ici
  /// parce qu'un glyphe de 24 dp n'est pas du texte.
  static const accueilBlocAccentOr = orDoux; // #D9A24E

  /// Crème — libellé de la pastille « Tableau de bord » sur **tous** les
  /// pavés, et glyphe de médaillon des pavés terre cuite, où l'or ne tient pas.
  static const accueilBlocAccentCreme = Color(0xFFFAF0E4);

  // Rescapés de l'ancienne palette « cartes » de l'Accueil : ces trois-là sont
  // consommés AILLEURS (Academics pour les deux voiles, l'état vide du
  // Recouvrement pour l'accent) et survivent donc au passage aux pavés, où ils
  // ne servent plus. Leur nom `accueil*` est désormais trompeur — le corriger
  // demande de toucher ces deux modules, hors périmètre de ce lot.
  static const accueilFinancesSoft = Color(0xFFEDF5EF);
  static const accueilFeeControlAccent = Color(0xFF2F6B62);
  static const accueilDisciplinesSoft = Color(0xFFE8F3F7);

  // Boutique — caisse point-de-vente (ADR-020, spec §19).
  //
  // Un accent par famille d'article : il colore le médaillon de la carte, la
  // pastille de l'intitulé de groupe et la bordure au survol. Trois des quatre
  // sont déjà des couleurs de marque — seul l'aubergine des actes administratifs
  // est propre à cet écran, et il est choisi pour ne se confondre avec aucune
  // sémantique existante (ni succès, ni alerte, ni information).
  static const boutiqueUniformeAccent = bleuArdoise; // #1B4D6B
  static const boutiqueFournituresAccent = vertSavane; // #3D6B4A
  static const boutiqueActivitesAccent = terreCuite; // #B85C2C
  static const boutiqueActesAccent = Color(0xFF7B4B94);

  /// Boutique v2 : les actes passent à l'ocre (l'aubergine reste à la paie).
  static const boutiqueActesOchre = Color(0xFF946420);

  // Ligne dont le prix n'est pas résolu. Le fond et la bordure portent l'ambre
  // du `warning`, mais le TEXTE prend un ambre foncé : #D68910 sur fond clair
  // tombe sous 4,5:1, et la mention « Prix à résoudre » doit se lire — la
  // couleur seule n'est jamais suffisante (spec §18).

  // Relationship colours
  static const relationshipFather = Color(0xFF1976D2);
  static const relationshipMother = Color(0xFFC2185B);
  static const relationshipGuardian = Color(0xFF7B1FA2);
  static const relationshipUncle = Color(0xFFF57C00);
  static const relationshipAunt = Color(0xFF7E57C2);
  static const relationshipGrandparent = Color(0xFF00897B);
  static const relationshipOther = Color(0xFF546E7A);

  // Academics — détail d'un cours (spec Détail-Cours).
  // Types d'évaluation : interro = info · devoir = terre-cuite · examen = violet
  // académique (avec leurs voiles doux pour les carrés de type).
  static const academicsInterro = info;
  static const academicsInterroSoft = Color(0xFFEAF3F7);
  static const academicsDevoir = terreCuite;
  static const academicsDevoirSoft = Color(0xFFF8EEE7);
  static const academicsExamen = Color(0xFF7B1FA2);
  static const academicsExamenSoft = Color(0xFFF4EAF8);
  // Statut d'une période / sous-période / examen : clôturée = vert · en cours =
  // ambre · à venir = neutre (réutilise les sémantiques + voiles doux).
  static const academicsStatutClosed = vertSavane;
  static const academicsStatutClosedSoft = Color(0xFFEBF2ED);
  static const academicsStatutCurrent = warning;
  static const academicsStatutCurrentSoft = Color(0xFFFBF1DF);
  static const academicsStatutUpcoming = textMuted;
  static const academicsStatutUpcomingSoft = surfaceAlt;
  // Tonalité de la note globale : < 50 % échec · 50–59 % fragile · ≥ 60 % bonne.
  static const academicsScoreFail = error;
  static const academicsScoreFailSoft = Color(0xFFFBEAE7);
  static const academicsScoreWeak = warning;
  static const academicsScoreWeakSoft = Color(0xFFFBF1DF);
  static const academicsScoreGood = vertSavane;
  static const academicsScoreGoodSoft = Color(0xFFEBF2ED);
  // Sujet d'une évaluation — zone « Réponse attendue », visible du professeur
  // seul : un vert très doux qui la distingue de l'énoncé.
  static const academicsAnswerSoft = Color(0xFFF3F8F4);
  static const academicsAnswerBorder = Color(0xFFCFE0D4);

  // Éditique — badges de NATURE d'une pièce (§08 de la spec Documents).
  // « Figé » reprend le bleu-ardoise de marque ; « horodaté » introduit l'ambre
  // du module, distinct du `warning` sémantique : il ne signale pas un problème
  // mais une pièce volatile, recalculée à chaque demande.
  static const documentsFigeBorder = Color(0xFFCFE0EA);
  static const documentsHorodateText = Color(0xFF8A6A1F);
  static const documentsHorodateSoft = Color(0xFFFBF4E4);
  static const documentsHorodateBorder = Color(0xFFEAD7A8);
  // Ligne de document en échec : l'erreur reste DANS la ligne, elle ne fait pas
  // basculer la page entière (§18 — « un service peut tomber pour un document
  // sans que la page entière bascule en erreur »).
  static const documentsRowErrorSoft = Color(0xFFFCF2F0);
  static const documentsRowErrorBorder = Color(0xFFE4B9B3);
  // Médaillon de code d'une ligne du catalogue : l'accent de la pièce, dilué.
  static const documentsMedallionFillAlpha = 0.14;
  static const documentsMedallionBorderAlpha = 0.18;

  // ---- Inscriptions ▸ tableau de bord — encres (spec couleurs) ----
  //
  // L'écran dérive TOUTES ses surfaces par formule (cf.
  // `EnrollmentDashboardTones`) : fonds de pavés et teintes de section se
  // calculent, ils ne se déclarent pas. Ne vivent ici que les **encres**, qui
  // ne se calculent pas — et elles sont toutes opaques. Une encre translucide
  // sur un pavé sombre retombe sous le seuil dès que le fond s'éclaircit.
  static const insInkMain = blancCasse; // #FAFAF7 — valeur d'un pavé
  static const insInkLabel = Color(0xFFF8F0E9); // libellé de pavé, capitales
  static const insInkSub = Color(0xFFF1E8E0); // sous-ligne et delta
  static const insInkUnit = Color(0xFFEDE4D8); // « élèves · année … »
  static const insInkMeta = Color(0xFFD8C9B4); // libellés du bandeau

  // Verdicts du bandeau — trois pastels, et non les sémantiques pleines : sur
  // l'extrémité claire du dégradé, le vert savane tombe à 1,6:1.
  static const insVerdictOk = Color(0xFFBFE3C8);
  static const insVerdictWarn = Color(0xFFF3D9A6);

  /// L'or **sur fond sombre** — la seule forme de l'or qui tienne sur un pavé.
  ///
  /// `orDoux` #D9A24E est une couleur de surface claire. Posé en glyphe sur un
  /// pavé, il ne franchit le seuil de 3:1 des objets graphiques que sur le plus
  /// bleu des cinq (3,00, tout juste) et tombe à 2,33 sur le vert, 1,97 sur la
  /// terre cuite, 1,93 sur l'ocre. Baisser le voile n'y suffit pas : à voile
  /// nul, trois fonds sur cinq échouent encore.
  ///
  /// Cet or-ci passe partout (4,98 à 3,20 sur voile 14 %). C'est exactement la
  /// valeur que le doc-comment de `DashboardSense.prestige` prescrit déjà pour
  /// les fonds sombres — la règle existait, elle n'était pas appliquée.
  static const orSurPave = insVerdictWarn;
  static const insVerdictBad = Color(0xFFF6C0B4);

  /// Ambre **lisible** sur fond clair.
  ///
  /// À employer partout où `#A66A00` portait du texte : il plafonne à 4,48:1
  /// sur blanc et 4,23:1 sur son propre voile — sous le seuil dans les deux
  /// cas. Il reste légitime en surface (fond de médaillon, remplissage).
  static const ambreInk = Color(0xFF8A5800);

  /// L'ocre du tableau de bord des inscriptions — **alias**, pas une valeur
  /// neuve : c'est exactement [feeStatusPartial] (#A66A00) portant un autre
  /// rôle. Ton de la section « par cycle », accent du pavé « pré-inscriptions »
  /// et teinte du cycle Maternelle, où il remplace l'or, illisible en surface.
  static const insOcre = feeStatusPartial;

  /// La piste des barres de la Réinscription — **alias** de
  /// [bulTrimesterSurface] (#F0F4F7), le gris froid relevé sur la maquette.
  static const insTdbBarTrack = bulTrimesterSurface;

  /// Terre cuite **lisible en texte**.
  ///
  /// [terreCuite] (#B85C2C) est une couleur de surface : dès qu'elle porte un
  /// libellé sur un voile clair, le couple tombe (4,04:1 sur `#FBEFE8`). Cette
  /// version assombrie le relève à 6,28:1. Deux specs la prescrivent
  /// indépendamment — Première inscription E2 et Tableaux de bord E2 — ce qui
  /// en fait l'encre terre cuite du produit, pas un correctif local.
  static const terreCuiteInk = Color(0xFF8F421E);

  // ---- Écrans de liste (spec Première inscription) ----
  //
  // Le bleu appartient à la SAISIE — recherche, champs, filtres — et la terre
  // cuite au RETOUR de la machine : barre de résultats, en-tête de tableau,
  // zébrure, bouton d'écriture. L'œil sait donc, sans lire, s'il regarde ce
  // qu'il a demandé ou ce qu'on lui répond.
  static const listeInkSubtitle = Color(0xFFE4D9CB); // sous-titre sur dégradé

  /// Sous-texte de tiroir — **opaque**, là où l'implémentation d'origine
  /// employait un blanc à 75 %. Une encre translucide sur une surface sombre
  /// retombe sous le seuil dès que le fond s'éclaircit.
  static const listeInkDrawerSub = Color(0xFFC2CFD4);

  // ---- Tableaux de bord — sous-lignes teintées d'un pavé bi-devise ----
  //
  // Le **seul** endroit du produit où la sous-ligne d'un pavé porte une nuance
  // plutôt que l'encre générique : elle signale une seconde devise, dont le
  // montant ne s'additionne pas au premier. La teinte dit « autre monnaie »
  // sans qu'il faille l'écrire.
  static const paveInkAttendu = Color(0xFFEBDCC6); // crème, 7,5:1
  static const paveInkPercu = Color(0xFFD9E9DB); // vert pâle, 5,9:1
  static const paveInkReste = Color(0xFFF2D5CF); // rose pâle, 5,2:1

  /// Piste de l'anneau de recouvrement — la seule carte blanche au milieu
  /// d'une rangée de pavés sombres, et c'est ce qui la fait remarquer.
  static const finRingTrack = Color(0xFFE8E4D8);

  /// Gris **lisible** sur surface teintée.
  ///
  /// [textMuted] (#8C8478) ne tient pas : 3,69:1 sur blanc, 3,13:1 sur une
  /// carte teintée, 3,36:1 sur le fond de page. Ce token le remplace dès que
  /// le gris porte du texte ; la substitution générale dans l'application est
  /// un chantier à part, hors du périmètre de ce lot.
  static const textMutedAa = Color(0xFF6F685C);

  // ---- Ressources humaines — les trois contrats ----
  //
  // Une couleur par statut, réutilisée partout (puce, filtre, carte, bloc de
  // rémunération). **Fond et encre séparés** : la terre cuite fonde une
  // pastille mais ne s'écrit pas assez contrastée sur son propre voile — son
  // encre est donc la terre cuite assombrie.
  static const staffPermanent = bleuArdoise;
  static const staffPermanentSoft = bleuArdoiseSoft;
  static const staffPermanentInk = bleuArdoise; // 8,0:1 sur son voile
  static const staffVacataire = terreCuite;
  static const staffVacataireSoft = terreCuiteSoft;
  static const staffVacataireInk = terreCuiteDark; // 5,3:1 (brute : 3,9)
  static const staffConventionne = vertSavane;
  static const staffConventionneSoft = Color(0xFFEDF5EF);
  static const staffConventionneInk = vertSavane; // 5,6:1 sur son voile

  /// Agent sans contrat en vigueur — « contrat à poser ».
  static const staffNoContract = textMutedAa;
  static const staffNoContractSoft = surfaceAlt;

  /// Encre ambre d'un dossier partiel ou d'un matricule en attente : le
  /// L'encre ambre du module RH : [warningInk].
  static const staffPartialInk = warningInk;

  // ---- RH · Personnel — page agent (teintes de section, maquette v2) ----
  static const staffStepDocuments = Color(0xFF99671F); // blanc : 4,9:1
  static const staffStepDocumentsSoft = Color(0xFFFBEAF1);
  static const staffStepJobSoft = Color(0xFFFBEEE6);

  /// La fin du dégradé d'en-tête d'un bloc, commune aux quatre sections.
  static const staffBlockHeaderEnd = Color(0xFFFCF6EF);
  static const staffMissingSoft = Color(0xFFFAF1DC);
  static const staffMissingRow = Color(0xFFFEFAF0);
  static const staffMissingBorder = Color(0xFFEBD7A8);

  // ---- RH · Personnel — tableau de bord ----
  //
  // Trois familles, chacune un seul sens : la catégorie dit ce que fait
  // l'agent, la parité qui il est, l'alerte où est la donnée. Fond et encre
  // séparés là où la teinte s'écrit trop juste en petit corps (la terre
  // cuite, 4,6:1 sur blanc : assombrie pour le libellé).
  static const hrCategoryTeacher = bleuArdoise;
  static const hrCategoryTeacherInk = bleuArdoise; // 9,0:1
  static const hrCategoryAdministrative = Color(0xFFA8762B);
  static const hrCategoryAdministrativeInk = ambreInk; // 5,9:1
  static const hrCategorySupport = terreCuite;
  static const hrCategorySupportInk = terreCuiteDark; // 6,2:1
  static const hrCategoryUnknown = Color(0xFF8C8478);
  static const hrCategoryUnknownInk = textMutedAa;
  static const hrParityWomen = vertSavane;
  static const hrParityMen = bleuArdoise;

  /// Le segment « non renseigné » : assez sombre pour se détacher de la
  /// piste (3,7:1 sur blanc), sans voler la vedette aux deux autres.
  static const hrParityUnknown = Color(0xFF8C8478);

  /// Les pavés « Enseignants » et « Ancienneté » : le vert et l'or des
  /// tableaux de bord. Le pavé dérive son fond de l'accent (`DashboardTones`).
  static const hrTeachersAccent = vertSavane;
  static const hrTeachersSoft = Color(0xFFEDF5EF);
  static const hrSeniorityAccent = orDoux;
  static const hrSenioritySoft = Color(0xFFFBF1DF);

  /// La ligne « Par catégorie » qui filtre la liste.
  static const hrCategoryRowActive = bleuArdoiseSoft;

  /// L'alerte « modifications encore sur la tablette ».
  static const hrSyncInsightBackground = Color(0xFFFBF1DF);
  static const hrSyncInsightBorder = Color(0xFFEAD9B0);
  static const hrSyncInsightTitle = Color(0xFF8A5A08); // 5,3:1 sur son fond

  /// L'icône de l'alerte : l'ambre de [warning] n'y tient que 2,5:1, l'encre
  /// du titre (5,3:1) porte le sens.
  static const hrSyncInsightIcon = hrSyncInsightTitle;

  // Où est la donnée, en pastille pleine (Fichier du personnel) : fond et
  // encre par état.
  static const hrSyncDoneSoft = Color(0xFFEDF5EF);
  static const hrSyncDoneInk = vertSavane;
  static const hrSyncPendingSoft = hrSyncInsightBackground;
  static const hrSyncPendingInk = hrSyncInsightTitle;
  static const hrSyncSendingSoft = bleuArdoiseSoft;
  static const hrSyncSendingInk = bleuArdoise;
  static const hrSyncFailedSoft = gestureDangerSoft;

  // ---- Ressources humaines — le Pointage (spec B, tokens) ----
  //
  // Une teinte par statut, **fond et encre séparés** comme pour les contrats :
  // l'ambre du retard fonde un médaillon mais ne s'écrit pas sur son voile, et
  // le gris « à pointer » non plus.
  static const presenceMarkPresent = vertSavane;
  static const presenceMarkPresentSoft = Color(0xFFEDF5EF);
  static const presenceMarkPresentBorder = Color(0xFFBFDAC6);
  static const presenceMarkPresentInk = vertSavane; // 5,6:1 sur son voile
  static const presenceMarkLate = Color(0xFFC27A0E);
  static const presenceMarkLateSoft = Color(0xFFFBF1DF);
  static const presenceMarkLateBorder = Color(0xFFEAD3A0);
  static const presenceMarkLateInk = staffPartialInk; // 5,3:1 sur son voile
  static const presenceMarkAbsent = Color(0xFFC0392B);
  static const presenceMarkAbsentSoft = Color(0xFFFBEAE7);
  static const presenceMarkAbsentBorder = Color(0xFFF0C6BF);
  static const presenceMarkAbsentInk = Color(0xFFA32E22); // 5,9:1
  static const presenceMarkNone = Color(0xFF8C8478);
  static const presenceMarkNoneSoft = Color(0xFFF6F4EF);
  static const presenceMarkNoneBorder = Color(0xFFD9D3C7);
  static const presenceMarkNoneInk = textMutedAa;

  /// RH · Présences ▸ Tableau de bord : la piste des « pas encore pointés ».
  static const hrPresDashWaiting = Color(0xFFDAE2EA);

  /// Une ligne sur deux du calendrier de présence.
  static const hrPresDashCalendarZebra = Color(0xFFFAFCFD);

  /// La fin claire d'une barre de présence du récapitulatif pour la paie.
  static const hrPresRecapBarEnd = Color(0xFF6FA57E);

  /// Le profil « régulier » (RH · Présences §11), le seul sans statut jumeau :
  /// le bleu ardoise neutre des tableaux de bord.
  static const presenceProfileRegular = bleuArdoise;
  static const presenceProfileRegularSoft = bleuArdoiseSoft;
  static const presenceProfileRegularBorder = Color(0xFFBFD3E1);
  static const presenceProfileRegularInk = bleuArdoise; // 8,0:1 sur son voile

  /// RH · Présences ▸ Fiche individuelle : les cases 90–96 % et 80–89 % de
  /// l'année, sous une encre bleu nuit (≥ 7:1).
  static const hrPresFileHeatGood = Color(0xFF9BC2A5);
  static const hrPresFileHeatFair = Color(0xFFE0AC4F);

  /// Le bandeau du jour : un dégradé d'ardoise profonde, et son filet
  /// terre cuite → or → vert.
  static const presenceMarkBannerStart = Color(0xFF0E2D42);
  static const presenceMarkBannerMid = bleuArdoise;
  static const presenceMarkBannerEnd = Color(0xFF24597A);
  static const presenceMarkOnBanner = Color(0xFFFFFFFF);
  static const presenceMarkOnBannerMuted = Color(0xCCFFFFFF);
  static const presenceMarkOnBannerFaint = Color(0x33FFFFFF);

  // ── RH ▸ Paie ─────────────────────────────────────────────────────────────
  // Validée : l'aubergine des actes administratifs (`boutiqueActesAccent`).
  // Le bleu ardoise d'avant était aussi « attendu », « Permanent » et le
  // focus, et se fondait dans le bandeau bleu profond de la fiche agent
  // (1,6:1 ; l'aubergine y tient 2,2:1). L'encre tient 6,4:1 sur blanc et
  // 5,5:1 sur son voile. C'est la seule teinte propre à la Paie : les autres
  // statuts et ses graphiques prennent les sens partagés (`DashboardSense`,
  // `PayrollTone`, `PayrollChartTones`).
  static const payrollValidated = boutiqueActesAccent;

  /// Une colonne de versements pas encore figée (tableau de bord v2).
  static const payrollNotYet = Color(0xFFC9C2B4);
  static const payrollValidatedSoft = Color(0xFFF2EDF4);
  static const payrollValidatedBorder = Color(0xFFD7C9DF);
  static const payrollValidatedInk = boutiqueActesAccent;

  // Le bandeau kuba du socle (`KubaBanner` : livre de paie, fiche d'un
  // agent, récapitulatif des présences) : le dégradé des registres de
  // présence, pour que les écrans RH se ressemblent. Le composant lit ces
  // noms-ci, jamais ceux d'un module.
  static const kubaBannerStart = presenceMarkBannerStart;
  static const kubaBannerMid = presenceMarkBannerMid;
  static const kubaBannerEnd = presenceMarkBannerEnd;
  static const kubaBannerOn = presenceMarkOnBanner;
  static const kubaBannerOnMuted = presenceMarkOnBannerMuted;
  static const kubaBannerOnFaint = presenceMarkOnBannerFaint;
  // Le fond d'une tuile chiffrée du bandeau.
  static const kubaBannerTile = Color(0x1AFFFFFF);

  /// Une tuile du bandeau survolée : elle s'éclaircit (Finances ▸ Tableau
  /// de bord M2).
  static const kubaBannerTileHover = Color(0x29FFFFFF);
  // Le liseré sous le bandeau : terre cuite, or, savane.
  static const kubaBannerStripeStart = terreCuite;
  static const kubaBannerStripeMid = orDoux;
  static const kubaBannerStripeEnd = vertSavane;

  // Le bandeau du livre de paie et de la fiche d'un agent : le bandeau kuba.
  static const payrollAgentBannerStart = kubaBannerStart;
  static const payrollAgentBannerMid = kubaBannerMid;
  static const payrollAgentBannerEnd = kubaBannerEnd;
  static const payrollAgentOnBanner = kubaBannerOn;
  static const payrollAgentOnBannerMuted = kubaBannerOnMuted;
  static const payrollAgentOnBannerFaint = kubaBannerOnFaint;
  // Le fond d'une tuile chiffrée du bandeau, et le vert d'un compte à zéro
  // (« aucun arriéré ») : 8,4:1 sur le bleu profond, 5,3:1 sur le bleu
  // ardoise du milieu.
  static const payrollAgentBannerTile = kubaBannerTile;
  static const payrollAgentBannerGood = Color(0xFF9FD3AE);
  static const payrollBannerStripeStart = kubaBannerStripeStart;
  static const payrollBannerStripeMid = kubaBannerStripeMid;
  static const payrollBannerStripeEnd = kubaBannerStripeEnd;

  /// Le bouton d'envoi WhatsApp, et lui seul. Le vert de la spec (#25A162)
  /// ne tient que 3,0:1 sous un libellé blanc ; assombri, il tient 5,3:1.
  static const payrollWhatsapp = Color(0xFF1B7A4A);

  // ── Photo de l'élève ──────────────────────────────────────────────────────
  /// Liseré intérieur d'une photo d'avatar : il détache un visage clair d'un
  /// fond clair sans dessiner de bordure visible.
  static const photoInnerRing = Color(0x0F000000);

  /// Le panneau de capture et la séance photo : dégradé du bleu profond
  /// (160°). Texte blanc ≥ 12:1.
  static const photoCaptureTop = bleuProfond;
  static const photoCaptureBottom = Color(0xFF143A52);

  /// Ombre du panneau de capture (35 %).
  static const photoPanelShadow = Color(0x59000000);

  /// Voile sous la modale de capture (62 %).
  static const photoCaptureScrim = Color(0x9E0A2233);

  /// Fond du viseur et de la zone de recadrage.
  static const photoViewfinder = Color(0xFF0A2233);

  /// Extérieur du guide ovale et du cercle de recadrage (50 % / 55 %).
  static const photoGuideShade = Color(0x800A2233);
  static const photoCropShade = Color(0x8C0A2233);

  /// Textes et bordures sur le panneau sombre : blanc à 88 %, 45 %, 28 %,
  /// 16 % et 6 %.
  static const onPhotoCapture = Color(0xFFFFFFFF);
  static const onPhotoCaptureMuted = Color(0xE0FFFFFF);
  static const onPhotoCaptureRing = Color(0x73FFFFFF);
  static const onPhotoCaptureBorder = Color(0x47FFFFFF);
  static const onPhotoCaptureVeil = Color(0x29FFFFFF);
  static const onPhotoCaptureFaint = Color(0x0FFFFFFF);

  /// Voile du flash de déclenchement en séance (82 %).
  static const photoFlash = Color(0xD1FFFFFF);

  /// « Photographié » : le vert savane et son voile.
  static const photoDone = vertSavane;
  static const photoDoneSoft = Color(0xFFE8F0EA);

  /// « Absent » et « En file » : la famille ambre (fond / encre).
  static const photoWaitSoft = Color(0xFFFBF1DF);
  static const photoWaitInk = Color(0xFF8A5A16);

  /// Ligne courante de la file : terre cuite à 8 %.
  static const photoQueueCurrent = Color(0x14B85C2C);

  // ── Programme de cours (Cours ▸ Mes cours) ────────────────────────────────
  /// « Planifié » : gris tiède sur papier, défaut de création.
  static const programmePlanifie = textMuted;
  static const programmePlanifieSoft = surfaceAlt;

  /// « En cours » : la terre cuite et son voile.
  static const programmeEnCours = terreCuite;
  static const programmeEnCoursSoft = Color(0xFFF8EEE7);

  /// « Terminé » : le vert savane et son voile — il compte dans l'avancement.
  static const programmeTermine = vertSavane;
  static const programmeTermineSoft = Color(0xFFEBF2ED);

  /// Bloc « À retenir » du contenu rédigé : fond ocre pâle, liséré ocre.
  static const programmeEncadreSurface = financeCrossedSurface;
  static const programmeEncadreAccent = Color(0xFFB8862B);

  // ── Désactivation d'élèves ────────────────────────────────────────────────
  // Une pierre chaude, distincte des statuts d'inscription (vert, ardoise) et
  // des erreurs (ambre, rouge) : l'élève reste inscrit, il est seulement mis
  // de côté. Le contour pointillé dit le provisoire.

  /// Encre « Désactivé » : 7,0:1 sur [suspendedSurface].
  static const suspendedInk = Color(0xFF5E5850);

  /// Fond du bandeau et de l'en-tête de section des élèves désactivés.
  static const suspendedSurface = Color(0xFFEFECE4);

  /// Contour pointillé des surfaces « désactivé ».
  static const suspendedBorder = Color(0xFFD9D3C6);

  // ── Journal de classe (Cours ▸ Mon journal) — le style « Cahier » ─────────
  /// Filets et bordures de la feuille, comme les lignes d'un cahier.
  static const journalLine = Color(0xFFB9CCDB);

  /// Fond de l'en-tête de colonnes ; son encre est le bleu ardoise (8,16:1).
  static const journalHead = Color(0xFFEEF4F8);

  /// La marge rouge, à droite de la colonne Heure.
  static const journalMargin = Color(0xFFD99A8A);

  /// La réglure horizontale d'une ligne : bleu ardoise à 9 %.
  static const journalRuling = Color(0x171B4D6B);

  /// Les rayures de la récréation : or doux à 8 %.
  static const journalBreakStripe = Color(0x14D9A24E);

  /// Le bloc « chapitre » de la modale : fond crème, bord sable, et l'encre
  /// de son aide (6,35:1 sur le fond).
  static const journalChapterSurface = Color(0xFFFBF6EF);
  static const journalChapterBorder = Color(0xFFEAD9C6);
  static const journalChapterInk = Color(0xFF6B5836);

  // Saisie des notes — cellules de la grille bulletin.
  static const coteCellBorder = Color(0xFFCBD8E2);
  static const coteEmptySurface = Color(0xFFF4F6F8);
  static const coteEmptyBorder = Color(0xFFC3CDD5);
  static const coteExamSurface = Color(0xFFFFFBF2);
  static const coteExamBorder = Color(0xFFE8D9B0);
  static const coteExamHeader = Color(0xFFFBF5EA);

  /// L'encre de l'examen, 5,0:1 sur [coteExamSurface].
  static const coteExamInk = Color(0xFF8A6A1F);

  /// Une case clôturée : grise, son filet gardé.
  static const coteLockedSurface = Color(0xFFF2F3F6);

  /// Les filets de la ligne sombre du total : entre zones, entre colonnes.
  static const coteTotalRule = Color(0xFF4B677D);
  static const coteTotalRuleSoft = Color(0xFF27465B);
  static const coteInvalidSurface = Color(0xFFFAECEA);

  /// Une cellule remplacée par une écriture plus récente, le temps de le voir.
  static const coteChangedSurface = Color(0xFFFFF4D6);

  /// Son liseré : [warning] n'y tenait que 2,6:1, sous les 3:1 d'un contour
  /// qui porte un sens. [warningInk] : 5,2:1.
  static const coteChangedBorder = warningInk;

  /// Le pavé d'un chiffre clé sur l'en-tête sombre du bulletin : un voile
  /// blanc cassé (9 %) et son liseré (14 %) — des fonds, pas l'encre
  /// [textOnDark] dosée sur place.
  static const coteHeaderKpiSurface = Color(0x17FAFAF7);
  static const coteHeaderKpiBorder = Color(0x24FAFAF7);

  // Saisie des notes — teintes des domaines du bulletin, par rotation.
  static const coteDomainTerreSoft = Color(0xFFF8EEE6);
  static const coteDomainVertSoft = Color(0xFFEDF5EF);
  static const coteDomainPrune = Color(0xFF7A4E68);
  static const coteDomainPruneSoft = Color(0xFFF5EDF2);

  // ── Calendrier scolaire (spec Calendrier v1, §4.6 « Teintes des natures ») ──
  /// Fond doux des interrogations : l'or doux, éclairci.
  static const calendarAssessmentSoft = Color(0xFFFBF3E3);

  /// Fond doux de la vie de l'école : un gris chaud, neutre.
  static const calendarSchoolLifeSoft = Color(0xFFF1EDE2);

  /// Fond doux des congés : le vert savane du bulletin.
  static const calendarBreakSoft = coteDomainVertSoft;

  /// Le jour férié en prune (Q6, défaut « on ajoute le prune ») — la couleur
  /// que le bulletin donne déjà à son quatrième domaine.
  static const calendarHoliday = coteDomainPrune;
  static const calendarHolidaySoft = coteDomainPruneSoft;

  // La liste des calendriers (maquette Calendrier.jsx, CalList / CalCard).
  /// Le bandeau « Année en cours » finit en brun (dégradé 105°).
  static const calendarHeroEnd = Color(0xFF7A4A2E);

  /// La pastille « En vigueur » sur le bandeau : vert savane voilé.
  static const calendarHeroLiveFill = Color(0x593D6B4A);
  static const calendarHeroLiveBorder = Color(0x598CC8A0);

  /// L'avancement de l'année : or, piste et repères de période.
  static const calendarProgressStart = orDoux;
  static const calendarProgressEnd = Color(0xFFE9C27F);
  static const calendarProgressTrack = Color(0x26FAFAF7);
  static const calendarProgressMarker = Color(0x8CFAFAF7);

  /// Le texte secondaire du bandeau, dosé comme la maquette.
  static const calendarHeroMuted = Color(0xB8FAFAF7);
  static const calendarHeroFaint = Color(0x8CFAFAF7);

  /// « Prochains rendez-vous » : panneau terre cuite pâle vers ardoise pâle.
  static const calendarUpcomingStart = Color(0xFFFBF1E7);
  static const calendarUpcomingMid = Color(0xFFFBF6EF);
  static const calendarUpcomingEnd = Color(0xFFEEF3F6);
  static const calendarUpcomingBorder = Color(0xFFE8D3C4);

  /// L'ascenseur fin d'une rangée qui défile de côté.
  static const calendarScrollThumb = Color(0xFFC9B8A6);

  /// Une carte de calendrier, selon son statut : fond, bord, filet du haut.
  static const calendarCardDraftSurface = Color(0xFFFBF3E2);
  static const calendarCardDraftBorder = Color(0xFFE8D9B0);
  static const calendarCardDraftAccent = orDoux;
  static const calendarCardArchivedSurface = papier;
  static const calendarCardArchivedBorder = border;
  static const calendarCardArchivedAccent = borderStrong;
  static const calendarCardPublishedSurface = bleuArdoiseSoft;
  static const calendarCardPublishedBorder = Color(0xFFCFE0EA);
  static const calendarCardPublishedAccent = bleuArdoise;

  /// Les pastilles de statut : brouillon et « à vérifier » en ambre,
  /// « En vigueur » en savane.
  static const calendarDraftInk = Color(0xFF8A5A0B);
  static const calendarLiveInk = vertSavane;

  // Un calendrier ouvert (maquette Calendrier.jsx, CalDetail).
  /// Le bandeau d'un brouillon (terre cuite) et d'un calendrier archivé.
  static const calendarDraftBannerStart = Color(0xFF5E3A1E);
  static const calendarDraftBannerMid = Color(0xFF9A4A20);
  static const calendarDraftBannerEnd = terreCuite;
  static const calendarArchivedBannerStart = Color(0xFF3A3833);
  static const calendarArchivedBannerEnd = textSecondary;

  /// Les voiles du bandeau : médaillon, tuiles, pastille du cadre.
  static const calendarBannerVeil = Color(0x1FFAFAF7);
  static const calendarBannerVeilBorder = Color(0x33FAFAF7);
  static const calendarBannerTileBorder = Color(0x24FAFAF7);
  static const calendarBannerChip = Color(0x24FAFAF7);
  static const calendarBannerIcon = Color(0xFFF3E2C4);

  /// Les pastilles de statut du bandeau : fond doux opaque.
  static const calendarLiveSoft = Color(0xFFEBF2ED);
  static const calendarDraftSoft = Color(0xFFFBF1DF);

  /// L'avis « à vérifier ».
  static const calendarVerifyInk = Color(0xFF6B5836);
  static const calendarVerifySoft = Color(0xFFFBF6EA);
  static const calendarVerifyBorder = calendarCardDraftBorder;

  /// La marque « à vérifier » d'une bande du mois.
  static const calendarVerifyDot = warning;

  /// La grille du mois : bandeau des jours, week-end, hors mois, aujourd'hui,
  /// jour touché.
  static const calendarMonthHeader = terreCuite;
  static const calendarMonthHeaderWeekend = Color(0x9EFFFFFF);
  static const calendarMonthHeaderDivider = Color(0x1FFFFFFF);
  static const calendarWeekendSurface = Color(0xFFFBFAF6);
  static const calendarOutOfMonthHatch = Color(0x0D8C8478);
  static const calendarTodaySurface = Color(0xFFFBF5E9);
  static const calendarTodayRing = Color(0x80B85C2C);

  /// Grille du mois (maquette v2) : le trait entre deux
  /// jours, et le même trait redessiné par-dessus les bandes, voilé, pour
  /// que chaque jour reste une case distincte sous une période.
  static const calendarMonthGridLine = Color(0xFFEFEDE7);
  static const calendarMonthGridLineOverBand = Color(0x66D9D5C9);

  /// Le cadre d'aujourd'hui, dessiné au-dessus des bandes.
  static const calendarTodayRingStrong = terreCuite;
  static const calendarSelectedSurface = Color(0x141B4D6B);
  static const calendarHover = Color(0xFFFCF3F0);

  /// La liste : en-tête de mois, compteur, ligne en cours, pastille.
  static const calendarListMonthInk = terreCuite;
  static const calendarCountSoft = Color(0xFFF6EDE6);
  static const calendarCountInk = Color(0xFF9A4A20);
  static const calendarListBorder = Color(0xFFDFCDBE);
  static const calendarRowAlt = Color(0xFFFEFCFB);
  static const calendarNowRow = calendarUpcomingStart;
  static const calendarNowSoft = coteDomainTerreSoft;
  static const calendarNowInk = calendarCountInk;

  // ── Trésorerie (spec Trésorerie V1.5, §05 « Jetons proposés ») ──
  /// Dégradé de la caisse USD, départ (spec Trésorerie §05).
  static const treasuryUsdDeep = Color(0xFF0E2D42);
  static const treasuryUsdMid = Color(0xFF1B4D6B);
  static const treasuryUsdEnd = Color(0xFF22618A);

  /// Dégradé de la caisse CDF.
  static const treasuryCdfDeep = Color(0xFF24402C);
  static const treasuryCdfMid = Color(0xFF3D6B4A);
  static const treasuryCdfEnd = Color(0xFF4E8560);

  /// Tout ce qui est propre aux dollars : courbe, encadré, pastille « Solde ».
  static const treasuryUsdInk = Color(0xFF1B4D6B);
  static const treasuryUsdSoft = Color(0xFFEBF2F7);
  static const treasuryUsdBorder = Color(0xFFD6E4EE);

  /// Idem pour les francs congolais ; aussi les entrées et « Définitif ».
  static const treasuryCdfInk = Color(0xFF3D6B4A);
  static const treasuryCdfSoft = Color(0xFFEDF5EF);
  static const treasuryCdfBorder = Color(0xFFD2E3D6);

  /// Ouverture : pastille, case, étiquette de la ligne pointillée.
  static const treasuryOpeningInk = Color(0xFF9A4A20);
  static const treasuryOpeningSoft = Color(0xFFF6EDE6);

  /// Aussi la bordure des contrôles segmentés terre cuite.
  static const treasuryOpeningBorder = Color(0xFFE8D3C4);
  static const treasuryOpeningLine = Color(0xFFB85C2C);

  /// Sorties, écart non nul.
  static const treasuryOutflowInk = Color(0xFFC0392B);
  static const treasuryOutflowSoft = Color(0xFFFBEDEB);
  static const treasuryOutflowBorder = Color(0xFFF0D2CD);

  /// Journée ouverte, « Provisoire ».
  static const treasuryPendingInk = Color(0xFFA66A00);
  static const treasuryPendingSoft = Color(0xFFFBF3E3);
  static const treasuryPendingBorder = Color(0xFFEEDCB4);

  /// Encre des en-têtes de tableau terre cuite.
  static const treasuryTableHeaderInk = Color(0xFFF8F0E9);
  static const treasuryTableZebra = Color(0xFFF7F4EF);
  static const treasuryTableHover = Color(0xFFFAF4F0);

  /// Bandeau de période (A3), note « Bon à savoir ».
  static const treasuryNoteBg = Color(0xFFFBF6EF);
  static const treasuryNoteBorder = Color(0xFFECD9BF);
  static const treasuryNoteText = Color(0xFF6B5836);
  static const treasuryNoteStrong = Color(0xFF8A4A1F);

  /// Bouton d'export PDF de toute l'app (`EteeloExportButton.pdf`).
  static const exportPdfInk = Color(0xFFB03A2E);
  static const exportPdfSoft = Color(0xFFFBEDEB);

  /// Bouton d'export Excel de toute l'app (`EteeloExportButton.excel`).
  static const exportExcelInk = Color(0xFF2F6B43);
  static const exportExcelSoft = Color(0xFFEDF5EF);

  /// Bouton de format PDF (alias historique de [exportPdfInk]).
  static const treasuryPdfInk = exportPdfInk;
  static const treasuryPdfSoft = exportPdfSoft;

  /// Bouton de format Excel (alias historique de [exportExcelInk]).
  static const treasuryExcelInk = exportExcelInk;
  static const treasuryExcelSoft = exportExcelSoft;

  /// Pastille « À clôturer » sur carte de caisse (or 22 %).
  static const treasuryRunningPill = Color(0x38D9A24E);
  static const treasuryRunningPillInk = Color(0xFFF3D9A8);

  /// Pastille « Clôturée » sur carte de caisse (vert 22 %).
  static const treasuryClosedPill = Color(0x388CC8A0);
  static const treasuryClosedPillInk = Color(0xFFCFEAD7);

  /// Variation positive sur fond sombre.
  static const treasuryKpiUpInk = Color(0xFF9FD9B0);

  /// Variation négative sur fond sombre.
  static const treasuryKpiDownInk = Color(0xFFF4B4A8);

  /// Graduations du graphique.
  static const treasuryChartGrid = Color(0xFFE3DFD2);
  static const treasuryChartAxisInk = Color(0xFF8C8478);

  /// Tranches à venir, hachurées.
  static const treasuryChartFutureFill = Color(0xFFFAF8F2);
  static const treasuryChartFutureHatch = Color(0xFFECE7DA);

  // ── Emploi du temps par classe : fidélité à la maquette (EDT §4.6) ──
  /// L'aide du brouillon et la récréation : pastille ambre.
  static const timetableHintSurface = Color(0xFFFBF6EA);
  static const timetableHintStripe = Color(0xFFF7EED8);
  static const timetableHintBorder = Color(0xFFEEDCB4);
  static const timetableHintInk = Color(0xFF8A6A1F);

  /// Le cadre chaud de la grille, de la journée et de la réserve.
  static const timetableWarmBorder = Color(0xFFE8D3C4);
  static const timetableWarmSurface = Color(0xFFFBF6EF);
  static const timetableWarmSurfaceDeep = Color(0xFFF8EEE6);

  /// L'encre or sur l'en-tête sombre de la grille.
  static const timetableHeaderInk = Color(0xFFF3D9A6);

  /// Les hachures d'un créneau libre en consultation.
  static const timetableEmptyHatch = Color(0x0D8C8478);

  /// L'encre terre cuite d'un statut sur fond clair (réserve, « Voir »).
  static const timetableWarmInk = Color(0xFF9A4A20);
  static const treasuryChartFutureInk = Color(0xFFC9C3B0);

  /// Ombre du filtre sélectionné (terre cuite 70 %).
  static const treasuryFilterShadow = Color(0xB3B85C2C);

  /// Ombre des cartes de caisse (bleu profond 70 %).
  static const treasuryRegisterShadow = Color(0xB30E2D42);

  /// Ombre des cartes et panneaux (texte 5 %).
  static const treasuryCardShadow = Color(0x0D2C2A26);

  // ── Résultats ▸ Bulletins ─────────────────────────────────────────────────
  /// « Scellée » : le vert savane, son voile et son encre sombre.
  static const bulletinSealedSoft = Color(0xFFE8F0EA);
  static const bulletinSealedInk = Color(0xFF2F5439);

  /// « À clôturer », « Incomplète » et le bandeau de clôture : la terre cuite.
  static const bulletinNextSoft = terreCuiteSoft;
  static const bulletinNextInk = terreCuiteDark;

  // ── Résultats ▸ Tableau de bord ────────────────────────────────────────────────
  /// « Clôturée » : le voile du vert savane (statut, pastille d'écart en hausse).
  static const rtbClosedSoft = Color(0xFFE6F0E8);

  /// L'encre d'une hausse et du taux de réussite.
  static const rtbUpInk = Color(0xFF2F5A3B);

  /// « En cours », « Provisoire » : le voile ocre.
  static const rtbCurrentSoft = Color(0xFFFBF1DF);

  /// Le liseré du bandeau « Provisoire ».
  static const rtbCurrentBorder = Color(0xFFEBCB8B);

  /// Le texte courant du bandeau « Provisoire ».
  static const rtbCurrentText = Color(0xFF5E4508);

  /// « À venir » : le voile gris chaud.
  static const rtbUpcomingSoft = Color(0xFFEFECE4);

  /// Une baisse, un élève sous le seuil : le voile rouge.
  static const rtbDownSoft = Color(0xFFFBEAE7);

  /// L'encre d'une baisse et du seuil (6,1:1 sur blanc).
  static const rtbDownInk = Color(0xFFA93226);

  /// Un groupe de la frise (trimestre, semestre).
  static const rtbGroupSurface = Color(0xFFF4F7F9);
  static const rtbGroupBorder = Color(0xFFE3EAEF);

  /// Le groupe qui contient la cible choisie.
  static const rtbGroupSelectedSurface = Color(0xFFFFF6E5);
  static const rtbGroupSelectedBorder = Color(0xFFE6BD6E);

  /// L'encre or sur fond clair : libellé du groupe choisi, période choisie sur la courbe.
  static const rtbGoldInk = Color(0xFF8A5A12);

  /// Une case de la frise.
  static const rtbCellBorder = Color(0xFFDCE6ED);

  /// La case choisie (fond or doux).
  static const rtbCellSelectedBorder = Color(0xFFC8902F);

  /// Le pointillé d'une case à venir.
  static const rtbCellUpcomingBorder = Color(0xFFCBD6DE);
  static const rtbCellHoverBorder = Color(0xFF9FB8C8);

  /// Le rail des jauges de réussite.
  static const rtbGaugeTrack = Color(0xFFE6EDF2);

  /// Le filet entre les listes de temps et de périmètre.
  static const rtbPicker = Color(0xFFD2DEE6);

  /// Le contour des boutons secondaires du bandeau.
  static const rtbOutlineButton = Color(0xFFB9CBD7);

  /// Une tranche sous le seuil (histogramme).
  static const rtbFail = Color(0xFFD9746A);

  /// Une tranche entre le seuil et 70 %.
  static const rtbMid = Color(0xFF2F6688);

  /// Une tranche de 70 % et plus.
  static const rtbGood = Color(0xFF4F8A5E);

  /// Résultats par classe ▸ Par cours : six tranches (fond, encre), de
  /// « 80 et plus » à « moins de 40 » (spec C17).
  static const rclHeat80 = Color(0xFFB6D9BE);
  static const rclHeat70 = Color(0xFFD5EAD9);
  static const rclHeat60 = Color(0xFFDCE7F0);
  static const rclHeat50 = Color(0xFFEEF1F4);
  static const rclHeat40 = Color(0xFFF8DEDB);
  static const rclHeatLow = Color(0xFFF0C1BA);
  static const rclHeatInkGood = Color(0xFF2E5F3A);
  static const rclHeatInkMid = Color(0xFF1B3D55);
  static const rclHeatInkLow = Color(0xFFB23A2E);

  /// La prune de la répartition et des cours faibles.
  static const rtbPlum = Color(0xFF7A4E68);
  static const rtbPlumSoft = Color(0xFFF5EDF2);

  /// La médaille d'or du podium.
  static const rtbGold = Color(0xFFC8962E);

  /// « Désactiver (n) » sur la barre de sélection (Première inscription v2).
  static const feSelectionGold = absenceReasonGold;
  static const rtbGoldFrom = Color(0xFFFBF1DC);
  static const rtbGoldTo = Color(0xFFF3DDAE);

  /// La médaille d'argent.
  static const rtbSilver = Color(0xFF7D8794);
  static const rtbSilverFrom = Color(0xFFF4F6F8);
  static const rtbSilverTo = Color(0xFFE2E7EC);

  /// La médaille de bronze.
  static const rtbBronze = Color(0xFFA0603A);
  static const rtbBronzeFrom = Color(0xFFF8ECE3);
  static const rtbBronzeTo = Color(0xFFEBD3C2);

  /// Le titre or de la bulle de la courbe, sur bleu profond.
  static const rtbTooltipTitle = Color(0xFFF3D9A8);

  /// La pastille de la série bleue dans la bulle sombre.
  static const rtbLineSoft = Color(0xFF8FB8D4);

  /// Le rail de la frise de clôture et de l'anneau de saisie.
  static const rtbTrack = Color(0xFFE5E0D5);
  static const rtbTrackUpcoming = Color(0xFFC9C3B5);

  /// Une classe prête (carte de préparation).
  static const rtbReadySurface = Color(0xFFF2F7F3);

  /// Une classe en retard de saisie.
  static const rtbLateSurface = Color(0xFFFFF9EE);
  static const rtbLateBorder = Color(0x44D68910);
  static const rtbReadyBorder = Color(0x333D6B4A);

  /// Le haut du dégradé sous la courbe principale (16 %).
  static const rtbAreaTop = Color(0x291B4D6B);
  static const rtbAreaBottom = Color(0x001B4D6B);

  /// La bande or de la période choisie sur la courbe.
  static const rtbSelectionBand = Color(0x66FBEBD0);

  /// L'ombre des panneaux (bleu profond 7 %).
  static const rtbPanelShadow = Color(0x120E2D42);

  /// Ombre d'une carte soulevée au survol (podium, classe en préparation).
  static const rtbHoverShadow = Color(0x260E2D42);

  /// Sans ombre : même teinte, opacité nulle (l'ombre s'estompe sans gris).
  static const rtbHoverShadowNone = Color(0x000E2D42);

  /// Le reflet qui passe sur la carte du 1er, et ses bords transparents.
  /// Fond d'une ligne ou d'une cellule survolée : elle s'éclaire.
  static const rtbHoverWash = Color(0xFFF4F7FA);

  static const rtbShine = Color(0x73FFFFFF);
  static const rtbShineClear = Color(0x00FFFFFF);

  /// L'ombre de la case choisie.
  static const rtbSelectedShadow = Color(0x52C8902F);

  /// Le repère de la moitié sur une jauge.
  static const rtbGaugeMarker = Color(0x660E2D42);

  /// Une case d'examen, posée sur le sable.
  static const rtbExamSurface = Color(0xFFFBF6EA);
  static const rtbExamBorder = Color(0xFFEFE0C2);

  // ── Résultats ▸ Bulletins (spec Bulletins v1, §4.10) ──────────────────
  /// La case d'un trimestre (semestre) « avec l'examen » : bleu pâle.
  static const bulTrimesterSurface = Color(0xFFF0F4F7);
  static const bulTrimesterBorder = Color(0xFFD7E1E8);

  /// La prochaine étape à sceller : pointillés et étiquette orange.
  static const bulNextBorder = Color(0xFFD68910);

  /// Les pastilles d'état d'un bulletin provisoire et de remise.
  static const bulCompleteSoft = Color(0xFFEBF2F7);
  static const bulCompleteInk = Color(0xFF1B4D6B);
  static const bulSentSoft = Color(0xFFE4EEF5);
  static const bulSentInk = Color(0xFF1B4D6B);
  static const bulPendingSoft = Color(0xFFEFEEEA);
  static const bulPendingInk = Color(0xFF6B675F);

  /// L'encadré d'aide du panneau scellé.
  static const bulHelpSurface = Color(0xFFF2F6F9);

  /// La bascule de mode : rail, tuile d'icône active, sous-titre actif.
  static const coteModeRail = Color(0xFFEEF1F4);
  static const coteModeIconTileOn = Color(0xFF2B4A5F);
  static const coteModeHintOn = Color(0xB3FFFFFF);

  /// Le bandeau d'une étape clôturée, et le message d'un cours complet.
  static const coteClosedSurface = Color(0xFFEEF4EF);
  static const coteClosedBorder = Color(0xFFCFE1D4);

  /// Liste des cours : le liseré du cours actif, sur le bleu pâle.
  static const coteListActiveBorder = Color(0xFFCFDDE8);

  /// Le ruban collant : blanc légèrement transparent.
  static const coteRibbonSurface = Color(0xF2FFFFFF);
  static const coteOneFooter = Color(0xFFFAFCFE);
  static const coteRibbonShadow = Color(0x1A16324F);

  /// « Sous la moitié » quand il y en a : l'ocre pâle.
  static const coteBelowSoft = Color(0xFFFDF1DE);

  /// La grille de la saisie par cours : l'en-tête.
  static const coteGridHeader = Color(0xFFF4F7FA);

  /// … une ligne sur deux.
  static const coteGridZebra = Color(0xFFF9FBFC);

  /// Le message « cours complet ».
  static const coteEnteredSurface = Color(0xFFE4F0E6);
  static const coteStatutSurface = Color(0xFFF1EDE6);
  static const coteCompleteSurface = Color(0xFFEEF5EF);
  static const coteCompleteBorder = Color(0xFFCFE2D4);

  // ─── Finances v2 · encaissement ──────────────────────────────────────────
  /// La frappe surlignée dans un nom (saisie assistée, liste) : pêche de la
  /// maquette.
  /// Compte et liste de l'Encaissement v2, relevés sur la maquette : filet
  /// d'un panneau, cases Coût / Payé / Reste, barre, lignes d'une carte.
  static const finBillRule = Color(0xFFCBD6DD);
  static const finBillCostWash = Color(0xFFF6F8FA);
  static const finBillPaidWash = Color(0xFFF1F8F3);
  static const finBillLeftWash = Color(0xFFFDF3F1);
  static const finBillZero = Color(0xFFB4BEC6);
  static const finBillBar = Color(0xFF2F9E5B);
  static const finBillBarTrack = Color(0xFFF6E1DD);
  static const finBillCardBorder = Color(0xFFE4EAEF);
  static const finBillLine = Color(0xFFEEF2F5);
  static const finBillUpcomingWash = Color(0xFFF1F4F6);
  static const finBillEyeBorder = Color(0xFFCCDAE2);
  static const finBillRail = Color(0xFFDEE9F1);
  static const finBillActivities = Color(0xFF2E6E8E);
  static const finBillChipBorder = Color(0xFFE2BBA3);
  static const finBillMatchWash = Color(0xFFF6DDCB);

  /// Compte de l'élève : « Reste à payer » sur le bandeau sombre (terre cuite
  /// éclaircie, ≥ 4,5:1 sur `bleuProfond`).
  static const finBillAccountRemainingOnDark = Color(0xFFF2A57E);

  /// « Où en est… » en retard : le voile rosé du bloc et son bord.
  static const finBillAccountLateWash = Color(0xFFFDF3F1);
  static const finBillAccountLateBorder = Color(0xFFF3D3CD);

  // ─── Assistant d'inscription v2 (spec du 16/12) ───────────────────────────
  // Une teinte par étape : la pastille courante, l'icône et le filet de la
  // carte d'étape la prennent. Relevées sur les captures de la maquette.

  static const asstStepIdentity = bleuArdoise;
  static const asstStepAddress = vertSavane;
  static const asstStepPreviousYear = info;
  static const asstStepTarget = Color(0xFFA0712E);
  static const asstStepGuardians = Color(0xFF8E2350);

  /// Assistant (M8) : ombre d'une carte du récapitulatif soulevée au survol.
  static const asstCardHoverShadow = Color(0x24152A3A);
  static const asstStepAttachments = Color(0xFF6E5A4A);
  static const asstStepFees = Color(0xFFB8892E);

  /// Étape Pièces (maquette v2.2) : carte, filet, bouton et fichier ajouté.
  /// Contour d'un bouton second discret ([EteeloButton.outline]).
  static const outlineQuiet = Color(0xFFC3D0D8);

  /// Vérifier : fond d'une carte « à compléter ».
  static const asstReviewPending = Color(0xFFFFFDF5);
  static const asstDocFill = Color(0xFFFCFEFD);
  static const asstDocBorder = Color(0xFFE0EAEA);
  static const asstDocButtonBorder = Color(0xFFD3DEE4);
  static const asstDocChipFill = Color(0xFFF0F9F4);
  static const asstDocChipBorder = Color(0xFFD5E6DC);
  static const asstStepReview = terreCuite;

  /// Une étape franchie : pastille pleine et libellé.
  static const asstStepDone = vertSavane;

  /// Une étape pas encore atteinte : contour, icône et libellé.
  static const asstStepIdleBorder = Color(0xFFD9DEE3);
  static const asstStepIdleInk = Color(0xFF9AA5B1);
  static const asstStepIdleFill = Color(0xFFF4F6F8);

  /// Le point « brouillon enregistré » sur la barre sombre.
  static const asstSavedOnDark = Color(0xFF9FD9B4);

  /// Assistant v2 : la synthèse « Il reste {n} » sur l'aperçu sombre (rouge
  /// éclairci pour rester lisible sur le bleu).
  static const asstVerdictRemaining = Color(0xFFF2A29A);

  /// « n à compléter » sur le même aperçu : or clair, encre [warningInk].
  static const asstVerdictConfirmable = Color(0xFFF4D58D);

  /// Le trait entre deux étapes non franchies.
  static const asstStepTrack = Color(0xFFE3E7EB);

  // ─── Finances v2 · frais et échéances (spec fin-bareme) ──────────────────
  /// Liserés des quatre repères du bandeau (R7) : total, inscription, échu,
  /// prochaine échéance.
  static const finFeesMarkerTotal = Color(0xFF9DB9D6);
  static const finFeesMarkerEnrollment = Color(0xFF9FD9B4);
  static const finFeesMarkerDue = Color(0xFFF2A29A);
  static const finFeesMarkerNext = Color(0xFFEBD5A3);

  /// Pastilles de devise : dollars en bleu, francs en vert.
  static const finFeesUsdSoft = Color(0xFFE3ECF5);
  static const finFeesCdfSoft = Color(0xFFE2F0E5);

  /// Une échéance échue : encre rouge, fond rosé de la ligne et de la date.
  static const finFeesDueInk = Color(0xFFB3261E);
  static const finFeesDueSoft = Color(0xFFFCE9E6);
  static const finFeesDueRow = Color(0xFFFEF8F6);
  static const finFeesDueBorder = Color(0xFFF4CFC8);

  /// La prochaine échéance : terre cuite, pastille et carte.
  static const finFeesNextSoft = Color(0xFFFBE7DA);
  static const finFeesNextBorder = Color(0xFFF0C9AE);

  /// Relevés de la maquette : icônes de panneau, crayon, pavé de date et
  /// anneau d'un mois à venir, ligne de total paire de la grille, contour des
  /// boutons blancs.
  static const finFeesIconBorder = Color(0xFFDCD8C6);
  static const finFeesIconSoft = Color(0xFFF4EEDF);
  static const finFeesIconBlueBorder = Color(0xFFC6D4DC);
  static const finFeesIconBlueSoft = Color(0xFFE6ECF0);
  static const finFeesPencilSoft = Color(0xFFFCEEE6);
  static const finFeesDateSoft = Color(0xFFF1F5F8);
  static const finFeesDotDueRing = Color(0xFFFBDDD8);
  static const finFeesDotIdle = Color(0xFFC9D4DD);
  static const finFeesTotalAlt = Color(0xFFF7F0DE);
  static const finFeesButtonBorder = Color(0xFFBDD0DB);

  /// Une ligne d'échéance à venir, et le filet de l'échéancier.
  static const finFeesRow = Color(0xFFF7FAFC);
  static const finFeesTrack = Color(0xFFD5DCE3);

  /// La bande « Total de l'année » et la colonne de total de la grille.
  static const finFeesTotalBand = Color(0xFFFAF4E6);
  static const finFeesTotalBorder = Color(0xFFEADFC4);

  /// L'en-tête crème des tableaux (comparaison, grille).
  static const finFeesTableHead = Color(0xFFFBF6EA);

  /// Teintes des frais (liseré de la carte, puce de l'échéancier, filet de
  /// colonne de la grille), par rang du frais dans l'année.
  static const finFeesFeeTones = <Color>[
    vertSavane,
    bleuArdoise,
    orDoux,
    finBillActivities,
    terreCuite,
    Color(0xFF6B4E9B),
  ];

  // ── Finances v2 ────────────────────────────────────────────────────────────

  /// L'encre des noms, libellés et montants des écrans Finances v2 ; le noir
  /// chaud y reste aux titres de panneau et aux libellés de champ.
  static const financeInk = bleuProfond;

  /// L'encre du texte courant d'une ligne : date, classe, échéance.
  static const financeBodyInk = Color(0xFF33424D);

  /// Ce qui est payé, ce qui reste dû.
  static const financePaidInk = gestureOk;
  static const financeDueInk = error;

  /// L'habillage de leurs tables.
  static const financeTableHeader = Color(0xFFF4DFD2);
  static const financeTableHeaderInk = Color(0xFF8A3A17);

  /// #FCFBF8 sur blanc, en voile : la ligne laisse voir le cadre dessous.
  static const financeTableZebra = Color(0x089B7A16);

  // ── Finances v2 · tableau de bord ──────────────────────────────────────────

  /// Une caisse = une couleur, du bandeau au journal : dollars en ardoise,
  /// francs en savane ; le mobile money (compte séparé) en violet.
  static const finDashUsd = bleuArdoise;
  static const finDashCdf = vertSavane;
  static const finDashMm = Color(0xFF6B4FA0);
  static const finDashMmSoft = Color(0xFFF1ECF8);

  /// Les annulations, sous l'axe du rythme et dans le journal.
  static const finDashCancel = error;
  static const finDashCancelSoft = Color(0xFFFBECEA);

  /// La barre d'aujourd'hui (« Aujourd'hui » : en relief).
  static const finDashToday = terreCuite;

  /// Les filets des tuiles sur le bandeau sombre, éclaircis pour se lire.
  static const finDashTileUsd = Color(0xFF9CC3DE);
  static const finDashTileCdf = Color(0xFFA8D5B5);
  static const finDashTileMm = Color(0xFFB9A6E0);
  static const finDashTileEquivalent = orDoux;

  /// Répartition : filles et garçons, éclaircis pour le bandeau sombre.
  static const clsRepTileGirls = Color(0xFFF0C3AE);
  static const clsRepTileBoys = Color(0xFFA9D0E8);

  /// Les étiquettes d'une tuile (« compte séparé », « indicatif »).
  static const finDashTagMmFill = Color(0x337B5EA7);
  static const finDashTagMmInk = Color(0xFFD9CCF5);
  static const finDashTagGoldFill = Color(0x2ED9A24E);

  /// La tendance d'une caisse sur le bandeau.
  static const finDashTrendUpFill = Color(0x2E9FD9B4);
  static const finDashTrendUpInk = Color(0xFF9FD9B4);
  static const finDashTrendDownFill = Color(0x2EF2A29A);
  static const finDashTrendDownInk = Color(0xFFF2A29A);

  /// Le voile du graphique d'une caisse et des cartes « Frais réglés ».
  static const finDashUsdWash = Color(0xFFEEF4F9);
  static const finDashUsdWashBorder = Color(0xFFD5E3EE);
  static const finDashCdfWash = Color(0xFFEEF6EF);
  static const finDashCdfWashBorder = Color(0xFFD6E7D9);

  /// « À traiter » : rouge (sans motif), ocre (annulés, tardives, à rendre).
  static const finDashPointRed = error;
  static const finDashPointRedSoft = Color(0xFFFBECEA);
  static const finDashPointOcre = Color(0xFFC98A1B);
  static const finDashPointOcreSoft = Color(0xFFFBF1E1);
  static const finDashToProcessWash = Color(0xFFFDF3F1);

  /// Les rubriques d'une caisse, dans l'ordre de leur poids.
  static const finDashFeeItemPalette = [
    bleuArdoise,
    orDoux,
    vertSavane,
    Color(0xFF2E7DA6),
    terreCuite,
    finDashMm,
    Color(0xFF6E5A4A),
    Color(0xFF8E2350),
  ];

  /// Les étiquettes « soldé » / « acompte » d'une rubrique.
  static const finDashFeePaidInk = Color(0xFF2F5A3B);
  static const finDashFeePaidFill = Color(0xFFE7F2EC);
  static const finDashFeePartialInk = Color(0xFF8A5800);
  static const finDashFeePartialFill = Color(0xFFFBF3E3);

  /// L'encre et le fond des statuts et des médaillons d'or.
  static const finDashPaidInk = vertSavane;
  static const finDashPaidFill = Color(0xFFEAF3EC);
  static const finDashPartialInk = Color(0xFFA66A00);
  static const finDashPartialFill = Color(0xFFFBF1E1);

  // ── Fiche du reçu et aperçu du ticket ──────────────────────────────────────

  static const finReceiptBody = Color(0xFFF6F8FA);
  static const finReceiptRule = Color(0xFFEEF2F5);
  static const finReceiptBorder = Color(0xFFE4EAEF);
  static const finReceiptIcon = Color(0xFF6B7A86);
  static const finReceiptAllocHead = Color(0xFFFBF6EA);
  static const finReceiptAllocRule = Color(0xFFEADFC6);
  static const finReceiptAllocIcon = Color(0xFFB07A12);
  static const finReceiptErrorWash = Color(0xFFFBF8F1);
  static const finReceiptCancelBorder = Color(0xFFF2C9C1);
  static const finReceiptCorrectBorder = Color(0xFFC9DCE8);
  static const finReceiptButtonBorder = Color(0xFFBCCBD6);
  static const finReceiptHover = Color(0xFFF1F6FA);
  static const finReceiptCancelHover = Color(0xFFFDF1EE);
  static const finReceiptTerreHover = Color(0xFFA34F24);
  static const finReceiptAccountWash = Color(0xFFEEF5F9);
  static const finReceiptHalo = Color(0x733D6B4A);
  static const finReceiptHaloCancelled = Color(0x99B3261E);

  static const finReceiptBar = Color(0xFFF4F7F9);
  static const finReceiptDesk = Color(0xFFE6ECF0);
  static const finReceiptDeskDot = Color(0xFFDFE6EB);
  static const finReceiptPaperInk = Color(0xFF111111);
  static const finReceiptPaperShadow = Color(0x1A0E2D42);
  static const finReceiptCut = Color(0xFF9E9E9E);
  static const finReceiptOriginalFill = Color(0xFFE7F4EC);
  static const finReceiptChosen = Color(0xFFEBF2F7);
  static const finReceiptChosenHalo = Color(0x1F1B4D6B);
  static const finReceiptIconWash = Color(0xFFF1F4F6);
  static const finReceiptOptionOn = Color(0xFFF7FAFC);
  static const finReceiptOptionOnBorder = Color(0xFFBFD3E2);
  static const finReceiptSwitchOn = Color(0xFF2F7A4A);
  static const finReceiptSwitchOff = Color(0xFFC9D3DA);
  static const finReceiptNote = Color(0xFFF1F6F2);

  // --- Résultats ▸ Tableau de bord v2 (relevés sur la maquette) ---
  static const rdReady = Color(0xFF3D8B57);
  static const rdReadyInk = Color(0xFF2F7A4A);
  static const rdReadySoft = Color(0xFFE7F4EC);
  static const rdReadyCell = Color(0xFFB0D1BE);
  static const rdReadyLine = Color(0xFFD5EADC);
  static const rdReadyWash = Color(0xFFF5FAF6);
  static const rdAlmost = orDoux;
  static const rdAlmostInk = Color(0xFF8A5A00);
  static const rdAlmostSoft = Color(0xFFFBF1DF);
  static const rdAlmostCell = Color(0xFFF0D7AF);
  static const rdAlmostLine = Color(0xFFF0DDB4);
  static const rdLate = Color(0xFFC3523F);
  static const rdLateInk = Color(0xFFA93226);
  static const rdLateSoft = Color(0xFFFBE9E6);
  static const rdLateCell = Color(0xFFE9B8B0);
  static const rdNeutral = Color(0xFF9FB0BC);
  static const rdNeutralInk = Color(0xFF5E6E7A);
  static const rdNeutralSoft = Color(0xFFEEF2F5);
  static const rdNeutralCell = Color(0xFFDCE4EA);
  static const rdFigure = Color(0xFFF1EDE2);
  static const rdMedallion = Color(0xFFF1ECE0);
  static const rdMedallionBorder = Color(0xFFE0D7BF);
  static const rdMedallionInk = Color(0xFF8A5A00);
  static const rdLockSoft = Color(0xFFECECE9);
  static const rdLockLine = Color(0xFFB9BDC0);
  static const rdLockInk = Color(0xFF4A4A44);
  static const rdTrackNow = Color(0xFFD98A17);
  static const rdTrackNowHalo = Color(0xFFFBE9CD);
  static const rdTrackNext = Color(0xFFC9C5B9);
  static const rdTrackRail = Color(0xFFE6E2D7);
  static const rdWarnSurface = Color(0xFFFCF1DD);
  static const rdWarnLine = Color(0xFFEBCB8B);
  static const rdMedalGold = [Color(0xFFF1C978), Color(0xFFC98F2E)];
  static const rdMedalSilver = [Color(0xFFE6EAEE), Color(0xFFA3ADB9)];
  static const rdMedalBronze = [Color(0xFFE9B08C), Color(0xFFB06436)];
  static const rdMedalGoldInk = Color(0xFF5E3D06);
  static const rdPodiumFirst = [Color(0xFFFFF8E8), Color(0xFFFFFDF8)];
  static const rdPodiumLine = Color(0xFFEBCB8B);
  static const rdPodiumGlow = Color(0x33D9A24B);
  static const rdRateWash = Color(0xFFEAF5EE);
  static const rdCurveFill = Color(0xFFE9F3EC);
  static const rdAlertRed = Color(0xFFFCEEEC);
  static const rdAlertRedLine = Color(0xFFF1CFC9);
  static const rdAlertOchre = Color(0xFFFDF7EA);
  static const rdAlertOchreLine = Color(0xFFF0E0BC);
  static const rdAlertClay = Color(0xFFFBF1EC);
  static const rdAlertClayLine = Color(0xFFEFD5C8);
  static const rdAlertBlue = Color(0xFFEFF4F8);
  static const rdAlertBlueLine = Color(0xFFD5E0EA);
  static const rdOpenBorder = Color(0xFFC9D8E4);
  static const rdHeadOpen = Color(0xFFF6FAFD);
  static const rdRowLine = Color(0xFFEDF0F3);
  static const rdEye = Color(0xFFEFF4F8);
  static const rdSheet = Color(0xFFF6F8FA);
  static const rdSelectBorder = Color(0xFFD9E3EA);
  static const rdTileAverage = Color(0xFF99C1DA);
  static const rdTileRate = Color(0xFF9DCEB0);
  static const rdTileEntry = Color(0xFFE9C082);
  static const rdTileTrack = Color(0x2EFFFFFF);
  static const rdTileUp = Color(0xFF93D2AB);
  static const rdFriseSelectedVeil = Color(0x29D9A24E);
  static const rdFriseShadow = Color(0x59D9A24E);
  static const rdBadgeSoft = Color(0xFFFBEAE7);

  // Résultats par classe v2 (maquette).
  static const rcvThresholdTick = Color(0x400A2233);
  static const rcvHeadDark = Color(0xFF9C4A22);
  static const rcvHeatBand = Color(0xFFF1F6FA);
  static const rcvMentionVeil = Color(0x4DD9A24E);
  static const rcvMentionInk = Color(0xFFF6D59A);
  static const rcvUnderWash = Color(0xFFFFFBFA);
  static const rcvRiseWash = Color(0xFFE4F2E9);
  static const rcvDropWash = Color(0xFFFBE5E1);
  static const rcvNearWash = Color(0xFFF9ECD2);

  // Palmarès v2 : les rubans de mention (trait, encre, fond).
  static const rpvGold = Color(0xFFC9A050);
  static const rpvGoldInk = Color(0xFF7A5410);
  static const rpvGoldSoft = Color(0xFFFAEED8);
  static const rpvGreen = Color(0xFF4C8A5F);
  static const rpvGreenInk = Color(0xFF1F5A38);
  static const rpvGreenSoft = Color(0xFFE5F0E9);
  static const rpvBlue = Color(0xFF2E6488);
  static const rpvBlueInk = Color(0xFF1C4E70);
  static const rpvBlueSoft = Color(0xFFDEEDF4);
  static const rpvSlate = Color(0xFF8796A5);
  static const rpvSlateInk = Color(0xFF46525C);
  static const rpvSlateSoft = Color(0xFFEDEFF3);
  static const rpvRed = Color(0xFFD8736C);
  static const rpvRedInk = Color(0xFFA93226);
  static const rpvRedSoft = Color(0xFFFBE4E2);
  static const rpvHeadWash = Color(0xFFFDF8EE);
  static const rpvTotalWash = Color(0xFFFAF7F0);
  static const rpvWatermark = Color(0x0DB85C2C);
  static const rpvCellBelow = Color(0xFFFBF1F1);
  static const rpvRowWash = Color(0xFFFAFCFE);
  static const rpvUnrankedWash = Color(0xFFFAFAF8);
  static const rpvFootWash = Color(0xFFECF3F6);
  static const rpvCeremonyCenter = Color(0xFF1A4668);
  static const rpvCeremonyEdge = Color(0xFF0A2136);

  // ── Résultats ▸ Documents v2 : une encre par document ────────────────────
  static const docBulletins = bleuArdoise;
  static const docFiche = coteDomainPrune;
  static const docPalmares = terreCuite;
  static const docCotes = rdAlmostInk;
  static const docClassement = info;
  static const docEvolution = Color(0xFF3F6B4B);
  static const docPrix = Color(0xFFAE7630);
  static const docOutdatedGauge = Color(0xFFF1A79A);
  static const docCta = [Color(0xFFC46C37), Color(0xFFB4562A)];
  static const docCtaShadow = Color(0x40B85C2B);
  static const docCardLine = Color(0xFFE6EAEE);
  // ── Dépenses v2 (registre) ────────────────────────────────────────────
  static const depTileDisbursed = Color(0xFFA8D5B5);
  static const depTileToPay = Color(0xFF9CC3DE);
  static const depTilePending = Color(0xFFF1B5A8);
  static const depTileToVisa = Color(0xFFF0CF9A);
  static const depTileActive = Color(0x33FFFFFF);
  static const depDialogBody = Color(0xFFF6F8FB);
  static const depDialogLine = Color(0xFFE6E9ED);
  static const depMobileMoney = Color(0xFF2E6F8F);
  static const depPaper = Color(0xFFFBF8F1);
  static const depReminderWash = Color(0xFFE6EFF6);
  static const depReminderBorder = Color(0xFFCFE0EA);
  static const depPillBorder = Color(0xFFB9CDD9);
  static const depActionGlow = Color(0x59B85C2B);
  static const depDayOpen = Color(0xFFEFF5F9);
  static const depDayTrack = Color(0xFFEDEFF1);
  static const depFilterOn = Color(0xFFE9F1F6);

  // « Mes écoles » — la couleur d'IDENTITÉ d'une école : début et fin du
  // dégradé de sa bande, puis l'aplat de ses boutons.
  static const schoolBlueStart = Color(0xFF1B4D6B);
  static const schoolBlueEnd = Color(0xFF144059);
  static const schoolBlueSolid = Color(0xFF134464);
  static const schoolTerracottaStart = Color(0xFFB85C2C);
  static const schoolTerracottaEnd = Color(0xFF794935);
  static const schoolTerracottaSolid = Color(0xFF97512F);
  static const schoolGreenStart = Color(0xFF3D6B4A);
  static const schoolGreenEnd = Color(0xFF2E5447);
  static const schoolGreenSolid = Color(0xFF2E5B46);
  static const schoolPlumStart = Color(0xFF7A4B66);
  static const schoolPlumEnd = Color(0xFF524358);
  static const schoolPlumSolid = Color(0xFF644662);
  static const schoolLakeStart = Color(0xFF2E6E8E);
  static const schoolLakeEnd = Color(0xFF1F4F69);
  static const schoolLakeSolid = Color(0xFF245C78);
  static const schoolBronzeStart = Color(0xFF8A6A3D);
  static const schoolBronzeEnd = Color(0xFF5E4A30);
  static const schoolBronzeSolid = Color(0xFF6E5432);
  static const schoolRoleInk = Color(0xFF6B4A2B);
  static const schoolRoleSoft = Color(0xFFF6F0E4);

  /// L'ombre de l'onglet actif d'une bascule.
  static const calendarTabsShadow = Color(0xCCB85C2C);

  // Agenda & Horaires v2 : le bandeau commun aux trois écrans.
  static const agendaHeroGlow = Color(0x6BB85C2B);
  static const agendaHeroGlowEnd = Color(0x00B85C2B);
  static const agendaHeroRule = Color(0x24FAFAF7);
  static const agendaHeroTile = Color(0x14FFFFFF);
  static const agendaHeroLead = Color(0x24FFFFFF);
  static const agendaHeroLeadBorder = Color(0x8CD9A14A);
  static const agendaHeroTrack = Color(0x29FFFFFF);
  static const agendaHeroGold = Color(0xFFF0C067);
  static const agendaHeroRing = Color(0xFFE9C685);
  static const agendaHeroOk = Color(0xFF8FE0A6);
  static const agendaHeroRingDone = Color(0xFF6FD08C);
  static const agendaHeroDanger = Color(0xFFFFB4A2);
  static const agendaRail = Color(0xFFEDF1F4);
  static const agendaSegmentCount = Color(0xFFDDE4EA);

  // Calendrier d'une année v2.
  static const agdYearTrackMark = Color(0xD9FAFAF7);

  // Agenda ▸ Calendriers scolaires v2.
  static const agdCalMedallion = Color(0xFFF9E8E1);
  static const agdCalMedallionBorder = Color(0x40B85C2C);
  static const agdCalRule = Color(0x80B85C2C);
  static const agdCalRuleEnd = Color(0x00B85C2C);
  static const agdCalRail = Color(0xFFD5DCE2);
  static const agdCalTodayHalo = Color(0x40D9A24E);
  static const agdCalCount = Color(0xFFEAF0F5);
  static const agdCalSectionRule = Color(0xFFE3E8EC);
  static const agdCalSectionRuleEnd = Color(0x00E3E8EC);
  static const agdCalFact = Color(0xFFF8F9FB);
  static const agdCalStepOff = Color(0xFFE6EAF1);
  static const agdCalOfflineBorder = Color(0xFFE8D9B0);

  // Emploi du temps v2 (agdTt).
  static const agdTtDotSelected = Color(0xFFF1D6C6);
  static const agdTtConflictSurface = Color(0xFFFBEAE7);
  static const agdTtConflictStripe = Color(0xFFF8DFDA);
  static const agdTtNoneDot = Color(0xFF8C98A2);

  // Classes v2 ▸ Listes d'élèves : la couleur de chaque cycle, son fond et son
  // encre (≥ 4,5:1 sur le fond), les chiffres du bandeau, les boutons fichier.
  static const clsListMaternelle = Color(0xFF9D174D);
  static const clsListMaternelleSoft = Color(0xFFFBEAF1);
  static const clsListPrimaire = vertSavane;
  static const clsListPrimaireSoft = Color(0xFFEDF5EF);
  static const clsListCteb = Color(0xFF2E6E8E);
  static const clsListCtebSoft = Color(0xFFEAF2F7);
  static const clsListHumanites = Color(0xFFA9772E);
  static const clsListHumanitesInk = Color(0xFF80571C);
  static const clsListHumanitesSoft = Color(0xFFFBF4E4);
  static const clsListGirlsOnBanner = Color(0xFFF4C4A8);
  static const clsListBoysOnBanner = Color(0xFFA5CDE6);
  static const clsListGirlsSoft = Color(0xFFFCEDE4);
  static const clsListMatch = Color(0xFFFBE0AE);
  static const clsListWaitingFill = Color(0xFFFFFBF2);
  static const clsListWaitingSoft = Color(0xFFFBF1DF);
  static const clsListWaitingInk = Color(0xFF8A5800);
  static const clsListXlsxSoft = Color(0xFFE7F4EC);
  static const clsListXlsxInk = Color(0xFF23653B);
  static const clsListTrack = Color(0xFFE9EEF2);
  static const clsListPaperTray = Color(0xFFDFE7EE);

  // ── Classes v2 · tableau de bord ───────────────────────────────────────────

  /// Un cycle = une couleur, de sa ligne au tableau : teinte et voile. Le
  /// texte des humanités prend une encre plus sombre que leur teinte.
  static const clsDashMaternelle = Color(0xFF9D164E);
  static const clsDashMaternelleSoft = Color(0xFFFDEAF2);
  static const clsDashPrimaire = vertSavane;
  static const clsDashPrimaireSoft = Color(0xFFEDF5EE);
  static const clsDashCteb = info;
  static const clsDashCtebSoft = Color(0xFFE9F2F7);
  static const clsDashHumanites = hrCategoryAdministrative;
  static const clsDashHumanitesInk = Color(0xFF7D5518);
  static const clsDashHumanitesSoft = Color(0xFFFBF4E4);

  static const clsDashGirls = terreCuite;
  static const clsDashBoys = bleuArdoise;
  static const clsDashOthers = Color(0xFF8B97A0);
  static const clsDashGirlsSoft = Color(0xFFFAEFE9);
  static const clsDashBoysSoft = Color(0xFFEAF1F7);

  /// Les chiffres des tuiles, sur le bandeau.
  static const clsDashBannerGirls = Color(0xFFF3B9A2);
  static const clsDashBannerBoys = Color(0xFFA9CFE9);
  static const clsDashBannerFresh = Color(0xFF6FCF8D);
  static const clsDashBannerLead = Color(0x24F3B9A2);
  static const clsDashBannerLeadEdge = Color(0x99D9A24E);

  /// Les encadrés de chiffres, le rail des choix, la piste d'une barre.
  static const clsDashStat = Color(0xFFF8F9FB);
  static const clsDashRail = Color(0xFFEEF2F5);
  static const clsDashBadge = Color(0xFFDCE3E8);

  // Cours v2
  static const crsExam = Color(0xFF97283F);
  static const crsExamSoft = Color(0xFFF8E8EC);
  static const crsTodoSoft = Color(0xFFFBE8C4);
  static const crsNeutralSoft = Color(0xFFF0EEE9);
  static const crsDoneSoft = Color(0xFFE5F0E7);
  static const crsLowSoft = Color(0xFFFBEAE7);
  static const crsStat = Color(0xFFF2F6F9);
  static const crsDesk = Color(0xFFE6E1DA);
  static const crsNoticeFrom = Color(0xFFFDF1D9);
  static const crsNoticeTo = Color(0xFFFFFBF3);
  static const crsNoticeBorder = Color(0xFFEBCF97);

  /// Mon journal : fait et en retard sur le bandeau sombre, voile bleu.
  static const crsJnDoneOnDark = Color(0xFF9FD8B0);
  static const crsJnLateOnDark = Color(0xFFF2AFA3);
  static const crsJnGoldTrack = Color(0x330F3347);
  static const crsJnSoft = Color(0xFFE6F1F7);
  static const crsJnMeterRest = Color(0xFFE6E1D3);

  /// L'encre secondaire posée sur l'or plein du bandeau.
  static const crsOnGoldMuted = Color(0xCC0F3347);

  // Orga pédagogique ▸ Programmes
  static const opgBand = Color(0xFFFBF5EF);
  static const opgLocked = Color(0xFFF1F4F3);
  static const opgLockedBadge = Color(0xFFE2E5E4);
  static const opgOnBannerTrack = Color(0x38FAFAF7);
}
