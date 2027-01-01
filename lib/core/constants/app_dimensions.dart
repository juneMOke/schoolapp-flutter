import 'package:school_app_flutter/core/constants/app_breakpoints.dart';

class AppDimensions {
  // Largeurs du menu latéral : `AppTheme.sidebarWidth` / `sidebarCollapsedWidth`.
  // Aligné sur AppTheme.topBarHeight (source unique de la hauteur de barre).
  static const topBarHeight = 68.0;
  static const pagePadding = 24.0;
  static const cardRadius = 20.0;
  static const spacingXS = 4.0;
  static const spacingS = 8.0;
  static const spacingM = 16.0;
  static const spacingL = 24.0;
  static const spacingXL = 32.0;

  static const sectionCardRadius = 18.0;
  static const detailCardPadding = 20.0;
  static const detailSectionSpacing = 20.0;
  static const detailHeaderIconSize = 24.0;
  static const detailMiniIconSize = 16.0;
  static const detailHeroAvatarSize = 64.0;
  // Graphique d'évolution : écart minimal entre deux étiquettes d'abscisse.
  static const chartAxisLabelMinSpacing = 44.0;
  // Écran de la coquille encore sans contenu (« en cours de développement »).
  static const shellUnderConstructionIconSize = 64.0;
  static const detailBackButtonWidth = 220.0;
  static const detailContentMaxWidth = 1180.0;

  /// Plafond des écrans de LISTE (tableaux à 6–8 colonnes) : sur un écran de
  /// 1920, la largeur de lecture de 1180 y laissait ~460 dp vides pendant que
  /// les colonnes se serraient. Une fiche ou un formulaire reste à 1180.
  static const listingContentMaxWidth = 1440.0;

  /// Le même plafond sur un écran de 1920 et plus (cf. `PageContentWidth`).
  static const wideContentMaxWidthXL = 1760.0;

  /// Boutique v2 : le compteur − n + (maquette 38, 48 au doigt).
  static const boutiqueStepperButton = 38.0;
  static const boutiqueStepperIcon = 18.0;
  static const boutiqueStepperValue = 38.0;

  // Point de vente v2 : cartes du catalogue, panier latéral, pastilles.
  static const boutiquePosCardMinNarrow = 150.0;
  static const boutiquePosCardMinWide = 190.0;
  static const boutiquePosCardIconBox = 36.0;
  static const boutiquePosCardIcon = 19.0;
  static const boutiquePosCardBar = 4.0;
  static const boutiquePosCountBadge = 26.0;
  static const boutiquePosCartWidth = 400.0;
  static const boutiquePosCardTint = 0.06;
  static const boutiquePosCardIconTint = 0.10;
  static const boutiquePosCardSkeleton = 138.0;
  static const boutiquePosCartIconBox = 32.0;
  static const boutiquePosCartBadge = 20.0;
  static const boutiquePosAddWidth = 560.0;
  static const boutiquePosPairMin = 300.0;
  static const boutiquePosTicketWidth = 302.0;

  // Panier flottant : part du panier du bandeau sortie de l'écran, échelle.
  static const boutiquePosFloatAt = 0.6;
  static const boutiquePosFloatScale = 0.9;

  // Boutique v2, tableau de bord : bandeau, familles, tailles, journal, fiche.
  static const shopDashIntroWidth = 660.0;
  static const shopDashFamilyBadge = 26.0;
  static const shopDashRank = 24.0;
  static const shopDashSizeBars = 108.0;
  static const shopDashSizeBarMin = 2.0;
  static const shopDashSizeBarRadius = 4.0;
  static const shopJournalMinWidth = 760.0;
  static const List<double?> shopJournalSaleWidths = [
    null,
    124.0,
    120.0,
    null,
    130.0,
    60.0,
  ];
  static const List<double?> shopJournalStudentWidths = [
    null,
    null,
    170.0,
    60.0,
  ];
  static const shopSalePopin = 640.0;
  static const shopSalePairMin = 480.0;

  // Boutique v2, page Articles et stock (maquette bq-stock).
  static const boutiqueStockTitle = 30.0;
  static const boutiqueStockTileMin = 98.0;
  static const boutiqueStockCardMin = 350.0;
  static const boutiqueStockCardFilet = 5.0;
  static const boutiqueStockMedallion = 46.0;
  static const boutiqueStockGlyph = 22.0;
  static const boutiqueStockGauge = 4.0;
  static const boutiqueStockGaugeFloors = 4;
  static const boutiqueStockCellPad = 5.0;
  static const boutiqueStockCellLift = 2.0;
  static const boutiqueStockIconTurn = -0.0167;
  static const boutiqueStockIconGrow = 1.06;
  static const boutiqueStockButton = 34.0;
  static const boutiqueStockChip = 34.0;
  static const boutiqueStockField = 40.0;
  static const boutiqueStockFieldWidth = 74.0;
  static const boutiqueStockCountWidth = 90.0;
  static const boutiqueStockGridField = 108.0;
  static const boutiqueStockGridColumn = 150.0;
  static const boutiqueStockPriceWidth = 200.0;
  static const boutiqueStockLevelTile = 126.0;
  static const boutiqueStockCodeWidth = 112.0;
  static const boutiqueStockGesturePopin = 560.0;
  static const boutiqueStockSheetPopin = 600.0;
  static const boutiqueStockEditorPopin = 620.0;
  static const boutiqueStockTimelineDot = 36.0;
  static const boutiqueStockBarButton = 40.0;
  static const boutiqueStockDropBlock = 6.0;
  static const boutiqueStockFieldRing = 2.0;

  /// Colonne du montant et des gestes d'une fiche de vente, sur grand écran.
  static const saleDetailSideColumnWidth = 380.0;

  /// La liste d'un écran liste + fiche (cf. `MasterDetailLayout`) : l'historique
  /// Boutique, la Facturation…
  static const masterListWidth = 440.0;

  /// Les Communiqués, plus larges : chaque ligne porte un extrait du message.
  static const announcementsListWidth = 480.0;

  /// La colonne des professeurs du journal côté direction.
  static const journalTeacherListWidth = 300.0;

  /// La colonne des élèves de la fiche mensuelle des présences.
  static const studentMonthListWidth = 300.0;

  /// L'aperçu d'un élève ancré à droite du tableau du contrôle des frais.
  static const feeControlDockedSheetWidth = 400.0;

  /// Bordure d'une tuile de liste, au repos et quand sa fiche est ouverte.
  static const tileBorderWidth = 1.0;
  static const selectedTileBorderWidth = 2.0;

  /// Largeur de lecture d'une carte de dossier disciplinaire : deux colonnes
  /// dès ~940 dp de contenu.
  static const disciplinaryCaseCardMinWidth = 460.0;

  // Barre de défilement (bureau, navigateur) : fine au repos, élargie au
  // survol pour se saisir sans viser au pixel.
  static const scrollbarThickness = 6.0;
  static const scrollbarHoverThickness = 10.0;

  // Simulation de renvoi (Recouvrement) : 18 parts de flex à ~36 dp — le
  // libellé de classe garde ~180 dp, chaque effectif ~72 dp. En deçà, la
  // table défile plutôt que de rogner les chiffres.
  static const recouvrementSimTableMinWidth = 680.0;

  // Documents élève : trois colonnes de nom à ~140 dp, plus l'avatar et l'œil.
  // En deçà, la liste défile plutôt que de rogner Nom / Post-nom / Prénom.
  static const documentsTableMinWidth = 560.0;
  // Ligne du catalogue de pièces : médaillon de code et badge de nature.
  static const documentsCatalogMedallionSize = 44.0;
  static const documentsNatureBadgePaddingV = 2.0;
  static const documentsNatureBadgeIconSize = 12.0;

  // Feuille devenue modale sur écran large (`showEteeloAdaptiveSheet`) : la
  // largeur d'une liste de reprise lisible.
  static const adaptiveSheetDialogMaxWidth = 560.0;
  // Plancher Material d'une modale : `Dialog` le perd dès qu'on lui passe ses
  // propres contraintes.
  static const dialogMinWidth = 280.0;
  // Confirmation et issue d'une écriture : un message à lire d'un seul regard.
  // Sans plafond, `AlertDialog` (largeur intrinsèque) étale un long message
  // sur une seule ligne de ~1000 dp sur desktop.
  static const confirmationDialogMaxWidth = 480.0;

  /// Sur-couches du calendrier scolaire (maquette CalItemModal / CalEditModal).
  static const calendarDetailMaxWidth = 480.0;
  static const calendarFormMaxWidth = 560.0;

  /// Le liseré de la nature, à gauche de la carte de dates du détail.
  static const calendarDetailAccentWidth = 3.0;

  /// La poignée d'une feuille du bas posée sur un en-tête sombre.
  static const sheetHandleWidth = 40.0;
  static const sheetHandleHeight = 4.0;

  /// Le médaillon rond qui porte l'icône d'une puce de choix.
  static const chipIconMedallionSize = 26.0;
  static const chipIconMedallionIconSize = 13.0;
  // Formulaire de paramétrage (tarif) : deux selects et un montant.
  static const settingsFormDialogMaxWidth = 560.0;
  // Largeurs de modales jusque-là écrites en littéral dans leur fichier.
  static const disciplinaryCommentsDialogMaxWidth = 480.0;
  static const disciplinaryCommentsDialogMaxHeight = 600.0;
  static const disciplinaryViewDialogMaxWidth = 600.0;
  static const evalCreationModalMaxWidth = 500.0;
  static const coursReleveModalMaxWidth = 520.0;
  static const enrollmentDuplicateDialogMaxWidth = 480.0;

  // Fiche d'une vente (boutique) : cartes, gestes, bandeau du montant.
  static const boutiqueSaleActionHeight = 52.0;
  static const boutiqueBeneficiaryDialogMaxWidth = 520.0;
  // Part de la hauteur d'écran qu'une modale de détail peut occuper.
  static const dialogMaxHeightRatio = 0.88;

  // Anneau de focus clavier des zones cliquables maison (EteeloActivatable).
  static const focusRingWidth = 2.0;
  // Largeur de lecture plus resserrée pour la page de facturation (spec §00 :
  // contenu plafonné à 880 dp), centrée et responsive.
  static const facturationContentMaxWidth = 880.0;

  /// Encaissement sur deux colonnes : les créances gardent ~880 dp, la
  /// colonne du payeur et de la date 400 (cf. `FacturationCreatePaymentLayout`).
  static const paymentTwoColumnMaxWidth = 1320.0;
  static const paymentSideColumnWidth = 400.0;
  // Largeur fixe des modales de facturation (spec §00 : centrées, défilables).
  static const facturationModalMaxWidth = 520.0;
  // Sur-couche d'encaissement 2 étapes (Confirmation → Résultat) : largeur 440.
  static const facturationCollectModalMaxWidth = 440.0;
  // Popin « Choisir un payeur » (encaissement). Ses tokens sont à elle et non
  // empruntés à la recherche de tuteur : les deux popins se ressemblent
  // aujourd'hui, mais ajuster l'une ne doit pas déplacer l'autre.
  static const facturationPayerSearchModalMaxWidth = 560.0;

  /// Largeur d'un critère d'identité de la recherche de payeur (Nom,
  /// Post-nom, Prénom), posés dans un `Wrap`.
  static const facturationPayerSearchCriterionWidth = 200.0;
  static const facturationPayerSearchResultsMinHeight = 200.0;
  // Visionneuse de document — pièce scellée, rapport, registre, ticket : plus
  // large que les modales de saisie — une page A4 portrait doit rester lisible
  // sans zoom sur tablette paysage (1280×800 dp de référence).
  static const documentViewerMaxWidth = 760.0;

  /// Sur grand écran, la visionneuse s'élargit avec la fenêtre (part
  /// [documentViewerWidthRatio]), jusqu'à [documentViewerWideMaxWidth] : une
  /// page A4 tenait à 760 dp sur un écran de 2 560.
  static const documentViewerWidthRatio = 0.6;
  static const documentViewerWideMaxWidth = 1100.0;
  // Hauteur du gabarit de page pendant la préparation du document :
  // proportion A4 approchée à la largeur de la visionneuse.
  static const documentViewerSkeletonHeight = 420.0;
  // Largeur min d'un champ de la recherche bi-mode (auto-fit 3→1 colonne).
  static const searchFieldMinWidth = 170.0;
  static const searchFieldMaxWidth = 360.0;
  static const searchFieldGap = 10.0;
  // Largeur max de la carte d'invitation « avant recherche » (centrée).
  static const searchInvitationMaxWidth = 620.0;
  static const detailTableMinWidth = 860.0;
  static const detailInfoItemWidth = 224.0;
  static const detailTableLabelColumnWidth = 72.0;

  // Eteelo FAB tokens
  static const fabHeight = 56.0;
  static const fabPaddingStart = 18.0;
  static const fabPaddingEnd = 22.0;
  static const fabIconSize = 22.0;
  static const fabLabelGap = 9.0;
  // Décalage du FAB par rapport au bord (endFloat = 16 par défaut).
  static const fabEdgeOffset = 28.0;
  // Hauteur à réserver sous le contenu d'une page qui porte un FAB flottant :
  // sinon le FAB survole les derniers dp du contenu — typiquement la barre de
  // pagination, posée à droite du pied de tableau, sous le FAB au pixel près.
  static const fabScrollClearance = fabEdgeOffset + fabHeight + spacingS;

  // Pagination tokens
  static const paginationButtonSize = 32.0;
  static const paginationIconSize = 16.0;
  static const paginationGap = 6.0;
  static const paginationButtonRadius = 8.0;
  static const paginationTapTarget = 44.0;
  static const paginationIndicatorHPadding = 10.0;

  /// Case d'un numéro de page ([EteeloPageNumbers]) : la partie visible, posée
  /// au centre d'une cible de [minTouchTarget].
  static const pageNumberBoxSize = 38.0;

  /// Bouton d'export PDF / Excel (`EteeloExportButton`) : hauteur à l'œil
  /// (la cible tactile reste de 48) et rayon.
  static const exportButtonHeight = 36.0;
  static const exportButtonRadius = 10.0;

  /// Le libellé d'un export qui change d'état glisse de 5 px (Finances ▸
  /// Tableau de bord M5).
  static const exportLabelSlide = 5.0;
  static const exportButtonSpinnerStroke = 2.0;

  /// Chevron qui plie ou déplie un cycle (tableau de bord des inscriptions).
  static const enrollmentCycleChevronSize = 20.0;

  /// Filet à la couleur du cycle sous son en-tête.
  static const enrollmentCycleRuleHeight = 1.5;

  /// Barre d'un niveau dans le bloc « Répartition par cycle et niveau ».
  static const enrollmentCycleBarHeight = 16.0;

  // Page background decorative tokens (halos + filigrane — partagé entre tous les modules)
  static const pageHaloBlueAlign = 0.72; // Alignment.x pour halo bleu
  static const pageHaloBlueAlignY = -1.16; // Alignment.y pour halo bleu
  static const pageHaloBlueRatio = 1100 / 460; // scaleX de l'ellipse
  static const pageHaloBlueOpacity = 0.08;

  static const pageHaloTerraAlign = -1.12; // Alignment.x pour halo terre-cuite
  static const pageHaloTerraAlignY = 1.24; // Alignment.y pour halo terre-cuite
  static const pageHaloTerraRatio = 900 / 520;
  static const pageHaloTerraOpacity = 0.07;

  static const pageHaloRadius = 0.9; // fraction du rayon du gradient radial

  // Filigrane Kuba
  static const kubaTileSize = 60.0;
  static const kubaOpacity = 0.07;

  // Finance detail elevation/responsive tokens
  static const financeDetailCardShadowBlur = 20.0;
  static const financeDetailCardShadowOffsetY = 10.0;
  static const detailCompactBreakpoint = AppBreakpoints.detailCompactMax;

  // Classes organisation responsive tokens
  static const classesOrganisationCompactFieldWidth = 260.0;
  static const classesOrganisationShadowBlur = 14.0;
  static const classesOrganisationShadowOffsetY = 8.0;
  static const classesDistributionResultModalMaxWidth = 460.0;
  static const classesReassignModalMaxWidth = 480.0;
  static const classesMemberTileMinWidth = 280.0;
  static const minTouchTarget = 48.0;

  /// Commande répétée ligne après ligne, à la souris : la hauteur d'un
  /// segment de bureau. Au doigt, [minTouchTarget] (`TapTargetHeight`).
  static const pointerControlHeight = 40.0;

  /// Sélecteur d'imprimante thermique du ticket provisoire. Étroit à dessein :
  /// il ne porte qu'un nom et une adresse MAC par ligne, et s'ouvre par-dessus
  /// la modale d'encaissement (440) — le déborder le ferait lire comme un
  /// nouvel écran plutôt que comme un choix.
  static const ticketPrinterPickerWidth = 360.0;

  /// Case du nombre d'exemplaires, entre (−) et (+) : assez large pour deux
  /// chiffres sans que les boutons ne bougent quand la valeur change.
  static const ticketCopiesValueWidth = 32.0;

  /// Finances ▸ Imprimante de tickets (v2) : le compteur, les petits tickets
  /// dessinés en face, et les messages.
  static const double ticketPrinterCopiesWidth = 56.0;
  static const double ticketPrinterPaperWidth = 28.0;
  static const double ticketPrinterPaperHeight = 40.0;
  static const double ticketPrinterPaperLine = 1.5;
  static const List<double> ticketPrinterPaperLines = [0.7, 1, 1, 0.5];
  static const double ticketPrinterPaperOff = 0.3;
  static const double ticketPrinterPaperDrop = 0.1;
  static const double ticketPrinterHeldOpacity = 0.55;
  static const double ticketPrinterNoticeBorder = 0.35;

  /// Icône d'une ligne de détail des modales Facturation — même chasse que les
  /// lignes clé/valeur au-dessus desquelles elle s'aligne.
  static const financeRowIconSize = 18.0;

  /// La flèche de retour de la fiche d'un élève (Résultats, vue focus) : le
  /// glyphe garde sa chasse, la cible fait [minTouchTarget].
  static const resultatsFocusBackIconSize = 18.0;

  // Popin "Rechercher un parent" (étape Tuteurs de l'inscription).
  static const guardianSearchModalMaxWidth = 560.0;

  /// Largeur d'un critère d'identité de la recherche de parent (Nom,
  /// Post-nom, Prénom), posés dans un `Wrap`.
  static const guardianSearchCriterionWidth = 200.0;
  static const guardianSearchResultsMinHeight = 200.0;

  // Connexion — panneau formulaire (spec §01).
  // Split : largeur = clamp(400, 38% conteneur, 460). Empilé : max 400.
  static const loginFormPanelMin = 400.0;
  static const loginFormPanelMax = 460.0;
  static const loginFormPanelRatio = 0.38;
  static const loginFormStackedMax = 400.0;

  // Onglet Discipline — carte de cas & frise de statut
  static const disciplinaryCardAccentWidth = 4.0;
  static const disciplinaryStepperDotSize = 22.0;
  static const disciplinaryStepperConnectorWidth = 18.0;
  static const disciplinaryStepperConnectorHeight = 2.0;
  static const disciplinaryStepperIconSize = 12.0;

  // Onglet Discipline — chips, pastilles & modale (carte + création)
  static const disciplinaryChipPaddingH = 10.0;
  static const disciplinaryChipPaddingV = 4.0;
  static const disciplinarySanctionChipPaddingV = 5.0;
  static const disciplinaryStatusPillPaddingH = 12.0;
  static const disciplinaryStatusPillPaddingV = 6.0;
  static const disciplinaryChipIconSize = 13.0;
  static const disciplinaryStatusPillIconSize = 15.0;
  static const disciplinaryCreateDialogMaxWidth = 500.0;
  static const disciplinaryCreateSubmitSpinnerSize = 18.0;
  // Tints alpha récurrents des chips/pastilles (fond + bordure).
  static const disciplinaryTintAlpha = 0.12;
  static const disciplinaryTintBorderAlpha = 0.25;
  static const disciplinarySanctionTintAlpha = 0.10;

  // Onglet Presence — synthese d'assiduite
  static const presenceMedallionSize = 30.0;
  static const presenceMedallionRadius = 9.0;
  static const presenceDistributionBarHeight = 8.0;
  static const presenceRowAccentBarWidth = 4.0;
  static const presenceRowAccentBarHeight = 30.0;
  static const presencePerfectMedallionSize = 64.0;
  static const presencePerfectIconSize = 30.0;

  // Enrollment stats dashboard tokens
  static const enrollmentStatsKpiCardHeight = 104.0;
  static const enrollmentStatsKpiCardMinWidth = 148.0;

  /// Plafond d'une carte KPI : sur 1 760 dp de page, trois cartes en
  /// prenaient ~575 chacune — un chiffre perdu dans un pavé vide. Au-delà,
  /// la bande s'arrête et laisse la place à droite.
  static const kpiCardMaxWidth = 420.0;
  static const enrollmentStatsChartSectionHeight = 220.0;

  /// Un graphique gagne en hauteur avec sa largeur (`ChartHeight`) : à hauteur
  /// fixe, 1 760 × 220 faisait une bande plate de 8 pour 1.
  static const chartHeightToWidthRatio = 0.22;
  static const chartMaxHeight = 360.0;
  static const enrollmentStatsChartRadius = 12.0;
  static const enrollmentStatsChartBorderRadius = 8.0;

  /// Liseré d'une barre mise en relief (`CycleBarChart.highlightBorderColor`).
  static const chartHighlightBorderWidth = 2.0;

  // Géométrie des barres verticales (CycleBarChart).
  //
  // La largeur d'une barre est une **part du pas**, pas une valeur absolue :
  // c'est le rapport largeur/pas qui fait qu'une série se lit comme un rythme
  // plutôt que comme une rangée de traits. La spec le fixe à 46/86 sur un
  // tracé de 480 (barres à x = 60/146/232/318/404).
  static const enrollmentStatsChartBarWidthRatio = 0.53;
  static const enrollmentStatsChartBarMinWidth = 6.0;
  static const enrollmentStatsChartBarMaxWidth = 46.0;

  /// Largeur réservée à l'axe des ordonnées, à défalquer du tracé pour
  /// calculer le pas.
  static const enrollmentStatsChartLeftAxisWidth = 36.0;

  /// Intervalles de grille — une ligne de plus que d'intervalles.
  static const enrollmentStatsChartGridDivisions = 4;

  /// Le rythme des inscriptions suit la spec : radius 6, 3 lignes de grille.
  static const enrollmentStatsChartPaceBorderRadius = 6.0;
  static const enrollmentStatsChartPaceGridDivisions = 2;

  /// Pastille d'icône en tête d'une carte de section (EteeloStatsCard),
  /// calquée sur celle d'EteeloKpiCard.
  static const statsCardIconBadgeRadius = 8.0;
  static const statsCardIconSize = 16.0;

  // Barres empilées + courbe sur une échelle de droite (StackedBarLineChart).
  // La largeur d'une barre reprend la part du pas de CycleBarChart ci-dessus.
  // Tableau de bord Inscriptions v2 — bandeau (spec §4.5 A).
  static const enrollmentBannerHeadcount = 66.0;
  static const enrollmentBannerHeadcountCompact = 52.0;
  static const enrollmentBannerUnit = 24.0;
  static const enrollmentBannerUnitCompact = 20.0;
  static const enrollmentBannerPercent = 22.0;
  static const enrollmentBannerGaugeLabel = 13.0;

  // Tableau de bord Inscriptions v2 · « À traiter » (spec §4.5 B).
  // ── Première inscription v2 ──
  static const feBannerTitle = 30.0;
  static const feBannerTitleCompact = 24.0;
  static const feBannerIcon = 48.0;
  static const feBannerGlyph = 22.0;
  static const feBannerIconRadius = 14.0;
  static const feAvatar = 36.0;
  static const feDimmed = 0.55;
  static const feColCheck = minTouchTarget;

  /// « Masquer les désactivés » (v2.2, R16) : la piste de l'interrupteur et
  /// son curseur (maquette).
  static const feToggleTrackWidth = 30.0;
  static const feToggleTrackHeight = 18.0;
  static const feToggleThumb = 14.0;

  /// « Afficher {n} par page » (v2.2, R17) : largeur du menu.
  static const fePageSizeMenu = 84.0;

  /// Carte téléphone : largeur gardée au dossier avant que ses gestes ne
  /// passent dessous.
  static const feCardDossierMin = 160.0;

  /// Première inscription v2 : carré visible d'une action de ligne
  /// (maquette), dans une cible tactile de 48 dp.
  static const feRowActionSquare = 36.0;

  /// La barre de sélection flotte au-dessus de la liste qui défile.
  static const feSelectionBarElevation = 6.0;
  static const feSelectionBarRadius = 12.0;

  /// Ce qu'un élément collé en haut laisse à la barre de sélection (sa
  /// marge, ses 64 dp sur une ligne, un écart).
  static const feSelectionBarClearance = 88.0;

  /// Liseré d'une ligne de tableau marquée (élève coché).
  static const tableRowAccentWidth = 3.0;

  /// Un matricule entier (« ETL-P5-00021 ») dans sa pastille.
  static const feColMatricule = 136.0;
  // Classe et Frais étroites, comme la maquette : leurs colonnes tiennent
  // dès un tableau de 1060 (recette 15/12).
  static const feColClassroom = 116.0;
  static const feColGuardian = 144.0;
  static const feColDossier = 156.0;

  /// Ce que la colonne Élève garde avant que Classe, Tuteur et Dossier ne
  /// s'élargissent, et la croissance maximale de chacune (recette 15/12 :
  /// la place se répartit au lieu de rester au seul nom).
  static const feColStudentIdeal = 340.0;
  static const feColGrowMax = 160.0;

  /// Trois cibles de 48 (carrés de 36 accolés) et la marge de la cellule ;
  /// v2.2 (Q17) : la corbeille et « Reprendre » d'un brouillon y tiennent.
  static const feColActions = 192.0;

  /// Resserré et sans brouillon : les trois boutons seuls, le nom et la date
  /// de naissance gardent leur ligne (maquette 800).
  static const feColActionsCompact = 160.0;
  static const feTableMinWidth = 720.0;
  static const feTableCompactMinWidth = 520.0;

  // ── Liste de filtres verticale (FilterListNav, Première inscription v2) ──
  /// Voile clair d'un bouton secondaire sur bandeau kuba.
  static const kubaBannerActionVeil = 0.08;

  /// Encre d'un bouton de bandeau grisé.
  static const kubaBannerActionDisabled = 0.45;
  static const kubaBannerActionIcon = 18.0;

  static const filterNavWidth = 264.0;
  static const filterNavRowMin = minTouchTarget;
  static const filterNavIcon = 32.0;
  static const filterNavGlyph = 16.0;
  static const filterNavAccent = 3.0;
  static const filterNavRowRadius = 12.0;
  static const filterNavSubIndent = 44.0;
  static const filterNavCountMin = 30.0;
  static const filterNavCountPadV = 2.0;
  static const filterNavPastilleAlpha = 0.12;
  static const filterNavCountAlpha = 0.1;
  static const insTdbPointMinWidth = 340.0;
  static const insTdbPointIcon = 40.0;
  static const insTdbPointGlyph = 20.0;
  static const insTdbPointAccent = 3.0;
  static const insTdbPointText = 13.0;
  static const insTdbGapMinWidth = 220.0;
  static const insTdbGapIcon = 36.0;
  static const insTdbGapCount = 18.0;
  static const insTdbGapBar = 4.0;
  static const insTdbFoldBorderAlpha = 0.45;
  static const insTdbFoldDash = 4.0;
  static const insTdbPulseSpread = 6.0;
  static const insTdbPulseAlpha = 0.35;

  // Tableau de bord Inscriptions v2 · effectif par classe (spec §4.5 C).
  static const insTdbColLabelMin = 180.0;
  static const insTdbColMirror = 300.0;
  static const insTdbColNumber = 84.0;
  static const insTdbColMirrorCompact = 96.0;
  static const insTdbColNumberCompact = 44.0;

  /// Colonnes étroites : la part de la pyramide dès qu'elle a cette place.
  static const insTdbMirrorSpreadShare = 0.68;
  static const insTdbMirrorSpreadMin = 200.0;
  static const insTdbCycleRowMin = 58.0;
  static const insTdbChevronBox = 26.0;
  static const insTdbCycleLabel = 16.0;
  static const insTdbCycleTotal = 18.0;
  static const insTdbCellNumber = 15.0;

  // Tableau de bord Inscriptions v2 · rythme (spec §4.5 D).
  static const insTdbSegmentShadowBlur = 4.0;
  static const insTdbRhythmSide = 300.0;
  static const insTdbRhythmHeadMin = 200.0;
  static const insTdbRhythmPastAlpha = 0.78;

  // Tableau de bord Inscriptions v2 · liste nominative (spec §4.5 E).
  static const insTdbFilterMin = 150.0;
  static const insTdbColEye = 64.0;

  // Tableau de bord Inscriptions v2 · réinscription (spec §4.5 F).
  static const insTdbReRing = 104.0;
  static const insTdbReRingStroke = 12.0;
  static const insTdbReRingLabel = 26.0;
  static const insTdbReBar = 10.0;
  static const insTdbReMarker = 18.0;
  static const insTdbReSituationLabel = 170.0;
  static const insTdbReClassLabel = 230.0;
  static const insTdbReClassDetail = 150.0;

  /// Panneaux fantômes du premier chargement : « À traiter », puis
  /// l'effectif par classe et le rythme.
  static const insTdbGhostShort = 90.0;
  static const insTdbGhostTall = 420.0;
  static const insTdbRhythmChartHeight = 280.0;
  static const insTdbRhythmChartHeightCompact = 220.0;
  static const insTdbFigureValue = 24.0;
  static const insTdbLegendLine = 14.0;
  static const insTdbLegendStroke = 2.0;
  static const enrollmentBannerGauge = 5.0;
  static const enrollmentBannerGaugeTileMax = 210.0;
  static const enrollmentBannerSkeleton = 300.0;
  static const enrollmentBannerOvertitleSpacing = 1.6;

  static const stackedChartMinHeight = 200.0;
  static const stackedChartLineWidth = 2.0;
  static const stackedChartPointRadius = 3.5;
  static const stackedChartPointStroke = 1.5;
  static const stackedChartLabelGap = 4.0;
  static const stackedChartAxisGap = 8.0;
  static const stackedChartAccentHeight = 3.0;
  static const stackedChartTooltipMaxWidth = 220.0;
  static const stackedChartHoverAlpha = 0.35;
  static const stackedChartAreaAlpha = 0.16;
  static const stackedChartFirstLineLabelAlpha = 0.7;

  // Barre en miroir filles | garçons (MirrorBar).
  static const mirrorBarHeight = 18.0;
  static const mirrorBarRadius = 6.0;
  static const mirrorBarLabelGap = 6.0;
  static const mirrorBarCompactHalfWidth = 12.0;
  static const mirrorBarFadeAlpha = 0.55;
  static const mirrorBarAxisGap = 2.0;
  static const mirrorBarAxisRadius = 2.0;

  static const enrollmentStatsChartBottomTitleHeight = 28.0;
  static const enrollmentStatsChartVerticalLabelMaxExtent = 84.0;
  static const enrollmentStatsPeriodFilterHeight = 38.0;
  static const enrollmentStatsDonutCenterRadius = 48.0;
  static const enrollmentStatsDonutLegendRowHeight = 42.0;
  static const enrollmentStatsLevelDonutMinHeight = 300.0;
  static const enrollmentStatsDonutMaxHeight = 360.0;
  static const enrollmentStatsHeaderTitleFontSize = 20.0;

  // Tableau de bord des inscriptions — pavés pleins et cartes teintées
  // (spec couleurs §03 et §04). 1 px CSS = 1 dp.
  static const insPaveRadius = 16.0;
  static const insPavePaddingH = 20.0;
  static const insPavePaddingTop = 18.0;
  static const insPavePaddingBottom = 16.0;
  static const insPaveHaloSize = 170.0;
  static const insPaveHaloTop = -70.0;
  static const insPaveHaloRight = -50.0;
  static const insPaveMedallionSize = 26.0;
  static const insPaveMedallionRadius = 8.0;
  static const insPaveMedallionIconSize = 15.0;
  static const insPaveHeaderGap = 9.0;
  static const insPaveLabelLetterSpacing = 0.66; // ~.06em sur 11 sp
  static const insPaveLabelFontSize = 11.0;
  static const insPaveValueFontSize = 34.0;
  static const insPaveSublineFontSize = 12.0;
  static const insPaveShadowBlur = 26.0;
  static const insPaveShadowOffsetY = 10.0;

  /// Plancher de hauteur d'un pavé plein. Plus haut que celui d'une carte
  /// claire : la valeur y est en 34 sp au lieu de 24, et le libellé passe
  /// au-dessus d'elle au lieu d'en dessous.
  static const insPaveMinHeight = 140.0;

  /// Médaillon d'en-tête d'une carte de section **teintée** — plus grand que
  /// la pastille de 16 dp des cartes blanches ([statsCardIconSize]), qu'il ne
  /// remplace pas : les deux coexistent selon que la carte porte un ton.
  static const insSectionRadius = 16.0;
  static const insSectionMedallionSize = 34.0;
  static const insSectionMedallionRadius = 11.0;
  static const insSectionMedallionIconSize = 18.0;
  static const insSectionFiletHeight = 1.0;
  static const insSectionFiletFadeStop = 0.62;

  /// Rayon du cadre d'une table **teintée** (spec Première inscription §04).
  /// Une table non teintée n'a pas de cadre, donc pas de rayon : c'est le
  /// bandeau d'en-tête coloré qui rend l'arrondi nécessaire.
  static const listeTableRadius = 10.0;

  /// Rayon de la barre de résultats — la surface qui **nomme l'état** de la
  /// recherche, et la seule teintée en permanence quel que soit cet état.
  static const listeBarRadius = 14.0;

  /// Filet d'or en tête du bandeau d'effectif — la seule surface dégradée de
  /// l'écran. Il s'efface au même arrêt que le filet de section.
  static const insBannerFiletHeight = 3.0;

  // Enrollment results bar tokens
  static const enrollmentResultsBarGap = 10.0;
  static const enrollmentResultsFilterChipHPadding = 10.0;

  // Recouvrement — pastilles du sélecteur de frais (spec §2). La pastille fait
  // 38 dp ; la rangée qui la porte atteint les 44 dp de cible tactile avec son
  // interligne.
  static const recouvrementFeeChipHeight = 38.0;
  static const recouvrementFeeChipRadius = 999.0;
  static const recouvrementFeeChipIconSize = 15.0;
  static const recouvrementScopeFieldWidth = 230.0;
  // Recouvrement v2 (maquette vivante `RecFraisBar`) : le champ des frais en
  // résumé fait au moins 50 dp ; le périmètre / la classe à côté, 250 dp ; la
  // barre arrondie à 18.
  static const recouvrementFeeFieldMinHeight = 50.0;
  static const recouvrementScopeSelectWidth = 250.0;
  static const recouvrementPerimeterBarRadius = 18.0;
  static const recouvrementPerimeterBadge = 28.0;
  // Segments de la situation recherchée : 48 dp de cible (spec v2, §4.6 B).
  static const recouvrementSegmentHeight = minTouchTarget;
  // Barres du taux par frais (spec §4) : hauteur 20, radius 5.
  static const recouvrementRateBarHeight = 20.0;
  static const recouvrementRateBarRadius = 5.0;

  // « Où en est chaque niveau » : barre tricolore d'un cycle (10) et, plus
  // fine, de ses niveaux (6). Un liseré de 2 sépare les parts, pour qu'elles se
  // distinguent aussi sans la couleur.
  static const recouvrementTriBarHeight = 10.0;
  static const recouvrementTriBarDenseHeight = 6.0;
  static const recouvrementTriBarRadius = 5.0;
  static const recouvrementTriBarGap = 2.0;
  static const recouvrementCountDot = 8.0;
  static const recouvrementChevronSize = 20.0;
  // Les niveaux se décalent du chevron de leur cycle et de son interligne :
  // leurs noms s'alignent sur celui du cycle.
  static const recouvrementLevelIndent = 24.0;
  static const recouvrementViewButtonSize = 36.0;
  static const recouvrementViewIconSize = 18.0;

  // Simulation de renvoi (spec §6).
  static const recouvrementCriterionFieldWidth = 260.0;
  static const recouvrementThresholdFieldWidth = 190.0;
  static const recouvrementWarningMaxWidth = 300.0;
  static const recouvrementKeptBarHeight = 8.0;

  // Lectures & alertes (spec §8) : médaillon 34, cartes 260 → 380.
  static const recouvrementInsightMedallion = 34.0;
  static const recouvrementInsightMinWidth = 260.0;
  static const recouvrementInsightMaxWidth = 380.0;

  // Aperçu nominatif d'un groupe visé (spec §7).
  static const recouvrementCallListMaxWidth = 720.0;
  static const recouvrementCallListSpinner = 16.0;

  // Aperçu nominatif d'un élève — la fiche qui désagrège ses frais.
  static const recouvrementStudentSheetMaxWidth = 560.0;
  static const recouvrementStudentSheetMinPinned = 300.0;
  static const recouvrementFeeLineBarHeight = 7.0;

  static const enrollmentResultsFilterChipVPadding = 4.0;
  static const enrollmentResultsFilterChipIconSize = 13.0;
  static const enrollmentResultsFilterChipCloseIconSize = 12.0;
  static const enrollmentResultsSortSelectWidth = 168.0;
  static const enrollmentResultsViewToggleHeight = 38.0;
  static const enrollmentResultsViewToggleItemHeight = 30.0;

  // Grid + result card tokens
  // Largeur mini d'une carte (équivaut au `min` de `minmax(300, 1fr)`) : les
  // colonnes sont calculées pour ne jamais descendre sous cette largeur.
  static const gridMinItemWidth = 300.0;
  // Largeur mini d'un champ de filtre (équivaut au `min` de `minmax(190, 1fr)`).
  static const filterGridMinItemWidth = 190.0;
  static const resultCardAccentWidth = 5.0;
  static const resultCardBodyPaddingH = 18.0;
  static const resultCardBodyPaddingV = 16.0;
  static const resultCardHoverTranslateY = -2.0;
  static const chipPaddingH = 10.0;
  static const chipPaddingV = 4.0;
  static const chipIconSize = 12.0;

  /// Picto d'état de synchro d'une ligne de listing (SyncStateIcon) : assez
  /// grand pour rester lisible sans libellé, assez discret pour ne pas
  /// concurrencer la pastille de statut métier voisine.
  static const syncStateIconSize = 16.0;

  // Finance stats dashboard tokens
  static const financeStatsHeaderTitleFontSize = 20.0;
  static const financeStatsFeeTypeProgressHeight = 8.0;

  // Disciplines — tableau de bord des presences (attendance overview)
  static const kpiCardHeightWithSubline = 128.0;

  /// Hauteur ajoutée par chaque valeur au-delà de la première, sur une carte KPI
  /// qui empile plusieurs devises. Deux montants ne se somment pas : ils
  /// s'écrivent l'un sous l'autre, et la carte grandit d'autant.
  static const kpiCardExtraValueHeight = 22.0;
  static const attendanceOverviewTrendMinRate = 70.0;
  static const attendanceOverviewTrendMaxRate = 100.0;
  static const attendanceOverviewTargetRate = 95.0;
  static const attendanceOverviewDonutCenterRadius = 46.0;
  static const attendanceOverviewDonutRingThickness = 28.0;
  static const attendanceOverviewSplitBarHeight = 16.0;
  static const attendanceOverviewClassSplitBarHeight = 9.0;
  static const attendanceOverviewTopBarHeight = 8.0;
  static const attendanceOverviewRankBadgeSize = 24.0;
  // Seuil d'alerte : un taux d'absence non justifiee >= 4 % passe en rouge gras.
  static const attendanceOverviewUnjustifiedAlertThreshold = 4.0;

  // Coquille fiche élève (Liste disciplines ▸ détail) — DossierTabs & panneau
  static const dossierTabsPadding = 6.0;
  static const dossierTabRadius = 13.0;
  static const dossierTabMinHeight = 44.0;
  static const dossierMedallionSize = 40.0;
  static const dossierMedallionRadius = 12.0;
  static const dossierBadgeMinSize = 19.0;
  // Hauteur du dégradé soft → surface du panneau d'onglet.
  static const dossierPanelTintHeight = 260.0;

  // Boutique — sélecteur de niveau d'une ligne de panier walk-in. Il partage
  // la rangée avec la puce bénéficiaire et le compteur : assez large pour un
  // libellé de niveau, assez court pour que la rangée ne se replie pas.

  // ── Tableau de bord Inscriptions (refonte) ───────────────────────────────
  // « 1 px CSS = 1 dp Flutter » : les valeurs ci-dessous reprennent la spec du
  // design system telle quelle. Préfixées `enrollmentDashboard` pour ne pas se
  // confondre avec les tokens `enrollmentStats` de l'écran précédent, qui
  // vivent encore le temps de la migration.

  /// Bandeau d'effectif — le seul repère qui subsiste à l'état vide.
  static const enrollmentDashboardBannerPaddingV = 22.0;
  static const enrollmentDashboardBannerPaddingH = 26.0;
  static const enrollmentDashboardBannerGap = 18.0;

  /// Le total en 64 dp : le seul chiffre de l'écran à cette taille. Il répond à
  /// « combien », la première des trois lectures.
  static const enrollmentDashboardHeadcountFontSize = 64.0;
  static const enrollmentDashboardBannerIconSize = 15.0;

  /// Interlettrage du sur-titre en majuscules. La spec l'exprime en `.09em` sur
  /// un label-small (11 dp) — soit ~1 dp, la valeur portée ici puisque Flutter
  /// compte l'interlettrage en dp et non en cadratins.
  static const enrollmentDashboardOvertitleLetterSpacing = 1.0;

  /// Onglets de fenêtre. 44 dp est une **cible tactile**, pas une hauteur
  /// décorative : « le choix de la période est l'action la plus fréquente de
  /// l'écran, il ne doit jamais être confondu avec un filtre secondaire ».
  static const enrollmentDashboardTabMinHeight = 44.0;

  /// Trait de l'indicateur qui remplace l'icône d'un bouton d'export pendant
  /// que le serveur compose — fin, pour tenir dans la case d'une icône de
  /// 16 dp.
  static const enrollmentDashboardExportSpinnerStroke = 2.0;
  static const enrollmentDashboardTabsPadding = 6.0;
  static const enrollmentDashboardTabsRadius = 14.0;
  static const enrollmentDashboardTabRadius = 10.0;
  static const enrollmentDashboardTabIconSize = 16.0;
  static const enrollmentDashboardTabGap = 8.0;
  static const enrollmentDashboardTabPaddingH = 18.0;

  /// Champs Du/Au de la fenêtre personnalisée.
  static const enrollmentDashboardDateFieldWidth = 150.0;

  /// Champs Du/Au de la période précise des tableaux de bord
  /// (`DashboardRangeFields`) — la même largeur que ceux des inscriptions,
  /// dont ils reprennent le filtre.
  static const dashboardDateFieldWidth = enrollmentDashboardDateFieldWidth;

  /// Barres. Le rayon 999 fait la pilule quelle que soit la hauteur.
  static const enrollmentDashboardSplitBarHeight = 16.0;
  static const enrollmentDashboardRowBarHeight = 9.0;
  static const enrollmentDashboardRowLabelWidth = 132.0;

  /// Pastille d'une liste (`EteeloTonePill`) : arrondi plein, icône.
  static const tonePillRadius = 999.0;
  static const tonePillIconSize = 13.0;

  static const enrollmentDashboardPillRadius = 999.0;

  /// Rythme : barres à coins doux.
  static const enrollmentDashboardPaceBarRadius = 6.0;

  /// Plancher du domaine haut du graphique de rythme.
  ///
  /// Le défaut du socle est 10 — invisible en finance (montants en centimes),
  /// dévastateur ici : une école qui inscrit 1 à 3 élèves par jour verrait
  /// toutes ses barres écrasées contre l'axe, tous les jours. À 4, une journée
  /// à 1 inscription occupe encore le quart de la hauteur.
  static const enrollmentDashboardPaceMinTop = 4.0;

  /// Avatar d'une ligne de la liste nominative des inscrits.
  static const enrollmentDashboardDayAvatarSize = 30.0;
  static const enrollmentDashboardTypePillIconSize = 13.0;

  /// Liste nominative du tableau de bord des inscriptions : colonnes et
  /// largeur sous laquelle le tableau défile de côté.
  static const enrollmentDirColClass = 140.0;
  static const enrollmentDirColType = 150.0;
  static const enrollmentDirColGuardian = 190.0;
  static const enrollmentDirColDossier = 150.0;
  static const enrollmentDirMinWidth = 860.0;

  /// Lectures & alertes : cartes qui s'enroulent, jamais rendues « pour remplir
  /// la ligne » — chacune a sa condition.
  /// Drapeau d'un pays du champ téléphone (image, rendu identique partout).
  static const phoneFlagWidth = 22.0;
  static const phoneFlagHeight = 15.0;

  /// Inscriptions v1 : largeur d'un filtre de la liste nominative et du
  /// filtre « Arriérés » de la Réinscription, chiffre du suivi de
  /// réinscription, épaisseur de sa barre de taux.
  static const enrollmentDirectoryFilterWidth = 200.0;
  static const enrollmentArrearsFilterWidth = 260.0;
  static const enrollmentReenrollmentFigureMinWidth = 180.0;
  static const enrollmentReenrollmentRateBarHeight = 8.0;

  static const enrollmentDashboardInsightMinWidth = 250.0;

  static const enrollmentDashboardInsightBadgeSize = 28.0;

  // ── Dépenses (spec « Dépenses ▸ Frais de fonctionnement ») ────────────────

  /// Écart entre une icône (ou un libellé) et son voisin sur une même ligne.
  static const expenseInlineGap = 6.0;

  /// Rayon des médaillons de 34 dp, des notes et des encarts d'alerte.
  static const expenseIconBoxRadius = 10.0;

  /// Rayon des encarts de lecture et du bandeau de montant de la fiche.
  static const expenseInsetRadius = 12.0;

  /// Icône d'un médaillon de 34 dp (en-tête de section, encart de lecture).
  static const expenseMedallionIconSize = 18.0;

  /// Filet d'accent à gauche d'un encart de lecture.
  static const expenseAccentBorderWidth = 3.0;

  /// Respiration verticale d'une note et d'une ligne de référence de la fiche.
  static const expenseNotePaddingV = 10.0;

  /// Largeur minimale d'un libellé de barre de l'évolution des dépenses :
  /// en deçà, un libellé sur deux (ou plus) est tu.
  static const expenseChartLabelMinWidth = 22.0;

  /// Largeur maximale de la légende de l'anneau de répartition.
  static const expenseBreakdownLegendMaxWidth = 280.0;

  /// Pastille de légende de la répartition.
  static const expenseLegendDotSize = 10.0;
  static const expenseLegendDotRadius = 3.0;

  /// Médaillon d'un type : 26 dp en fiche et en puce, 22 dp dans une ligne.
  static const expenseTypeTagSize = 26.0;
  static const expenseTypeTagSizeSmall = 22.0;
  static const expenseTypeTagRadius = 7.0;
  static const expenseTypeTagIconSize = 14.0;
  static const expenseTypeTagIconSizeSmall = 12.0;

  /// Puce de filtre par type : 34 dp de haut, cible portée à 44 par la marge.
  static const expenseChipHeight = 34.0;
  static const expenseChipRadius = 999.0;
  static const expenseChipIconSize = 14.0;

  /// Pas à pas de période : flèches 36 × 36, libellé à largeur fixe pour que
  /// les flèches ne bougent pas d'un pas à l'autre.
  static const expensePeriodArrowSize = 36.0;
  static const expensePeriodArrowRadius = 10.0;
  static const expensePeriodArrowIconSize = 17.0;
  static const expensePeriodLabelWidth = 188.0;

  /// Boutons d'action d'une ligne du registre (bascule, duplication).
  static const expenseRowActionSize = 34.0;
  static const expenseRowActionRadius = 9.0;
  static const expenseRowActionIconSize = 15.0;

  /// Sous cette largeur, une ligne du registre passe sur deux rangées.
  static const expenseRowWideMinWidth = 820.0;

  /// Pastille de statut.
  static const expenseStatusIconSize = 14.0;
  static const expenseStatusIconSizeSmall = 12.0;

  /// Modales : formulaire 600, fiche 560.
  static const expenseFormDialogMaxWidth = 600.0;
  static const expenseDetailDialogMaxWidth = 560.0;

  /// Sur grand écran, la fiche s'élargit pour porter le fil en colonne, à
  /// côté des faits (cf. `AppBreakpoints.expenseDetailTwoColMin`).
  static const expenseDetailDialogWideMaxWidth = 960.0;
  static const expenseDetailThreadColumnWidth = 340.0;
  static const expenseDetailLabelWidth = 150.0;

  /// Chaîne de validation : trois jalons accolés en tête de fiche.
  static const expenseChainPaddingV = 11.0;
  static const expenseChainPaddingH = 14.0;
  static const expenseChainIconSize = 15.0;

  /// Le jalon hors d'atteinte — « ne sera pas payée » — reste lisible mais
  /// visiblement éteint.
  static const expenseChainDimmedOpacity = 0.5;

  /// Panneau de refus : un motif tout prêt reste sur une ligne.
  static const expenseRefusalChipMaxWidth = 260.0;

  /// Fil de la demande : vignette d'acte et bulle de message.
  static const expenseThreadMedallionSize = 30.0;
  static const expenseThreadMedallionRadius = 9.0;
  static const expenseThreadMedallionIconSize = 15.0;
  static const expenseThreadBubbleRadius = 11.0;
  static const expenseThreadBubblePaddingH = 13.0;

  /// Tableau de bord : hauteur du graphique d'évolution et de l'anneau.
  static const expenseChartHeight = 190.0;
  static const expenseDonutHeight = 200.0;
  static const expenseInsightMinWidth = 260.0;
  static const expenseInsightMedallionSize = 34.0;

  /// Tableau de bord : répartition et top 5 côte à côte au-delà de cette
  /// largeur, empilés en dessous.
  static const expenseDashboardTwoColumnsMinWidth = 800.0;

  /// Formulaire : largeurs des champs d'une même rangée, qui passent en pile
  /// quand la modale se resserre.
  static const expenseFormTypeMinWidth = 240.0;
  static const expenseFormTypeMaxWidth = 360.0;
  static const expenseFormDateMinWidth = 180.0;
  static const expenseFormDateMaxWidth = 200.0;
  static const expenseFormAmountMaxWidth = 240.0;
  static const expenseFormFundingMinWidth = 200.0;
  static const expenseFormFundingMaxWidth = 280.0;
  // La déclaration (v3) : la vignette de la photo du bon — assez haute pour
  // reconnaître le bon, assez basse pour laisser le formulaire lisible sur
  // téléphone.
  static const expenseVoucherThumbHeight = 120.0;
  // La photo du bon dans la fiche : le bon se lit sans zoom sur tablette.
  static const expenseVoucherDetailHeight = 360.0;
  // La vignette d'une ligne « À viser » : une cible de 48 dp et plus.
  static const expenseVoucherQueueThumb = 56.0;

  // ── Ressources humaines — fichier du personnel ──
  /// Champ de recherche : il prend la place qui reste, jamais moins.
  static const searchToolbarMinWidth = 280.0;
  static const searchToolbarMaxWidth = 460.0;
  static const staffCategoryWidth = 220.0;

  /// Largeur plancher d'une carte d'agent dans la grille.
  static const staffCardMinWidth = 290.0;

  /// Hauteur d'une puce de filtre (zone de tap étendue à 44 par le padding).
  static const filterChipHeight = 40.0;

  /// Hauteur plancher d'une ligne du tableau.
  static const staffTableRowMinHeight = 60.0;

  /// Largeur plafond du formulaire de la page agent : au-delà, les lignes de
  /// champs s'étirent sans rien apporter.
  static const staffAgentBodyMaxWidth = 1000.0;

  /// Les pièces de la page agent (maquette v2).
  static const staffAgentAvatar = 56.0;
  static const staffAgentAvatarCompact = 44.0;
  static const staffStepDot = 34.0;
  static const staffStepCheckSize = 18.0;
  static const staffStepLinkMin = 24.0;
  static const staffBlockIcon = 40.0;
  static const staffBlockStripe = 4.0;
  static const staffBlockPadding = 22.0;
  static const staffRowIcon = 46.0;
  static const staffRise = 12.0;

  /// Largeur minimale d'un champ dans une grille ; elle suit la taille du
  /// texte.
  static const staffFieldMinWidth = 200.0;

  /// Le cadre de numérisation : une feuille A4 en portrait.
  static const staffScanAspect = 210 / 297;
  static const staffScanMaxWidth = 460.0;

  /// Largeur minimale d'une tuile de statut dans le choix du contrat : sous
  /// trois fois cette largeur, les tuiles s'empilent sur toute la largeur.
  static const staffContractTileWidth = 240.0;

  /// Filet d'une tuile de statut : plus épais que le filet courant, pour que
  /// la tuile choisie se lise sans compter sur la couleur seule.
  static const staffContractTileBorderWidth = 1.5;
  static const staffContractTileIconSize = 18.0;
  static const staffContractTileIconBox = 32.0;

  // ── Ressources humaines — pointage du personnel (spec B, redlines) ──
  /// Largeur plancher d'une carte de la grille : autant de colonnes que
  /// possible, pour des cartes d'environ 220 à 262 dp, entièrement tactiles.
  static const presenceMarkCardMinWidth = 220.0;

  // Saisie de notes, mode Focus : la carte d'un élève, puis côte à côte en
  // paysage (note et navigation | pavé).
  static const saisieFocusCardMaxWidth = 560.0;
  static const saisieFocusSideBySideMaxWidth = 880.0;
  static const presenceMarkAvatarSize = 44.0;

  static const presenceMarkMedallionSize = 46.0;
  static const presenceMarkMedallionIconSize = 24.0;

  /// Bouton d'icône d'un pied de carte (effacer, réessayer).
  static const presenceMarkIconButtonSize = 36.0;

  /// Cible tactile standard du module : puces, flèches, segments. La spec
  /// disait 44 ; la règle maison est 48.
  static const presenceMarkTapTarget = minTouchTarget;

  // ── Graphique de présence bichrome (RH · Présences, spec §3) ──
  /// Hauteur totale : taux, barre pleine hauteur, étiquette d'axe.
  static const presenceRateBarsHeight = 210.0;
  static const presenceRateBarValueHeight = 18.0;
  static const presenceRateBarAxisHeight = 18.0;

  /// Largeur d'une barre : les deux tiers du pas, bornée.
  static const presenceRateBarWidthShare = 0.66;
  static const presenceRateBarMin = 8.0;
  static const presenceRateBarMax = 46.0;

  /// Le pas minimal d'une barre : en deçà (un mois sur téléphone), le
  /// graphique défile au lieu de serrer ses barres. Barre de 24 dp, taux
  /// lisible avec son « % ».
  static const presenceRateBarMinStep = 36.0;

  /// Sous cette largeur, le taux s'écrit sans « % » (la légende le dit).
  static const presenceRateBarNarrowWidth = 22.0;

  /// Le taux d'absence ne s'écrit dans le rouge qu'à partir de cette hauteur.
  static const presenceRateBarAbsentLabelMinHeight = 14.0;

  /// Écart minimal entre deux étiquettes d'axe voisines.
  static const presenceRateBarLabelSpacing = 40.0;
  static const presenceRateBarRadius = 4.0;
  static const presenceRateLegendSwatch = 12.0;

  /// La mini-barre de taux d'une ligne d'agent.
  static const presenceRateMeterWidth = 40.0;
  static const presenceRateMeterHeight = 6.0;

  // ── Fiche individuelle : profils (spec §10–12) ──
  static const presenceShareBarHeight = 6.0;
  static const presenceShareBarWidth = 120.0;
  static const presenceProfileBadgeIcon = 14.0;
  static const presenceProfileBadgeIconLarge = 18.0;

  /// Le liseré d'une ligne ou d'une carte de profil, et l'anneau d'avatar.
  static const presenceProfileAccentWidth = 4.0;
  static const presenceProfileHeaderAccentWidth = 5.0;
  static const presenceProfileRingWidth = 2.0;
  static const presenceProfileHeaderRingWidth = 3.0;

  /// Le médaillon d'icône d'une tête de fiche (dépense, rapport validé).
  static const medallionSize = 44.0;
  static const medallionIconSize = 22.0;

  static const presenceMarkRingSize = 64.0;
  static const presenceMarkRingStroke = 7.0;
  static const presenceMarkBorderWidth = 2.0;

  /// La vue liste : largeur plancher avant défilement, et ses colonnes. Sous
  /// ~880, le nom de l'élève n'avait plus qu'une centaine de dp (« KABONGO
  /// MUTOMBO » coupé) ; le pointage, avec sa colonne des heures, garde 960.
  static const presenceMarkListMinWidth = 880.0;
  static const presenceMarkListWithHoursMinWidth = 960.0;
  static const presenceMarkColStatus = 262.0;
  static const presenceMarkColTimes = 168.0;

  /// Pas à pas des heures du pointage : « − » et « + » à 48 dp de cible,
  /// autour de « 10 h 30 ». À 96, le « + » débordait sur la colonne retard,
  /// et la part débordée ne recevait plus les appuis.
  static const presenceMarkColHours = 160.0;

  /// La colonne du bouton de ligne : la cible de 48 dp du bouton y tient
  /// entière (à 40, ses bords ne recevaient plus les appuis).
  static const presenceMarkColAction = minTouchTarget;

  /// Les modales du pointage.
  static const formDialogMaxWidth = 480.0;
  static const formDialogMaxHeight = 640.0;

  /// La largeur qu'une action d'une modale carte réclame côte à côte : en
  /// dessous (deux actions sous 420 dp, trois sous 630), elles s'empilent,
  /// l'action principale en tête.
  static const dialogActionMinWidth = 210.0;

  /// Carte d'étape de l'assistant d'inscription : large, bornée sur très
  /// grand écran ; la barre d'étapes et le pied s'alignent sur elle.
  static const enrollmentStepCardMaxWidth = 1100.0;

  /// Sur un grand écran, une modale de saisie grandit avec la fenêtre (part
  /// [formDialogHeightRatio]) jusqu'à [formDialogTallMaxHeight] : un long
  /// formulaire défilait dans 640 dp sur un écran de 1 440 de haut.
  static const formDialogHeightRatio = 0.8;
  static const formDialogTallMaxHeight = 900.0;

  /// Fiche mensuelle : sélecteur d'agent et calendrier.
  static const presenceMarkPickerWidth = 340.0;
  static const presenceMarkPickerMaxHeight = 360.0;
  static const presenceMarkCalendarCellHeight = 56.0;

  /// Le récapitulatif : ses colonnes.
  static const staffAttendanceRecapColContract = 112.0;
  static const staffAttendanceRecapColSync = 104.0;
  static const staffAttendanceRecapMinWidth = 820.0;

  /// Opacité de la grille d'un jour validé : lisible, visiblement figée.
  static const presenceMarkFrozenOpacity = 0.78;

  /// Au-delà, les quatre indicateurs de la fiche tiennent sur une ligne.
  static const presenceMarkKpiWideBreakpoint = 720.0;

  /// Opacité d'un jour à venir dans le calendrier de la fiche mensuelle.
  static const presenceMarkUpcomingOpacity = 0.4;

  // ── Présences des élèves (appel par classe) ──
  /// Le sélecteur de classe : une modale plus large que les modales de saisie,
  /// pour tenir les classes d'un niveau sur une ligne.
  static const classPickerDialogMaxWidth = 620.0;
  static const classPickerClassHeight = 48.0;
  static const classPickerClassMinWidth = 120.0;

  /// Le bouton de classe de l'en-tête et son médaillon.
  static const classPickerButtonHeight = 52.0;
  static const classPickerMedallionSize = 38.0;

  /// Le tableau du récapitulatif de l'appel : colonnes fixes, défilement
  /// horizontal sous sa largeur plancher.
  static const classRecapMinWidth = 760.0;
  static const classRecapColPresences = 150.0;
  static const classRecapColRate = 76.0;
  static const classRecapColLates = 104.0;
  static const classRecapColAbsences = 96.0;
  static const classRecapColSync = 120.0;
  static const classRecapRateBarWidth = 90.0;
  static const classRecapWatchDot = 8.0;

  // ── RH ▸ Paie ─────────────────────────────────────────────────────────────
  // Le livre défile de côté sous sa largeur plancher — 208 d'agent, les
  // montants, 120 de versement au moins, l'œil et le crayon, 16 de marges ;
  // les colonnes de montant sont alignées à droite, en chiffres tabulaires.
  // Sous 1 112 dp : la place qu'un poste de 1 440 laisse au livre, barre
  // latérale dépliée (à 1 124, l'œil de fin de ligne y passait hors champ).
  static const payrollLedgerMinWidth = 1096.0;
  static const payrollDeductionTableMinWidth = 560.0;
  static const payrollDeductionColCode = 104.0;
  static const payrollDeductionColCurrency = 72.0;
  static const payrollDeductionColDefault = 120.0;
  static const payrollVarsAmountField = 140.0;
  static const payrollColAgent = 208.0;
  static const payrollColAmount = 100.0;

  /// La dernière colonne du livre : l'œil qui ouvre la fiche, et le crayon
  /// des éléments variables en brouillon.
  static const payrollColOpen = minTouchTarget * 2;

  /// Le registre des arriérés : l'agent, ses mois dus, le dû, l'ancienneté.
  static const payrollArrearsMinWidth = 880.0;
  static const payrollColArrearsMonths = 300.0;
  static const payrollColSmallAmount = 80.0;
  static const payrollColAttendance = 96.0;
  static const payrollAdvancesMinWidth = 880.0;
  static const payrollColDate = 104.0;
  static const payrollColSchedule = 150.0;
  static const payrollColStatus = 120.0;

  /// La feuille du bulletin.
  static const payrollPayslipMaxWidth = 720.0;

  /// Le filet or sous l'en-tête du bulletin.
  static const payrollPayslipRule = 3.0;
  static const payrollStepperButton = minTouchTarget;
  static const payrollStepperValueWidth = 56.0;
  static const payrollCircuitDot = 30.0;

  static const payrollCircuitLink = 14.0;

  // Tableau de bord de la paie v2.
  static const payrollTbPartMin = 170.0;
  static const payrollTbRoomy = 960.0;
  static const payrollTbSearch = 240.0;
  static const payrollTbTileMin = 250.0;
  static const payrollTbTileIcon = 40.0;
  static const payrollTbPlot = 124.0;
  static const payrollTbPlotAgent = 80.0;
  static const payrollTbColumnMax = 64.0;
  static const payrollTbColumnFill = 0.62;
  static const payrollTbColumnRing = 3.0;
  static const payrollTbColumnRadius = 6.0;
  static const payrollTbFaded = 0.55;
  static const payrollTbTooltip = 190.0;
  static const payrollTbLoansMinWidth = 600.0;
  static const payrollTbDebtsMinWidth = 600.0;
  static const payrollTbStaffMinWidth = 840.0;
  static const payrollTbWindow = 760.0;
  static const payrollTbPopin = 560.0;
  static const payrollTbAvatar = 54.0;
  static const payrollTbGauge = 120.0;
  static const payrollTbGaugePhone = 60.0;
  static const payrollTbRing = 68.0;
  static const payrollTbRingStroke = 8.0;
  static const payrollTbRank = 26.0;

  // Configuration de la paie v2.
  static const payrollCfgMenu = 220.0;
  static const payrollCfgSimulation = 300.0;
  static const payrollCfgColumnsMin = 1080.0;
  static const payrollCfgFieldPairMin = 420.0;
  static const payrollCfgTileMin = 145.0;
  static const payrollCfgSuffixMax = 150.0;
  static const payrollCfgIcon = 34.0;
  static const payrollCfgMonth = 84.0;
  static const payrollCfgPopin = 620.0;
  static const payrollCfgSpyLead = 24.0;

  /// Le liseré tricolore sous le bandeau kuba (`KubaBanner`).
  static const kubaBannerStripe = 3.0;

  /// Le liseré tricolore sous le bandeau de paie : celui du bandeau kuba.
  static const payrollBannerStripe = kubaBannerStripe;

  /// Le carreau d'icône d'un bandeau du livre (arriérés, geste, versement).
  static const payrollCalloutIcon = 40.0;
  static const payrollModeTileHeight = 52.0;
  static const payrollProgressHeight = 8.0;

  // RH · Paie v2 : Arriérés, Dossiers salariés, Avances et prêts.
  static const payrollGaugeHeight = 7.0;
  static const payrollGaugeMax = 110.0;
  static const payrollDialogWidth = 660.0;
  static const payrollRecordSideWidth = 360.0;
  static const payrollMonthCardMin = 210.0;
  static const payrollMonthCardHeight = 64.0;
  static const payrollRingSize = 68.0;
  static const payrollRingSmall = 40.0;
  static const payrollTotalsBars = 72.0;

  /// Une pastille de la frise des mois : assez large pour « sept. » au texte
  /// ×1,3 ; la hauteur, elle, part de [minTouchTarget].
  static const payrollMonthPillWidth = 64.0;

  /// La fiche d'un agent : la colonne gauche (mois, prêts, arriérés,
  /// cumuls) entre 300 et 380 dp, le panneau du mois prend le reste.
  static const payrollAgentSideMin = 300.0;
  static const payrollAgentSideMax = 380.0;
  static const payrollAgentAvatar = 60.0;

  /// Une tuile chiffrée du bandeau : quatre en ligne en paysage, 2 × 2 en
  /// portrait.
  static const payrollAgentTileMin = 150.0;
  static const payrollAgentMonthTileMin = 56.0;

  // ── Photo de l'élève (spec « Photo de l'élève », 1 px = 1 dp) ────────────
  /// Le panneau de capture : largeur maximale et rayon. Le plein écran se
  /// règle dans `AppBreakpoints.photoCaptureFullscreenMax`.
  static const photoPanelMaxWidth = 580.0;
  static const photoPanelRadius = 22.0;
  static const photoViewfinderRadius = 14.0;
  static const photoViewfinderReference = 1000.0;

  /// Le viseur ne descend pas sous cette hauteur : en deçà, le panneau défile
  /// plutôt que de montrer un timbre-poste.
  static const photoViewfinderMinHeight = 150.0;

  /// Ce que le panneau de capture prend autour du viseur, en hauteur : marges
  /// (12 + 20), en-tête (48, la croix ; ~60 au texte ×1,3), deux écarts de 12
  /// et le déclencheur (68) — arrondi au-dessus pour le texte agrandi.
  static const photoCaptureChromeReserve = 190.0;

  /// Ce que la séance prend autour du viseur, en hauteur : marges de page
  /// (2 × 24) et du panneau (2 × 16), l'élève (52 ; ~64 au texte ×1,3), la
  /// barre de progression et ses écarts (4 + 3 × 12), le déclencheur (68),
  /// et la ligne « Importer » (8 + 48) — pour qu'elle reste visible aussi.
  static const photoSessionShootChromeReserve = 320.0;

  /// La même réserve en paysage (`AppBreakpoints
  /// .photoSessionLandscapeMaxHeight`) : l'élève et les gestes passent à côté
  /// du viseur, il ne reste que les marges de page, resserrées (2 × 16), et
  /// celles du panneau (2 × 16).
  static const photoSessionLandscapeChromeReserve = 64.0;

  /// La colonne des gestes en paysage, au moins : Passer · déclencheur ·
  /// Absent sur une ligne, au texte ×1,3. Le viseur prend le reste.
  static const photoSessionLandscapeControlsMin = 320.0;
  static const photoShutter = 68.0;
  static const photoShutterRing = 4.0;

  /// Les boutons des panneaux sombres : 48 dp au doigt, 40 à la souris (la
  /// densité compacte du poste en retire 8, cf. `TapTargetHeight`).
  static const photoDarkButton = minTouchTarget;
  static const photoCloseButton = minTouchTarget;
  static const photoCloseRadius = 12.0;
  static const photoGuideStroke = 2.5;

  /// La zone de recadrage carrée, et le retrait du cercle à l'intérieur.
  static const photoCropSide = 300.0;
  static const photoCropInset = 10.0;

  /// Envoi et confirmation : l'aperçu et la coche.
  static const photoSavingPreview = 150.0;
  static const photoSavedCheck = 38.0;

  /// L'emplacement de l'étape 1 : la colonne, le cercle et son anneau.
  static const photoSlotColumn = 148.0;
  static const photoSlotCircle = 128.0;
  static const photoSlotRing = 4.0;
  static const photoSlotReflowBelow = 552.0;

  /// Même seuil dans l'assistant v2 : à 740, la maquette garde la photo à
  /// gauche de deux colonnes de champs.
  static const asstPhotoReflowBelow = 460.0;
  static const photoSlotActionHeight = 40.0;
  static const photoSlotLinkHeight = 32.0;

  /// L'avatar modifiable de l'en-tête, son badge caméra et son contour.
  static const photoHeaderAvatar = 42.0;
  static const photoHeaderMenuWidth = 240.0;
  static const photoHeaderMenuItem = 44.0;

  /// La ligne photo du Résumé.
  static const photoRecapAvatar = 52.0;

  /// Séance photo : tuiles de classe, prise de vue, file.
  static const photoSessionTileMin = 190.0;
  static const photoSessionCheck = 22.0;
  static const photoSessionCoverageBar = 6.0;
  static const photoSessionProgressBar = 4.0;
  static const photoSessionShootMin = 520.0;
  static const photoSessionQueueMin = 300.0;
  static const photoSessionQueueMax = 400.0;
  static const photoSessionHeaderAvatar = 44.0;
  static const photoSessionQueueRow = 56.0;
  static const photoSessionQueueAvatar = 36.0;
  static const photoSessionCurrentRule = 4.0;
  static const photoSessionFlashPreview = 160.0;

  /// Le plancher de la photo du flash : c'est sur elle qu'on décide
  /// « Reprendre ». Dans un viseur bas, le texte cède avant elle.
  static const photoSessionFlashPreviewMin = 96.0;
  static const photoSessionSummaryMedallion = 72.0;
  static const photoSessionSummaryAvatar = 40.0;
  static const photoSessionClassMedallion = 46.0;
  static const photoSessionTileRadius = 14.0;
  static const photoSessionCountTile = 140.0;

  /// La hauteur que la file laisse à l'en-tête et aux marges : elle défile
  /// dans « 100 % de l'écran moins 260 », jamais sous
  /// [photoSessionQueueMinHeight] — son en-tête et quatre élèves et demi.
  static const photoSessionQueueReserve = 260.0;
  static const photoSessionQueueMinHeight = 320.0;

  /// Le badge caméra de l'avatar d'en-tête : au moins 20 dp, sinon 42 % de
  /// l'avatar ; et l'écart du contour pointillé.
  static const photoHeaderBadgeMin = 20.0;
  static const photoHeaderBadgeRatio = 0.42;
  static const photoHeaderOutlineGap = 3.0;
  static const photoHeaderOutlineStroke = 2.0;
  static const photoHeaderBadgeBorder = 2.5;

  /// Les petites icônes de la photo (puces, liens, curseur) et le trait des
  /// bordures fines sur fond sombre.
  static const photoIconXs = 14.0;
  static const photoIconSm = 16.0;
  static const photoIconMd = 18.0;
  static const photoHairline = 1.5;
  static const photoFlashRing = 3.0;
  static const photoFilterRow = 44.0;

  /// L'écart entre « Prendre » et « Importer », et la marge horizontale de
  /// la ligne photo du Résumé.
  static const photoSlotActionGap = 6.0;
  static const photoRecapPaddingH = 14.0;

  /// Le sujet d'une évaluation (spec Évaluation §4 bis, S2-S4) : numéro de
  /// ligne du programme et badge de question, boutons d'action d'une
  /// question, champ des points, bouton « Ajouter une question », barre du
  /// barème, champ « Autre » de la durée.
  static const sujetNumberBadge = 28.0;
  static const sujetIconAction = 32.0;
  static const sujetIconSize = 16.0;
  static const sujetPointsFieldWidth = 92.0;
  static const sujetAddQuestionHeight = 48.0;
  static const sujetBaremeBar = 6.0;
  static const sujetDureeOtherWidth = 120.0;
  static const sujetCadreRubriqueMaxWidth = 420.0;
  static const publicationRowTextMaxWidth = 520.0;

  /// Saisie des notes en mode Tableau (spec §8) : le champ note tient « 12,25 »
  /// et son suffixe « /100 » sans rogner.
  static const saisieNoteFieldWidth = 150.0;

  // ── Désactivation d'élèves ────────────────────────────────────────────────
  /// Icône inline des gestes de désactivation (bandeau, modales, barre).
  static const suspensionIconSize = 16.0;

  /// Rond de l'icône « Désactiver » d'une ligne élève (cible tactile autour).
  static const suspensionMemberButtonSize = 32.0;

  /// Médaillon du bandeau « élève désactivé ».
  static const suspensionBannerMedallion = 30.0;

  /// Sous cette largeur, le bandeau passe son bouton sous le texte.
  static const suspensionBannerStackMax = 480.0;

  /// Largeur minimale d'une tuile de la section « Élèves désactivés ».
  static const suspendedMemberTileMinWidth = 280.0;

  /// Le journal de classe (spec Mon journal) : point de rupture feuille /
  /// cartes (largeur du contenu), largeur minimale de la feuille et de ses
  /// deux premières colonnes, réglure, marge, lisérés, boutons de navigation,
  /// colonne des libellés d'une carte, modale de saisie. La feuille ne
  /// s'affiche qu'au-delà du point de rupture : son minimum lui est égal, sans
  /// quoi elle défilerait sur un portable 1 280 barre latérale ouverte.
  static const journalBreakpoint = 900.0;
  static const journalSheetMinWidth = journalBreakpoint;
  static const journalHourColumn = 74.0;
  static const journalBranchColumn = 150.0;
  static const journalRuleSpacing = 22.0;
  static const journalMarginStroke = 2.0;
  static const journalHeadStroke = 2.0;
  static const journalClassStripe = 3.0;
  static const journalCardStripe = 4.0;
  static const journalNavButton = 40.0;
  static const journalCardLabelColumn = 110.0;
  static const journalCardMinHeight = 56.0;
  static const journalModalWidth = 720.0;
  static const journalFieldMinWidth = 260.0;
  static const journalTagIconSize = 12.0;
  static const journalNavIconSize = 18.0;
  static const journalEyebrowLetterSpacing = 1.0;
  static const journalFieldSkeletonHeight = 64.0;

  // ── Communication — communiqués aux parents ──
  /// En deçà, la date et le statut d'une ligne passent sous sa méta.
  static const communicationRowWideMinWidth = 720.0;

  /// Médaillon de catégorie d'une ligne (38–40 dp, rayon 12).
  static const communicationMedallionSize = 40.0;

  /// Médaillon de l'en-tête du détail.
  static const communicationHeroMedallionSize = 48.0;

  /// Au-delà, l'éditeur pose l'aperçu en panneau collant à droite.
  static const communicationEditorWideMinWidth = 1000.0;

  /// En deçà, les boutons de la barre d'actions passent en pleine largeur.
  static const communicationEditorCompactMaxWidth = 720.0;

  /// Largeur du panneau d'aperçu (grille 1fr | 320).
  static const communicationPreviewPanelWidth = 320.0;

  /// Le téléphone de l'aperçu : 300 × 580, rayon 40.
  static const communicationPhoneWidth = 300.0;
  static const communicationPhoneHeight = 580.0;
  static const communicationPhoneRadius = 40.0;

  /// Largeur minimale d'une carte de modèle (grille auto-remplie, 260+).
  static const communicationTemplateCardMinWidth = 260.0;

  /// Modale de confirmation d'envoi.
  static const communicationConfirmModalMaxWidth = 520.0;

  /// Modale de création ou de modification d'un modèle.
  static const communicationTemplateModalMaxWidth = 620.0;

  /// Colonne d'une méta du détail (grille auto-remplie, 170 dp).
  static const communicationMetaItemMinWidth = 170.0;

  /// Lignes visibles du champ Message.
  static const communicationMessageLines = 8;

  /// Pastille d'un mode de ciblage ou d'une catégorie : cible ≥ 44 dp.
  static const communicationChoiceMinHeight = 44.0;

  /// Icône d'une ligne d'encart (portée, avertissements).
  static const communicationInlineIconSize = 18.0;

  /// Champs de la programmation : date, heure.
  static const communicationScheduleDateWidth = 200.0;
  static const communicationScheduleTimeWidth = 140.0;

  /// Sélecteurs du mode Retards : nature, tranche.
  static const communicationOverdueFeeWidth = 280.0;
  static const communicationOverdueTrancheWidth = 240.0;

  /// Colonne des libellés du récapitulatif d'envoi.
  static const communicationConfirmLabelWidth = 130.0;

  /// Squelette de l'encart de portée : deux barres.
  static const communicationReachSkeletonWidth = 220.0;
  static const communicationReachSkeletonHeight = 16.0;
  static const communicationReachSkeletonSubWidth = 160.0;
  static const communicationReachSkeletonSubHeight = 12.0;

  /// Une portée en cours de recalcul reste lisible, estompée.
  static const communicationRefreshingOpacity = 0.6;

  /// Ligne d'un élève proposé par la recherche : cible ≥ 48 dp.
  static const communicationStudentRowMinHeight = 48.0;

  // ── RH · Personnel — tableau de bord et fichier ──

  static const hrRosterSortWidth = 220.0;
  static const hrDotSize = 8.0;
  static const hrDashBarHeight = 18.0;
  static const hrRosterCategoryWidth = 134.0;
  static const hrRosterContractWidth = 144.0;
  static const hrRosterSeniorityWidth = 164.0;
  static const hrRosterDossierWidth = 84.0;
  static const hrRosterMinWidth = 820.0;
  static const hrDossiersBarHeight = 12.0;
  static const hrHatchVeil = 0.25;
  static const hrHatchStroke = 3.0;
  static const hrHatchStep = 8.0;
  static const hrCategoryBarHeight = 10.0;
  static const hrParityAllBarHeight = 14.0;
  static const hrParityBarHeight = 10.0;
  static const hrLegendSwatchSize = 10.0;
  static const hrLegendSwatchRadius = 3.0;
  static const hrBarLabelWidth = 132.0;

  // Le Fichier : carte et tableau.
  static const hrFileCardStripe = 4.0;
  static const hrFileStateTextMax = 460.0;
  static const hrFileSearchMin = 240.0;
  static const hrFileCardAvatar = 58.0;
  static const hrFileCardRing = 2.0;
  static const hrFileCardBadgeMax = 150.0;
  static const hrFileCardRoleMin = 40.0;
  static const hrFileCardGlow = 110.0;
  static const hrFileCardGlowOpacity = 0.12;
  static const hrFileRowAvatar = 38.0;
  static const hrFileJobWidth = 176.0;
  static const hrFileContractWidth = 142.0;
  static const hrFileDossierWidth = 160.0;
  static const hrFileSyncWidth = 136.0;

  /// Le tableau du Fichier tient sans défiler dès que ses colonnes ont cette
  /// place ; en dessous, des lignes empilées.
  static const hrFileTableMinWidth = 820.0;

  static const hrInsightIconSize = 20.0;

  // RH · Présences v2 — Registre du jour.
  static const double hrPresRegRing = 64;
  static const double hrPresRegRingStroke = 7;
  static const double hrPresRegAvatar = 40;
  static const double hrPresRegAvatarSmall = 32;
  static const double hrPresRegHourWidth = 48;
  static const double hrPresRegDot = 12;
  static const double hrPresRegSyncDot = 7;
  static const double hrPresRegSearchWidth = 264;
  static const double hrPresRegAbsentWidth = 440;

  /// Les fenêtres du pointage : heure et réglages, justification et rapport.
  static const double presencePopinNarrow = 460;
  static const double presencePopinWide = 560;
  static const double presenceClockFont = 32;
  static const double hrPresRegToastWidth = 420;
  static const Duration hrPresRegToastDuration = Duration(milliseconds: 4500);
  static const double hrPresRegSwipeThreshold = 90;
  static const double hrPresRegDoneMedallion = 56;
  static const double hrPresRegStatusColumn = 272;
  static const double hrPresRegDayFont = 18;
  static const double hrPresRegHoursStepper = 168;

  /// La hauteur d'une ligne de petit texte, pour un corps de 1.
  static const double hrPresRegTextLine = 1.25;
  static const double hrPresRegAvatarRing = 2;
  static const double hrPresRegBloomFrom = 0.6;
  static const double hrPresRegBloomGlow = 14;

  /// La vague d'un statut : sa part de la ligne, et sa force.
  static const double hrPresRegWavePart = 0.45;
  static const double hrPresRegWaveOpacity = 0.3;
  static const double hrPresRegGhostButton = 88;
  static const int hrPresRegGhostRows = 6;
  static const int hrPresRegGhostArrivals = 4;

  // ── RH · Présences — tableau de bord ─────────────────────────────────────
  static const double hrPresDashCardIcon = 34;
  static const double hrPresDashFigure = 34;
  static const double hrPresDashMorningBar = 12;
  static const double hrPresDashLegendDot = 9;
  static const double hrPresDashAvatar = 30;
  static const double hrPresDashRoundAction = 32;
  static const double hrPresDashTodoIcon = 32;
  static const double hrPresDashPayIcon = 40;
  static const double hrPresDashCategoryBar = 8;
  static const double hrPresDashCategoryLabel = 74;
  static const double hrPresDashCategoryValue = 48;
  static const double hrPresDashTrendHeight = 176;
  static const double hrPresDashTrendAxis = 44;
  static const double hrPresDashTrendAxisHeight = 24;
  static const double hrPresDashTrendStroke = 2.5;
  static const double hrPresDashTrendDot = 4;
  static const List<int> hrPresDashTrendDash = [4, 4];
  static const double hrPresDashDaysHeight = 150;
  static const double hrPresDashDaySlotMax = 106;
  static const double hrPresDashDayGap = 10;
  static const double hrPresDashDayHoverGrow = 4;
  static const double hrPresDashHatchStep = 6;
  static const double hrPresDashHatchStroke = 1.6;
  static const double hrPresDashCalendarAgent = 244;
  static const double hrPresDashCalendarAgentNarrow = 132;
  static const double hrPresDashCalendarAvatar = 26;
  static const double hrPresDashCellWidth = 34;
  static const double hrPresDashCellHeight = 22;
  static const double hrPresDashCellSlot = 38;
  static const double hrPresDashSearchWidth = 280;
  static const double hrPresDashJobWidth = 230;
  static const double hrPresDashRateWidth = 124;
  static const double hrPresDashRateBar = 44;
  static const double hrPresDashRowInner = 40;
  static const double hrPresDashLateWidth = 116;
  static const double hrPresDashAbsenceWidth = 84;
  static const double hrPresDashTableMinWidth = 880;

  // RH · Présences v2 — Fiche individuelle et fenêtre d'un agent.
  static const double hrPresFileWindowWidth = 820;
  static const double hrPresFileWindowPinnedMin = 620;
  static const double hrPresFileAvatar = 64;
  static const double hrPresFileAvatarBorder = 3;
  static const double hrPresFileRing = 68;
  static const double hrPresFileRingStroke = 7;
  static const double hrPresFileSquare = 34;
  static const double hrPresFileName = 24;
  static const double hrPresFileTileMin = 150;
  static const double hrPresFileDayHeight = 42;
  static const double hrPresFileDayNote = 10;
  static const double hrPresFileDayFrom = 0.6;
  static const double hrPresFileLegendDot = 11;
  static const double hrPresFileCardsMin = 640;
  static const double hrPresFileCurveHeight = 172;
  static const double hrPresFileCurveLeft = 40;
  static const double hrPresFileCurveBottom = 20;
  static const double hrPresFileCurveStroke = 1.6;
  static const double hrPresFileCurveDot = 3.6;
  static const int hrPresFileCurveMargin = 12;
  static const int hrPresFileCurveLabels = 8;
  static const double hrPresFileBar = 130;
  static const double hrPresFileBarEmpty = 30;
  static const double hrPresFileBarMaxWidth = 68;
  static const double hrPresFileIncidentIcon = 30;
  static const double hrPresFileTile = 222;
  static const double hrPresFileTileLift = 2;
  static const double hrPresFileTileMedallion = 46;
  static const double hrPresFileTileZero = 0.5;
  static const double hrPresFileRowRing = 38;
  static const double hrPresFileRowRingStroke = 4;
  static const double hrPresFileCardRing = 46;
  static const double hrPresFileRowEdge = 4;
  static const double hrPresFileRowMin = 58;
  static const double hrPresFileHeatHeight = 30;
  static const double hrPresFileYearColumn = 84;
  static const double hrPresFileSortMenu = 180;
  static const double hrPresFileSquareNav = 40;

  // RH · Présences v2 — Récapitulatif pour la paie.
  static const double hrPresRecapFigure = 24;
  static const double hrPresRecapFigureBig = 30;
  static const double hrPresRecapFigurePhone = 20;
  static const double hrPresRecapSign = 40;
  static const double hrPresRecapMonth = 150;
  static const double hrPresRecapCardIcon = 34;
  static const double hrPresRecapStepCircle = 36;
  static const double hrPresRecapStepLine = 3;
  static const double hrPresRecapStepHalo = 8;
  static const double hrPresRecapAvatar = 34;

  /// … le montant d'une ligne au téléphone, au plus large.
  static const hrPresRecapMoneyMax = 144.0;
  static const double hrPresRecapEdge = 4;
  static const double hrPresRecapBar = 6;
  static const double hrPresRecapBarWidth = 110;
  static const double hrPresRecapBarWidthPhone = 44;

  /// Le contrat et la fonction tiennent sur une ligne.
  static const double hrPresRecapIdentityRowMin = 230;
  static const double hrPresRecapSearch = 240;
  static const double hrPresRecapSendTile = 40;
  static const double hrPresRecapFlightWidth = 114;
  static const double hrPresRecapFlightDash = 5;
  static const double hrPresRecapDialog = 540;
  static const Duration hrPresRecapCount = Duration(milliseconds: 750);
  static const Duration hrPresRecapFill = Duration(milliseconds: 700);
  static const Duration hrPresRecapFlight = Duration(milliseconds: 1600);

  // ── Saisie des notes — par cours ─────────────────────────────────────────
  static const coteCourseRail = 250.0;
  static const coteCourseStats = 300.0;
  static const coteCourseInput = 120.0;
  static const coteCourseResult = 72.0;
  static const coteCourseStatus = 118.0;
  static const coteCourseRow = 61.0;
  static const coteCourseBar = 7.0;
  static const coteCourseProgress = 4.0;

  /// Une étape de la barre « Étape à saisir » : toutes de la même largeur,
  /// côte à côte.
  static const coteCourseUnitWidth = 168.0;
  static const coteCourseSheetMinWidth = 680.0;

  // ── Saisie des notes — grille bulletin ─────────────────────────────────────
  // Les lignes sont des hauteurs de base : la grille les multiplie par
  // l'échelle du texte, ses trois zones restent ainsi alignées à ×1,3.
  static const coteListPanelWidth = 280.0;
  static const coteListPanelMaxHeight = 640.0;

  /// Écart entre la liste et le bulletin ; la liste n'est montrée que si la
  /// grille tient à côté de ce couple.
  static const coteListGap = 14.0;

  /// Évite que la liste clignote autour du seuil, barre de défilement comprise.
  static const coteListHysteresis = 32.0;
  static const coteListRowHeight = 53.0;
  static const coteListAvatar = 32.0;
  static const coteListControl = 38.0;
  static const coteListFilter = 30.0;
  static const coteListControlRadius = 12.0;
  static const coteListSearchLine = 20.0;
  static const coteListSearchIcon = 14.0;
  static const coteListSearchIconSlot = 31.0;
  static const coteListFilterInset = 3.0;
  static const coteListFilterRadius = 10.0;

  /// La colonne des cours : un nom plus long que « Éducation physique »
  /// l'élargit, jusqu'à [coteCourseColumnMax]. Le reste va au total.
  static const coteCourseColumn = 176.0;
  static const coteCourseColumnDense = 160.0;
  static const coteCourseColumnPhone = 135.0;
  static const coteCourseColumnMax = 320.0;
  static const coteNoteColumn = 84.0;
  static const coteNoteColumnMedium = 72.0;
  static const coteNoteColumnDense = 64.0;
  static const coteGroupColumn = 78.0;
  static const coteGroupColumnDense = 70.0;
  static const coteTotalColumn = 186.0;
  static const coteTotalColumnDense = 164.0;
  static const coteGridEdge = 18.0;
  static const coteCellHorizontalPadding = 5.0;
  static const coteRowHeader = 38.0;
  static const coteRowGroup = 30.0;

  /// La bande d'une rubrique : son nom, ses sommes, son total.
  static const coteRowBand = 35.0;

  /// Le filet entre deux lignes.
  static const coteRule = 1.0;

  /// La case à la souris ; 48 au doigt. Autour d'elle, 6 dp et le filet.
  static const coteCell = 38.0;
  static const coteCellRadius = 8.0;
  static const coteRowCoursePadding = 13.0;

  /// Le blanc qui ferme une rubrique, sans filet.
  static const coteRowGroupGap = 5.0;
  static const coteBandDot = 8.0;
  static const coteBandDotGap = 8.0;
  static const coteCourseMarkGap = 10.0;
  static const coteRowMaxima = 31.0;
  static const coteRowTotal = 48.0;
  static const coteTotalPercentMin = 32.0;
  static const coteGrandTotalSize = 14.0;

  /// Au téléphone, les cases passent sous le nom du cours, quatre au plus
  /// par rang.
  static const cotePhoneCellsPerRow = 4;
  static const cotePhoneCellCaption = 16.0;
  static const cotePhoneCellsGap = 8.0;
  static const coteRowPercent = 38.0;
  static const coteMeterWidth = 30.0;
  static const coteMeterWidthDense = 22.0;
  static const coteMeterHeight = 5.0;
  static const coteChevron = 16.0;
  static const coteCourseMarkWidth = 3.0;
  static const coteCourseMarkHeight = 30.0;
  static const coteLegend = 38.0;
  static const coteLegendSwatch = 14.0;
  static const coteKeyRadius = 5.0;
  static const coteEnterKey = 20.0;
  static const coteHeaderKpiMinWidth = 86.0;
  static const coteHeaderKpiHeight = 58.0;
  static const coteHeaderKpiRadius = 14.0;
  static const coteHeaderStep = 38.0;
  static const coteHeaderPadding = 20.0;
  static const coteHeaderPaddingStacked = 14.0;
  static const coteHeaderKpiPadding = 14.0;
  static const coteHeaderStepIcon = 20.0;

  /// Le trait d'une case en erreur, en focus ou modifiée : plus appuyé que le
  /// filet d'une case au repos.
  static const coteCellStrongBorder = 1.5;

  /// Le pointillé d'une case vide : tiret et blanc.
  static const coteCellDash = 4.0;
  static const coteCellDashGap = 3.0;

  /// Le pointillé, plus serré, de la pastille de légende.
  static const coteLegendDash = 3.0;
  static const coteLegendDashGap = 2.0;

  /// Le trait vertical de l'élève en cours, dans la liste : celui de la
  /// marque d'un cours.
  static const coteStudentCurrentMark = coteCourseMarkWidth;

  /// Le glissement d'une ligne qu'un dépliage révèle.
  static const coteRowRevealOffset = 6.0;

  /// Les icônes en ligne de la saisie (état d'enregistrement, pied du
  /// bulletin) et celle du champ de recherche.
  static const coteInlineIconSize = 16.0;
  static const coteSearchIconSize = 18.0;
  static const coteHeaderAvatar = 44.0;
  static const coteProgressMaxWidth = 220.0;
  static const coteProgressHeight = 6.0;
  static const coteFocusHalo = 3.0;
  static const coteSelectFieldMinWidth = 170.0;
  static const coteStatusBadge = 16.0;
  static const coteStatusBadgeIcon = 10.0;
  static const coteStatusBadgeOffset = 3.0;
  static const coteSwatchRadius = 4.0;
  static const coteSkeletonHeader = 72.0;
  static const coteSkeletonListRows = 8;
  static const coteSkeletonGridRows = 9;

  // ── Trésorerie · Configuration des caisses ──────────────────────────────
  /// Largeur minimale d'une carte de caisse (grille auto-remplie, 300+).
  static const treasuryRegisterCardMinWidth = 300.0;

  /// Badge de devise (« $ » / « FC ») de l'en-tête d'une carte.
  static const treasuryRegisterBadge = 36.0;

  /// Hauteur plancher de la tuile « Nouvelle caisse ».
  static const treasuryNewRegisterMinHeight = 240.0;

  /// Modale de création ou d'ajustement d'une caisse.
  static const treasuryRegisterModalMaxWidth = 540.0;

  /// Un bloc de signature dans Configuration ▸ Signataires des rapports.
  static const treasurySignatoryTileMinWidth = 200.0;

  /// Le texte d'introduction d'une section de la configuration, à côté de son
  /// bouton.
  static const treasurySectionIntroMaxWidth = 540.0;

  // ── Trésorerie · Clôture de caisse ──────────────────────────────────────
  /// Largeur minimale d'une carte « caisse du jour » (grille auto-remplie).
  static const treasuryDayCardMinWidth = 340.0;

  /// Largeur maximale de la navigation ‹ date › : au-delà, la date ne
  /// s'étire pas.
  static const treasuryNavBesideMin = 720.0;

  /// En deçà, les flèches vont aux deux bords, la date choisie dessous.
  static const treasuryNavStackedMin = 480.0;
  static const treasuryDayNavMaxWidth = 420.0;

  /// Trésorerie ▸ Clôture : une pastille de la frise « Ce soir », et la
  /// largeur sous laquelle un encadré pose son geste dessous.
  static const treasuryEveningChipHeight = 34.0;
  static const treasuryNoteInlineMin = 340.0;

  /// La lueur d'une caisse qu'on vient de clôturer, d'un rapport déverrouillé.
  static const treasuryGlowBlur = 22.0;
  static const treasuryGlowSpread = 2.0;

  /// La jauge du bandeau de la journée, et le montant d'une réponse « Non ».
  static const treasuryGaugeMaxWidth = 360.0;
  static const treasuryGaugeHeight = 6.0;
  static const treasuryAnswerDot = 36.0;
  static const treasuryAnswersTwoColumnsMin = 420.0;

  /// Case chiffrée d'une carte du jour (Ouverture, Entrées, Sorties).
  static const treasuryFigureMinWidth = 112.0;

  /// Colonne « Heure » de la liste des mouvements.
  static const treasuryMovesTimeColumn = 54.0;

  /// Modale de clôture.
  static const treasuryClosingModalMaxWidth = 560.0;

  // ── Trésorerie · Tableau de bord ────────────────────────────────────────

  /// Le montant d'une carte KPI (A2) et le reste d'une carte de totaux (B7).
  /// La petite courbe d'une tuile du bandeau (v2.1).
  static const treasuryTileSparklineWidth = 58.0;
  static const treasuryTileSparklineHeight = 26.0;

  static const treasuryPeriodTotalSize = 18.0;

  /// Le trait et le dernier point de la courbe des 8 jours.
  static const treasurySparklineStroke = 2.0;
  static const treasurySparklineDot = 3.5;

  /// La même courbe, plus petite, sur une carte de configuration (C1).
  static const treasuryConfigSparklineWidth = 90.0;
  static const treasuryConfigSparklineHeight = 30.0;

  /// Hauteur de la courbe d'une caisse, étiquettes d'axe comprises (30) ;
  /// elle suit la largeur reçue.
  static const treasuryChartHeight = 208.0;
  static const treasuryChartHeightCompact = 178.0;
  static const treasuryChartHeightPhone = 162.0;

  /// La part de la carte laissée au nom de la caisse, à côté de ses chiffres.
  static const treasuryChartHeadShare = 0.4;

  /// Hauteur de la courbe sur un écran bas (téléphone en paysage).
  static const treasuryChartHeightLow = 160.0;

  /// Largeur sous laquelle une courbe de caisse ne partage pas sa ligne :
  /// au-delà de deux fois cette largeur (poste), USD et CDF se lisent côte à
  /// côte au lieu de s'étirer, aplaties, sur toute la page.
  static const treasuryChartMinWidth = 480.0;

  /// Vitesse (dp/s) au-delà de laquelle un glissement horizontal change de
  /// journée ou de période (Clôture, au doigt) ; en deçà, c'est un geste
  /// hésitant, pas une demande.
  static const treasurySwipeMinVelocity = 300.0;

  /// Le contrôle segmenté terre cuite (spec A3) : piste r12, segment r9,
  /// pad 15 de côté, une cible de 40.
  static const treasuryFilterRadius = 12.0;
  static const treasuryFilterItemRadius = 9.0;
  static const treasuryFilterItemHeight = 40.0;
  static const treasuryFilterItemPaddingH = 15.0;

  /// Les cartes de caisse (A2) : boîte d'icône 38.
  static const treasuryRegisterCardPadV = 18.0;
  static const treasuryIconBox = 38.0;
  static const treasuryIconBoxRadius = 12.0;

  /// Les panneaux blancs (A3, A5) : rayon 16, pad 20.
  static const treasuryPanelRadius = 16.0;
  static const treasuryPanelPadding = 20.0;
  static const treasuryPanelPaddingCompact = 16.0;

  /// Les pastilles chiffrées du graphique (A4) : pad 6 × 12, rayon 10.
  static const treasuryFigurePadV = 6.0;
  static const treasuryFigurePadH = 12.0;
  static const treasuryFigureRadius = 10.0;

  /// Les tableaux de rapports (A5) : ligne de 62 au moins, pictogramme 36,
  /// colonne « Consulter » de 190, cartes sous 760.
  static const treasuryReportRowMinHeight = 62.0;
  static const treasuryReportPictogram = 36.0;
  static const treasuryReportConsultWidth = 176.0;
  static const treasuryReportPeriodWidth = 150.0;
  static const treasuryReportStatusWidth = 180.0;

  /// Le tableau des rapports au large (à partir de 1000 reçus) : la période
  /// et le statut s'écartent, le titre ne prend plus tout le reste.
  static const treasuryReportWideFrom = 1000.0;
  static const treasuryReportPeriodWideWidth = 252.0;
  static const treasuryReportStatusWideWidth = 236.0;
  static const treasuryReportHeadPadding = 11.0;
  static const treasuryReportRowPadding = 7.0;

  /// La pastille d'état d'une caisse, à côté de son nom.
  static const treasuryStatePillMax = 164.0;

  /// Une carte ou un bouton de la trésorerie monte sous la souris.
  static const treasuryHoverRise = 2.0;

  /// L'étiquette « PDF » ou « XLS » au coin d'un bouton de format.
  static const treasuryFormatBadgeSize = 9.0;
  static const treasuryFormatBadgeRadius = 5.0;
  static const treasuryReportTitleMinWidth = 220.0;

  /// De la table de contenu à cette largeur, « Période couverte » s'efface :
  /// le titre la dit déjà. En dessous de `dataTableCardsMax`, des cartes.
  static const treasuryReportPeriodFrom = 760.0;
  static const treasuryFormatButtonHeight = exportButtonHeight;
  static const treasuryFormatButtonRadius = exportButtonRadius;

  /// « Reste en caisse » (B3) : encadré r14, montant 800 24.
  static const treasuryRemainingRadius = 14.0;
  static const treasuryRemainingAmountSize = 24.0;

  /// Montant d'une carte de configuration (C1) : 700 28.
  static const treasuryConfigAmountSize = 28.0;

  /// Le montant qu'on saisit, et celui de l'aperçu d'une caisse à créer.
  static const treasuryAmountFieldSize = 22.0;

  /// La carte fantôme d'une caisse, pendant le chargement.
  /// Les blocs fantômes d'une page qui charge.
  static const treasurySkeletonIcon = 34.0;
  static const treasurySkeletonFigure = 26.0;
  static const treasurySkeletonLine = 10.0;

  /// Par billetage : la vignette d'un billet, le nombre, et ses boutons.
  static const treasuryNoteSwatchWidth = 30.0;
  static const treasuryNoteSwatchHeight = 18.0;
  static const treasuryNoteCountWidth = 54.0;
  static const treasuryNoteStep = 44.0;

  /// Les flèches ‹ › de la navigation de période (B1) : 40 × 40, r11.
  static const treasuryNavButton = 40.0;
  static const treasuryNavRadius = 11.0;

  /// Le rond « + » de la tuile Nouvelle caisse (C1).
  static const treasuryNewRegisterDot = 52.0;

  /// L'aperçu d'une feuille Excel (A6) : colonnes bornées, lignes de 32.
  static const treasuryXlsxColumnMin = 64.0;
  static const treasuryXlsxColumnMax = 420.0;

  /// Une colonne de marge de la feuille (A, L) : étroite, jamais nulle.
  static const treasuryXlsxMargin = 12.0;

  /// La colonne des numéros de lignes et la ligne des lettres de colonnes.
  static const treasuryXlsxGutter = 36.0;
  static const treasuryXlsxHeaderHeight = 24.0;
  static const treasuryXlsxRowHeight = 32.0;

  // ── Calendrier scolaire (spec Calendrier v1, §4.6) ──
  /// Une case du mois avec libellés : le numéro, puis quatre couloirs.
  static const calendarMonthCellMinHeight = 104.0;

  /// Une case du mois compact (sous 600) : la cible tient au doigt.
  static const calendarMonthCompactCellMinHeight =
      presenceMarkCalendarCellHeight;

  /// La ligne du numéro du jour.
  static const calendarMonthDayHeader = 24.0;

  /// Une bande d'élément, avec son intitulé.
  static const calendarBandHeight = 22.0;
  static const calendarBandGap = 2.0;

  /// Le contour en tirets d'un élément de l'école (CAL-R4).
  static const calendarBandDashStroke = 1.0;
  static const calendarBandDash = 5.0;
  static const calendarBandDashGap = 3.0;
  static const calendarBandCompactDash = 3.0;
  static const calendarBandCompactDashGap = 2.0;

  /// Le rond du jour du jour.
  static const calendarTodayRing = 1.5;

  /// Une carte de mini-mois (vue Année) et ses cases.
  static const calendarYearMonthMinWidth = 230.0;
  static const calendarYearDayCell = 26.0;

  /// Une séance estompée : autre cours que celui repéré, ou hors du filtre de
  /// domaine (EDT §4.6 D, « les autres séances à 28 % »).
  static const timetableDimmedOpacity = 0.28;

  /// Le fantôme d'une séance pendant qu'on la glisse (EDT §4.6 D, 45 %).
  static const timetableDragGhostOpacity = 0.45;

  /// L'anneau d'une séance reliée (survol ou focus de son cours).
  static const timetableLinkedRingWidth = 2.0;

  /// La réserve « Cours à placer » à côté de la grille (≥ 976, EDT A11), et
  /// la hauteur d'une de ses lignes (cible ≥ 48 dp).
  static const timetableReserveWidth = 270.0;

  /// Bouton d'un jour (vue Jour) au-delà duquel les jours gardent leur écart
  /// normal ; en deçà, l'écart se resserre pour tenir sur une rangée.
  static const scheduleDayButtonRoomyWidth = 72.0;
  static const timetableReserveLineMinHeight = 48.0;

  // ── Emploi du temps par classe : fidélité à la maquette (EDT §4.6) ──

  /// La gouttière des heures et la largeur mini d'un jour, en libellés longs
  /// et, sous 760 reçus, en libellés courts (« Lun. »).
  static const timetableGridGutter = 70.0;
  static const timetableGridGutterShort = 58.0;
  static const timetableGridColumnMin = 120.0;
  static const timetableGridColumnMinShort = 104.0;

  /// Hauteur plancher d'une ligne de créneau (jamais fixe, texte ×1,3).
  static const timetableGridRowMinHeight = 58.0;

  /// Le filet or-doux sous l'en-tête du jour courant.
  static const timetableGridTodayBar = 3.0;

  /// Le fondu qui signale la suite de la semaine, au bord droit.
  static const timetableGridFadeWidth = 44.0;

  /// Voiles de l'en-tête sombre : jour courant (or), jour fermé (crème),
  /// et l'encre atténuée de la seconde ligne.
  static const timetableHeaderTodayVeil = 0.28;
  static const timetableHeaderClosedVeil = 0.16;
  static const timetableHeaderCaptionOpacity = 0.9;

  /// Une ligne sur deux, teintée de terre cuite ; la colonne du jour, d'or.
  static const timetableZebraShare = 0.025;
  static const timetableTodayCellVeil = 0.08;

  /// Les hachures d'un créneau libre en consultation.
  static const timetableEmptyHatchGap = 12.0;
  static const timetableEmptyHatchStroke = 6.0;

  /// La pastille « en cours » d'une séance.
  static const timetableNowDot = 8.0;

  /// Vue Jour : le pavé d'icône d'une séance, la largeur mini d'un jour.
  static const timetableDayIconTile = 36.0;
  static const timetableDayTimeWidth = 52.0;

  /// Barres de la réserve et de la répartition (un segment par heure).
  static const timetableBarHeight = 6.0;
  static const timetableBarSegmentGap = 3.0;
  static const timetableDistributionCardMinWidth = 230.0;

  /// Le médaillon d'une carte (réserve, répartition).
  static const timetableTileIcon = 30.0;
  static const timetableTileIconLarge = 32.0;

  /// Le bord et le fond d'une séance de la journée, teintés de son domaine.
  static const timetableToneBorderShare = 0.24;
  static const timetableToneSurfaceShare = 0.13;

  /// La pastille « En cours » de la journée.
  static const timetablePillPaddingV = 2.0;

  /// La répartition : bord et halo bleus (en % de teinte), carte estompée,
  /// liseré d'une carte, part pâle d'une heure restant à placer.
  static const timetableDistributionDimOpacity = 0.4;
  static const timetableCardEdge = 3.0;
  static const timetableBarRestPercent = 14;

  /// La légende des domaines : bord teinté, pastille carrée.
  static const timetableLegendBorderPercent = 26;
  static const timetableLegendDot = 9.0;
  static const timetableLegendDotRadius = 3.0;

  /// La réserve : marge et écart de ses lignes, largeur mini d'une carte
  /// dépliée sous 976.
  static const timetableReservePadding = 10.0;
  static const timetableReserveGap = 6.0;
  static const timetableReserveCardMinWidth = 200.0;
  static const timetableReserveDoneOpacity = 0.65;

  /// Un élément passé, estompé dans les listes (§4.3).
  static const calendarPastOpacity = 0.6;

  /// Les tailles de la pastille de date (CalendarDateChip).
  static const calendarDateChipSmall = 34.0;
  static const calendarDateChipList = 38.0;
  static const calendarDateChipMedium = 40.0;
  static const calendarDateChipLarge = 44.0;

  // ── Recouvrement v2 · bloc D (classes en tête / à relancer) et fiche O2 ──

  /// Médaillon de l'en-tête du panneau (`FinSectionHead` : 34, rayon 11,
  /// icône 18).
  static const recoveryClassHeadMedallion = 34.0;
  static const recoveryClassHeadMedallionRadius = 11.0;
  static const recoveryClassHeadIconSize = 18.0;

  /// Largeur mini du choix du frais (maquette : 190).
  static const recoveryClassFeeSelectMinWidth = 190.0;

  /// Hauteur d'une courbe du taux de recouvrement (v3, § 4.3).
  static const recoveryEvolutionChartHeight = 180.0;

  /// Largeur plancher du choix de l'ordre des classes (v3, § 4.1).
  static const recoveryClassOrderSelectMinWidth = 150.0;

  /// Largeur plancher du choix de l'année relue (v3, § 4).
  static const recoveryYearSelectMinWidth = 170.0;

  /// La barre de taux d'une classe (`RecFill`, h = 7).
  static const recoveryClassBarHeight = 7.0;

  /// La part de la barre dans la ligne large (`minmax(0,1.2fr)` pour le nom,
  /// `minmax(60px,1fr)` pour la barre).
  static const recoveryClassBarMinWidth = 60.0;

  /// L'œil d'une ligne (`RecEye` : 32, rayon 10).
  static const recoveryClassEyeSize = 32.0;
  static const recoveryClassEyeRadius = 10.0;
  static const recoveryClassEyeIconSize = 16.0;

  /// La fiche d'une classe (O2) : modale large.
  static const recoveryClassSheetMaxWidth = 720.0;

  /// Pavés de la fiche : largeur mini (`minmax(105px, 1fr)`), chiffre du taux
  /// (28) et des comptes (20).
  static const recoveryClassSheetTileMinWidth = 105.0;
  static const recoveryClassSheetRateSize = 28.0;
  static const recoveryClassSheetCountSize = 20.0;

  /// Le liseré gauche d'une ligne d'élève (4 dp, §4.3).
  static const recoveryClassStudentStripe = 4.0;

  /// Pastilles du filtre : hauteur 36 à l'œil (48 au doigt).
  static const recoveryClassFilterHeight = 36.0;

  // ── Recouvrement v2 · blocs B (chiffres de tête) et C (taux par frais) ──

  /// Largeur plancher d'une carte de la bande B (`minmax(230px, 1fr)`) : une
  /// par ligne au téléphone, 2 × 2 de 552 à 708 reçus, 3 + 1 à 828, quatre en
  /// ligne dès 1112.
  static const recoveryKeyFigureMinWidth = 230.0;

  /// L'anneau du taux perçu sur le pavé « Perçu à ce jour » (46 dp, trait 5).
  static const recoveryRateRingSize = 46.0;
  static const recoveryRateRingStroke = 5.0;

  /// La barre à trois parts de la carte « Situation ».
  static const recoverySituationBarHeight = 12.0;

  /// Largeur plancher d'une piste du bloc C : un frais minuscule reste visible.
  static const recoveryRateTrackMinFraction = 0.06;

  // ---------------------------------------------------------------------------
  // Recouvrement v2 · bloc E « Où en est chaque élève ? »
  // ---------------------------------------------------------------------------

  /// Le rond d'un choix de règle et son point quand il est coché.
  static const recoveryStudentsRadioSize = 20.0;
  static const recoveryStudentsRadioDot = 10.0;

  /// La jauge « {n} en ordre » d'un choix de règle.
  static const recoveryStudentsGaugeWidth = 70.0;
  static const recoveryStudentsGaugeHeight = 5.0;

  /// Le champ de montant d'« a payé au moins ».
  static const recoveryStudentsAmountFieldWidth = 128.0;

  /// Le filet de l'onglet actif et le liseré gauche d'une ligne colorée.
  static const recoveryStudentsTabRule = 4.0;
  static const recoveryStudentsRowStripe = 4.0;

  /// Le compteur d'un onglet, au poste puis sous 600 reçus.
  static const recoveryStudentsTabCountSize = 26.0;
  static const recoveryStudentsTabCountSizeNarrow = 22.0;

  /// Le titre « Est en ordre l'élève qui… » et le titre R10 (Lora).
  static const recoveryStudentsRuleHeadingSize = 20.0;
  static const recoveryStudentsListTitleSize = 17.0;

  /// L'œil en bout de ligne (32 à l'œil, la ligne entière reste cliquable).
  static const recoveryStudentsEyeSize = 32.0;

  /// Bases de la rangée titre · recherche · exports : le titre prend
  /// sa ligne quand la place manque.
  static const recoveryStudentsTitleMinWidth = 280.0;
  static const recoveryStudentsSearchMinWidth = 200.0;

  /// La place des deux boutons PDF · Excel dans cette rangée.
  static const recoveryStudentsExportButtonsWidth = 200.0;

  /// Hauteur plancher d'une ligne d'élève.
  static const recoveryStudentsRowMinHeight = 56.0;

  // ---- Recouvrement v2 · bloc F (simulation) et G (trois lectures) ----

  /// La barre avant / après d'une classe : 22 dans le tableau, 14 en carte.
  static const recoverySimKeptBarHeight = 22.0;
  static const recoverySimKeptBarCompactHeight = 14.0;
  static const recoverySimKeptBarRadius = 6.0;
  static const recoverySimKeptBarMinWidth = 60.0;
  static const recoverySimKeptPercentMinWidth = 38.0;

  /// Colonnes fixes du tableau (tient dans `recouvrementSimTableMinWidth`).
  static const recoverySimColHeadcount = 62.0;
  static const recoverySimColLeaving = 80.0;
  static const recoverySimColRemaining = 70.0;
  static const recoverySimColVerdict = 120.0;
  static const recoverySimColEye = 48.0;

  /// Le curseur « Classe ingérable sous {p} % » (`flex: 0 1 260px`).
  static const recoverySimSliderMaxWidth = 260.0;

  /// L'icône de la pastille du critère.
  static const recoverySimChipIcon = 14.0;

  /// L'œil d'une classe (32 à l'œil, la ligne entière reste cliquable).
  static const recoverySimEyeSize = 32.0;
  static const recoverySimEyeRadius = 10.0;
  static const recoverySimEyeIcon = 16.0;

  /// Une carte de classe sous 600 reçus : liseré gauche, arrondi.
  static const recoverySimCardStripe = 4.0;
  static const recoverySimCardRadius = 14.0;

  /// Une lecture (G) : arrondi, filet gauche, médaillon.
  static const recoveryInsightRadius = 14.0;
  static const recoveryInsightFilet = 3.0;
  static const recoveryInsightMedallionRadius = 11.0;
  static const recoveryInsightIcon = 18.0;

  // ── Contrôle des frais · O4 Relance des parents ─────────────────────────
  /// La sur-couche « Notifier {n} parent(s) » centrée (maquette : 560) ;
  /// plein écran sous `AppBreakpoints.formDialogFullscreenMax`.
  static const recoveryNotifyDialogMaxWidth = 560.0;

  /// Arrondi du cadre du message et de la liste des destinataires.
  static const recoveryNotifyFrameRadius = 10.0;

  // ── Recouvrement v2 · périmètre et finitions ────────────────────────────
  // Pas fins de la maquette `ui_kits/app/Recouvrement.jsx` (en px), entre les
  // crans d'`AppSpacing` ; 14 y est déjà `AppSpacing.gridGap`.
  static const recoverySpace2 = 2.0; // marginTop: 2 des sous-titres, du radio
  static const recoverySpace3 = 3.0; // gap: 3 avant le chevron « Modifier »
  static const recoverySpace5 = 5.0; // padding 5 des pastilles, gap: 5
  static const recoverySpace6 = 6.0; // gap: 6 des pastilles et segments
  static const recoverySpace7 = 7.0; // gap: 7 icône ↔ libellé
  static const recoverySpace9 = 9.0; // padding: 9 des encarts et lignes
  static const recoverySpace10 = 10.0; // gap / padding: 10
  static const recoverySpace11 = 11.0; // padding: 11 des cases et pastilles
  static const recoverySpace13 = 13.0; // padding: 0 13px des segments
  static const recoverySpace18 = 18.0; // padding: 14px 18px de la barre (large)

  /// Icônes de la maquette (13, 14 et 18 px) ; 16 = `detailMiniIconSize`.
  static const recoveryIconSize13 = 13.0;
  static const recoveryIconSize14 = 14.0;
  static const recoveryIconSize18 = 18.0;

  /// Bordure 1.5px des champs, cases et pastilles (`RecFraisBar`, `RecOpt`).
  static const recoveryControlBorderWidth = 1.5;

  /// Lettrage des surtitres en capitales (`letterSpacing: .06em` sur 11 px).
  static const recoveryOverlineLetterSpacing = 0.66;

  /// Barre du périmètre : médaillon (9 px d'arrondi, icône 15) et bordure 2.
  static const recouvrementPerimeterBadgeRadius = 9.0;
  static const recouvrementPerimeterBadgeIconSize = 15.0;
  static const recouvrementPerimeterBarBorderWidth = 2.0;

  /// Champ des frais (`RecFraisBar`) : arrondi 14, bouton « Modifier » à 10.
  static const recouvrementFeeFieldRadius = 14.0;
  static const recouvrementFeeEditButtonRadius = 10.0;

  /// La case d'un frais dans le choix O1 (`RecOpt` multi) : 22 px, arrondi 7,
  /// bordure 2.
  static const recouvrementCheckboxSize = 22.0;
  static const recouvrementCheckboxRadius = 7.0;
  static const recouvrementCheckboxBorderWidth = 2.0;

  /// Le compteur d'un segment de situation (`min-width: 22px`).
  static const recouvrementSegmentCountMinWidth = 22.0;

  /// Le montant saisi dans le segment « Au moins » (`RecAmountInput`).
  static const recouvrementAmountInputHeight = 34.0;
  static const recouvrementAmountInputWidth = 76.0;
  static const recouvrementAmountInputRadius = 10.0;

  /// Le cercle du radio d'une règle (bordure 2 px).
  static const recoveryStudentsRadioBorderWidth = 2.0;
  // La liste des calendriers (maquette CalList / CalCard / CalCurrentHero).
  /// Une carte de calendrier : largeur minimale de la grille.
  static const calendarCardMinWidth = 280.0;

  /// Le médaillon d'une carte de calendrier.
  static const calendarCardMedallion = 42.0;
  static const calendarCardMedallionIcon = 20.0;

  /// Le filet coloré du haut d'une carte, le liseré d'un rendez-vous.
  static const calendarCardAccent = 3.0;

  /// La fine barre de répartition par nature.
  static const calendarNatureBarHeight = 6.0;

  /// L'écart entre les pastilles d'une carte.
  static const calendarPillGap = 6.0;

  /// Le squelette de la liste : la hauteur du bandeau en attente.
  static const calendarHeroSkeletonHeight = 210.0;

  /// L'opacité de cette barre sur une carte archivée.
  static const calendarArchivedBarOpacity = 0.45;

  /// Une carte de « Prochains rendez-vous » (spec §4.6 R : 230 dp).
  static const calendarUpcomingCardWidth = 230.0;

  /// Au plus : la maquette laisse une carte s'élargir à son intitulé.
  static const calendarUpcomingCardMaxWidth = 360.0;

  /// Le bord d'une carte de rendez-vous : la teinte de sa nature, voilée.
  static const calendarToneBorderOpacity = 0.28;

  /// Le médaillon du titre « Prochains rendez-vous ».
  static const calendarUpcomingMedallion = 28.0;
  static const calendarUpcomingMedallionIcon = 15.0;

  /// L'avancement de l'année : épaisseur, largeur maximale, repères.
  static const calendarProgressHeight = 8.0;
  static const calendarProgressMaxWidth = 420.0;
  static const calendarProgressMarkerWidth = 2.0;
  static const calendarProgressMarkerHeight = 14.0;

  /// Le bandeau passe sur deux colonnes quand l'une et l'autre tiennent.
  static const calendarHeroInfoMinWidth = 260.0;
  static const calendarHeroTilesMinWidth = 300.0;
  static const calendarHeroTileMinWidth = 150.0;

  // Un calendrier ouvert (maquette Calendrier.jsx, CalDetail).
  /// Le médaillon du bandeau et son icône.
  static const calendarDetailMedallion = 50.0;
  static const calendarDetailMedallionIcon = 24.0;

  /// Les petites icônes du bandeau (cadenas, crayon).
  static const calendarBannerSmallIcon = 11.0;

  /// La légende : carré de couleur, hauteur d'une puce (poste, doigt).
  static const calendarLegendSwatch = 10.0;
  static const calendarLegendSwatchRadius = 3.0;
  static const calendarLegendChipHeight = 32.0;
  static const calendarLegendChipTouchHeight = 40.0;
  static const calendarLegendStrikeOpacity = 0.7;
  static const calendarLegendChipPaddingH = 11.0;
  static const calendarLegendBorderOpacity = 0.4;

  /// La clé « national / interne » : échantillon, plein ou en trait.
  static const calendarKeySwatchWidth = 16.0;
  static const calendarKeySwatchHeight = 10.0;
  static const calendarKeyLineHeight = 6.0;

  /// Une bande nationale : liseré gauche, part du ton dans le fond doux.
  static const calendarBandAccent = 3.0;
  static const calendarBandRowGap = 3.0;
  static const calendarBandRadius = 6.0;
  static const calendarBandInset = 4.0;
  static const calendarMonthHeaderPadding = 10.0;
  static const calendarBandPaddingH = 6.0;
  static const calendarBandBorderOpacity = 0.33;
  static const calendarBandLockOpacity = 0.7;
  static const calendarBandNationalMix = 0.2;

  /// Une bande interne : trait des tirets.
  static const calendarBandInternalStroke = 1.5;

  /// Le contour d'un bouton rond (Imprimer, Dupliquer) d'un calendrier.
  static const calendarIconButtonStroke = 1.5;

  /// La marque « à vérifier » d'une bande.
  static const calendarVerifyDot = 6.0;

  /// Les cases du mois, hautes au poste, plus basses sous 900 dp.
  static const calendarMonthCellMinHeightWide = 112.0;
  static const calendarMonthCellMinHeightNarrow = 92.0;

  /// La pastille du jour du jour dans le mois.
  static const calendarTodayDot = 22.0;
  static const calendarSelectedRing = 2.0;

  /// Opacité du fond d'une bande du mois : le trait entre les jours se
  /// devine dessous.
  static const calendarBandSurfaceOpacity = 0.9;

  /// Les hachures d'un jour hors du mois : pas et épaisseur.
  static const calendarHatchStep = 10.0;
  static const calendarHatchStroke = 5.0;

  /// La liste du mois : médaillon de l'en-tête et œil.
  static const calendarSideMedallion = 28.0;
  static const calendarSideMedallionIcon = 14.0;
  static const calendarEye = 30.0;
  static const calendarEyeSmall = 26.0;
  static const calendarEyeIcon = 15.0;
  static const calendarEyeIconSmall = 13.0;

  /// Une ligne survolée prend 7 % de sa teinte.
  static const calendarRowHoverOpacity = 0.07;

  /// La vue Liste : liseré de nature, colonne de durée.
  static const calendarListAccent = 3.0;
  static const calendarListAccentSoftOpacity = 0.33;
  static const calendarDurationColumn = 70.0;
  static const calendarHairline = 1.0;
  static const calendarSourceIcon = 11.0;
  static const calendarSourceSquare = 8.0;
  static const calendarSourceSquareRadius = 2.0;
  static const calendarNatureTagIcon = 10.0;

  /// La vue Année : hauteur d'un jour (poste, téléphone), soulignement de
  /// période, opacité d'un élément interne.
  static const calendarYearDayHeight = 22.0;
  static const calendarYearDayHeightCompact = 18.0;
  static const calendarYearPeriodUnderline = 2.0;
  static const calendarYearPeriodUnderlineOpacity = 0.33;
  static const calendarInternalOpacity = 0.78;
  static const calendarPeriodTagFont = 9.0;
  static const calendarYearDayRadius = 5.0;
  static const calendarYearDayRadiusCompact = 4.0;

  // Vue dossier d'un élève (spec Détail de l'élève) : la feuille au format
  // de la Fiche d'inscription.
  static const dossierSheetMaxWidth = 880.0;
  static const dossierPhotoWidth = 120.0;
  static const dossierPhotoHeight = 154.0;
  static const dossierPhotoCompactWidth = 88.0;
  static const dossierPhotoCompactHeight = 112.0;
  static const dossierPhotoRadius = 6.0;
  static const dossierPhotoBorder = 2.0;
  static const dossierCameraBadge = 26.0;
  static const dossierSectionBadge = 20.0;
  static const dossierEditButtonHeight = 32.0;
  static const dossierEditIcon = 16.0;
  static const dossierCameraIcon = 14.0;
  static const dossierCompactGap = 2.0;
  static const dossierLabelLetterSpacing = 0.8;
  static const dossierTitleLetterSpacing = 1.6;
  static const dossierSchoolingBoxMinHeight = 68.0;

  // ── Frais scolaires ▸ Tableau de bord ──────────────────────────────────────

  /// Plancher d'une barre « par rubrique » : une rubrique à 1 % reste visible.
  static const feesFeeCodeMinBarFraction = 0.02;

  /// Les pastilles « Rubrique · soldé » d'une ligne de la liste.
  static const feesStatusPillDot = 6.0;
  static const feesStatusPillRadius = 999.0;
  static const feesStatusPillVerticalPadding = 2.0;

  /// Largeur plancher d'une liste de choix des filtres, et de la recherche.
  static const feesFilterMinWidth = 180.0;
  static const feesSearchMinWidth = 260.0;

  /// Marge de l'axe des montants de la courbe jour par jour (« 8,7 M FC »).
  static const feesChartLeftAxis = 64.0;

  /// Le calendrier devant la légende de la période.
  static const feesCaptionIcon = 15.0;

  /// Les colonnes de la liste des paiements, au modèle de la liste nominative
  /// des inscriptions ; l'élève prend le reste, et la ligne défile de côté
  /// sous la largeur plancher.
  static const feesColDate = 112.0;
  static const feesColReceipt = 124.0;
  static const feesColSettled = 230.0;
  static const feesColAmount = 128.0;
  static const feesTableMinWidth = 860.0;

  /// La grille du palmarès : la place et l'élève figés à gauche, une colonne
  /// par branche (son abrégé), puis le total et le pourcentage. Les hauteurs
  /// sont communes aux deux côtés : rien à synchroniser au défilement.
  static const palmaresGridPlace = 58.0;
  static const palmaresGridStudent = 227.0;
  static const palmaresGridBranch = 64.0;
  static const palmaresGridTotal = 74.0;
  static const palmaresGridRow = 51.0;
  static const palmaresGridRule = 1.0;

  /// La fenêtre des fiches centralisatrices.
  static const coteFicheDialogPinnedMin = 220.0;
  static const coteFicheBusyIndicator = 20.0;

  /// Résultats ▸ Bulletins : les cartes d'étape, puis le tableau des
  /// bulletins scellés (en cartes sous `AppBreakpoints.dataTableCardsMax`).
  static const bulletinsSkeletonRows = 6;

  /// La barre de progression d'une clôture (aussi au tableau de bord).
  static const bulletinsProgressBar = 8.0;

  static const bulletinsColPlace = 64.0;
  static const bulletinsColNumber = 190.0;

  /// La page d'un bulletin : la hauteur de l'aperçu du document.
  static const bulletinsDocumentMinHeight = 520.0;
  static const bulletinsDocumentHeightShare = 0.82;

  // ── Résultats ▸ Tableau de bord ──────────────────────────────────────────
  static const rtbBannerRadius = 22.0;
  static const rtbPanelRadius = 20.0;
  static const rtbPanelPaddingH = 22.0;
  static const rtbPanelPaddingV = 18.0;
  static const rtbPanelPaddingCompact = 16.0;
  static const rtbPanelShadowBlur = 22.0;
  static const rtbPanelShadowY = 6.0;
  static const rtbGroupRadius = 16.0;
  static const rtbCellRadius = 12.0;
  static const rtbCellLift = 2.0;
  static const rtbGauge = 4.0;
  static const rtbStatusIcon = 12.0;
  static const rtbPillHeight = 44.0;
  static const rtbDivider = 1.0;
  static const rtbChartLineParent = 2.0;
  static const rtbSegmentRadius = 12.0;
  static const rtbSegmentInset = 4.0;
  static const rtbSegmentShadowBlur = 4.0;
  static const rtbSegmentShadowY = 1.0;

  static const rtbRankMarker = 2.0;
  static const rtbPodiumBadge = 22.0;

  static const rtbPodiumScore = 26.0;

  static const rtbRingStroke = 9.0;

  /// Une carte soulevée au survol : hauteur, flou et décalage de l'ombre.
  static const rtbHoverLift = 3.0;
  static const rtbHoverShadowBlur = 16.0;
  static const rtbHoverShadowY = 6.0;

  static const rtbChipRadius = 999.0;

  // ── Résultats par classe (spec rcl v1) ──
  static const rclRankBadge = 30.0;

  // ── Palmarès (spec rpl v1) ──

  static const rplGoldDot = 7.0;

  /// Domaine sur trois lignes au plus (« Mathématiques, sciences &
  /// technologie »).
  static const rplGridPartHeader = 40.0;

  /// Le filet bleu profond sous l'en-tête de la grille (maquette).
  static const rplGridHeaderRule = 2.0;

  /// L'en-tête d'une branche : nom sur deux lignes et maximum dessous.
  static const rplGridHeader = 60.0;

  static const rplGridFooter = 66.0;
  static const rplGridPlacePhone = 46.0;
  static const rplGridStudentPhone = 118.0;
  static const rplGridMention = 168.0;
  // Palmarès v2 (spec du 23/12/2026).
  static const double rpvState = 44.0;
  static const double rpvStateIcon = 22.0;
  static const double rpvCheck = 18.0;
  static const double rpvCheckIcon = 12.0;
  static const double rpvMedallion = 42.0;
  static const double rpvMedallionIcon = 20.0;
  static const double rpvRibbonEdge = 4.0;
  static const double rpvRibbon = 26.0;
  static const double rpvPlace = 112.0;
  static const double rpvPlaceCompact = 62.0;
  static const double rpvRow = 57.0;
  static const double rpvRowCompact = 48.5;
  static const double rpvSlide = 14.0;
  static const double rpvWatermark = 120.0;
  static const double rpvWatermarkSpacing = 8.0;
  static const double rpvWatermarkAngle = -0.32;
  static const double rpvLockFall = 26.0;
  static const double rpvSheetWidth = 640.0;
  static const double rpvSheetRow = 35.0;
  static const double rpvSheetHead = 33.0;
  static const double rpvSheetTotal = 40.0;
  static const double rpvSheetBar = 140.0;
  static const double rpvSheetPoints = 90.0;
  static const double rpvSheetPercent = 58.0;
  static const double rpvPrizeAvatar = 40.0;
  static const double rpvPrizeCard = 68.0;
  static const double rpvPrizeLift = 4.0;
  static const double rpvCeremonyIcon = 44.0;
  static const double rpvCeremonyTrack = 4.0;
  static const double rpvGridBranch = 74.0;
  static const double rpvGridPercent = 64.0;
  static const double rpvUnrankedRow = 32.0;
  static const double rpvCeremonyStart = 52.0;
  static const double rpvCeremonyFigure = 126.0;

  /// Cérémonie : montée d'un élément (en dp), son grossissement de départ,
  /// et le flou de la lueur dorée des places 1 à 3 (au plus fort).
  static const rplCeremonyRise = 18.0;
  static const rplCeremonyRiseScale = 0.94;
  static const rclSparkWidth = 64.0;
  static const rclSparkHeight = 18.0;
  static const rclSparkDot = 2.5;

  /// Part de la largeur laissée aux noms de la vue Par cours au téléphone.
  /// Le panneau de « Retrouver un élève », plus large que le champ.
  static const rclFinderPanelWidth = 420.0;

  static const rclHeatHoverScale = 1.06;
  static const rclFinderPanelMaxHeight = 420.0;

  /// Le repère de la moitié sur une jauge : largeur et débord.
  static const rtbGaugeMarker = 1.5;
  static const rtbGaugeMarkerOverhang = 3.0;

  static const rtbDash = 5.0;

  /// L'anneau des saisies du ruban : diamètre et trait.
  static const rtbRingSmall = 40.0;
  static const rtbRingSmallStroke = 5.0;

  /// Le halo d'un cours complet : étendue et opacité de départ.
  static const rtbHaloSpread = 12.0;
  static const rtbHaloAlpha = 0.45;

  /// L'amplitude du tremblement d'une case hors barème.
  static const rtbShakeOffset = 5.0;

  /// La montée d'une ligne qui arrive en cascade.
  static const rtbCascadeRise = 8.0;

  /// La bascule Par cours / Par élève : rail, tuile d'icône, icône.
  static const coteModeInset = 4.0;
  static const coteModeRadius = 14.0;
  static const coteModeIconTile = 30.0;
  static const coteModeIconRadius = 8.0;
  static const coteModeIcon = 16.0;

  /// Le bandeau sombre des pages Résultats v2 : une liste, une pastille de
  /// classe ou un bouton à la souris (48 au doigt).
  static const resultsBannerControl = 38.0;
  static const resultsBannerControlRadius = 12.0;
  static const resultsBannerButton = 42.0;
  static const resultsBannerSide = 22.0;

  /// Bascule à rail fin : le rail dessiné est plus bas que sa cible.
  static const resultsSlimRail = 34.0;
  static const resultsSlimInset = 3.0;
  static const resultsBannerGauge = 110.0;
  static const resultsBannerSelectMin = 150.0;
  static const resultsBannerSelectMax = 240.0;

  /// La frise : une case, son filet, le groupe qui la porte.
  static const resultsFriseCell = 84.0;
  static const resultsFriseCellHeight = 56.0;
  static const resultsFriseCellRadius = 10.0;
  static const resultsFriseGauge = 3.0;
  static const resultsFriseIcon = 13.0;
  static const resultsFriseGroupLabel = 30.0;

  /// Le titre du bandeau qui se renouvelle : glissement (part de sa hauteur).
  static const coteTitleSlide = 0.15;

  /// La jauge du % saisi sous le titre du bandeau.
  static const coteBandGauge = 120.0;
  static const coteBandGaugeHeight = 6.0;

  /// Une case de la frise des étapes : trois par trimestre au téléphone.
  static const coteFriseCellMinWidth = 76.0;

  /// Liste des cours (saisie) : la tuile d'icône de l'en-tête.
  static const coteListIconTile = 36.0;
  static const coteListIconRadius = 10.0;

  /// Le filet gauche du cours actif.
  static const coteListActiveRule = 3.0;

  /// Le glissement d'une ligne de cours survolée.
  static const coteListHoverShift = 2.0;

  /// La pastille d'un domaine.
  static const coteListDot = 7.0;

  /// La jauge d'un cours.
  static const coteListGauge = 4.0;

  /// La coche d'un cours complet.
  static const coteListCheck = 20.0;
  static const coteListItemRadius = 10.0;

  /// Le ruban des statistiques de la saisie.
  static const coteRibbonRadius = 16.0;
  static const coteRibbonBlur = 18.0;
  static const coteRibbonShadowY = 4.0;

  /// La hauteur d'un filet entre deux chiffres du ruban.
  static const coteRibbonDivider = 28.0;

  /// La coche verte posée sur une case enregistrée.
  static const coteSavedCheck = 18.0;
  static const coteSavedCheckOffset = 6.0;

  /// La grande case de la saisie par cours.
  static const coteCourseCellRadius = 12.0;
  static const coteCourseCellHeight = 48.0;
  static const coteCourseCellHeightPhone = 50.0;
  static const coteCourseCellWidth = 112.0;

  /// La grille v2 : en-tête, colonnes et largeur mini de l'élève.
  static const coteCourseHeader = 35.0;
  static const coteCourseStatuts = 120.0;
  static const coteCourseStateWide = 240.0;
  static const coteCourseStateWideMin = 800.0;
  static const coteCourseReminder = 108.0;
  static const coteCourseStudentMin = 180.0;

  /// Les cartes de la saisie, la barre collée et l'anneau d'un cours.
  static const coteCardRadius = 16.0;
  static const coteBarHeight = 72.0;
  static const coteBarHeightPhone = 104.0;
  static const coteBarTitleMax = 220.0;

  /// Sur un grand écran, la part de la barre laissée au nom du cours.
  static const coteBarTitleShare = 0.3;
  static const coteBarMark = 38.0;
  static const coteMark = 30.0;
  static const coteMarkStroke = 4.0;
  static const coteMarkCheckRatio = 0.5;
  static const coteFlagBorderAlpha = 0.35;
  static const coteStripTextMax = 200.0;

  /// Les touches, « Case vide suivante », Abs · Disp, « C'est juste ».
  static const coteKeyMin = 22.0;
  static const coteNextEmpty = 34.0;
  static const coteStatutWidth = 44.0;
  static const coteStatutHeight = 30.0;
  static const coteStatutLong = 34.0;
  static const coteConfirmHeight = 26.0;

  /// Un élève à la fois : la grande case, un trait par élève.
  static const coteOneCell = 68.0;
  static const coteOneDash = 6.0;
  static const coteOneDashCurrent = 8.0;
  static const coteOneDashGap = 3.0;

  /// Le message « Note modifiée ».
  static const coteNoticeWidth = 440.0;
  static const coteNoticeRadius = 14.0;

  /// Le n° d'un élève dans la grille de saisie.
  static const coteCourseNumber = 44.0;

  /// La coche du message « cours complet ».
  static const coteCompleteCheck = 24.0;

  /// Le ruban tient sur une ligne, filets compris, au-delà.
  static const coteRibbonOneLineMin = 560.0;

  /// Un panneau qui glisse vers le suivant : part de sa largeur.
  static const rtbSlideShift = 0.04;

  /// Bande de couleur d'une tuile de bandeau Kuba (option `edge`).
  static const kubaBannerTileEdge = 3.0;

  // ─── Finances v2 · encaissement ──────────────────────────────────────────
  /// Le champ « 1 · Cycle » du bandeau, sur une ligne (§04.1 : 200 · 220).
  static const finBillCycleField = 200.0;

  /// Le champ « 2 · Classe ».
  static const finBillLevelField = 220.0;

  /// Le panneau de la saisie assistée : hauteur au plus.
  static const finBillSuggestMaxHeight = 420.0;

  /// Pastille icône d'un en-tête de panneau (« Quel élève… »).
  static const finBillPanelIcon = 40.0;

  /// Liseré gauche d'une carte de cycle.
  static const finBillCycleEdge = 4.0;

  /// Tableau de la liste : largeur au-dessous de laquelle il défile.
  static const finBillTableMinWidth = 720.0;

  /// Les colonnes de la liste (maquette) : nom et classe se partagent la
  /// place libre, les montants et l'œil gardent leur largeur.
  static const finBillColPaid = 138.0;
  static const finBillColLeft = 183.0;
  static const finBillColEye = 50.0;
  static const finBillNameShare = 0.63;
  static const finBillRowInset = 20.0;
  static const finBillRowAvatar = 38.0;
  static const finBillEye = 36.0;

  /// Le compte : boutons du bandeau, bande d'une échéance, montant d'une
  /// tranche, carte soulevée au survol.
  static const finBillButton = 42.0;
  static const finBillBack = 40.0;
  static const finBillDueEdge = 8.0;
  static const finBillInstallmentRow = 39.0;
  static const finBillInstallmentAmount = 80.0;
  static const finBillStateSquare = 23.0;
  static const finBillCardLift = 2.0;
  static const finBillReceiptBadge = 40.0;
  static const finBillLateBadge = 42.0;
  static const finBillPopinWidth = 560.0;
  static const finBillAccountName = 23.0;

  /// Encaissement, tailles de la maquette : le nom au téléphone, la question
  /// de départ (pastille, titre, phrase) et les pastilles du compte.
  static const finBillAccountNameCompact = 19.0;
  static const finBillStartBadge = 42.0;
  static const finBillStartTitle = 17.0;
  static const finBillStartText = 13.0;
  static const finBillCycleArrow = 18.0;
  static const finBillAccountHeadBadge = 38.0;
  static const finBillListHead = 66.0;
  static const finBillArrowNudge = .15;
  static const finBillRise = 10.0;
  static const finBillSuggestRise = 6.0;
  static const finBillSuggestScale = .98;
  static const finBillHeroTitle = 28.0;
  static const finBillFieldRadius = 10.0;

  /// Marge du bandeau de la recherche en plus de celle du bandeau partagé.
  static const finBillHeroInset = 12.0;
  static const finBillDaysPerMonth = 30.44;
  static const finBillFieldOff = .55;
  static const finBillSealFrom = .4;
  static const finBillSealPeak = 1.15;
  static const finBillChipDot = 6.0;
  static const finBillReceiptAmount = 16.5;

  /// Colonnes « Classe », « Déjà payé », « Reste à payer » et l'œil.
  static const finBillColLevel = 220.0;
  static const finBillColMoney = 150.0;
  static const finBillColAction = 64.0;

  /// Carte d'élève (< 760) : les montants s'alignent sous le nom, après la
  /// pastille (40) et son écart (8).
  static const finBillCardIndent = 46.0;

  /// Compte de l'élève : l'avatar du bandeau.
  static const finBillAccountAvatar = 54.0;

  /// Bande de couleur d'une ligne de retard, d'une échéance, d'une carte de
  /// frais (§04, 4 px).
  static const finBillAccountEdge = 4.0;

  /// Carte « prochaine échéance » : largeur au plus.
  static const finBillAccountUpcomingMax = 268.0;

  /// Frise des derniers paiements : point du jour et pastille d'heure.
  static const finBillAccountDayDot = 10.0;
  static const finBillAccountTimeBadge = 40.0;

  /// Pastille d'état d'une tranche (coche, horloge…).
  static const finBillAccountStateIcon = 24.0;

  /// Largeur de carte de frais (à texte ×1) sous laquelle la pastille d'une
  /// tranche passe sous son libellé.
  static const finBillAccountFeeCardInlineMin = 360.0;

  /// Largeur sous laquelle le montant d'un reçu passe sous ses frais.
  static const finBillAccountTileInlineMin = 480.0;

  /// Barre de progression d'une carte de frais.
  static const finBillAccountProgress = 6.0;

  /// Glissement d'ouverture du compte (M3 : 28 px depuis la droite ; M4 :
  /// 40 px depuis le bas, sous 760).
  static const finBillAccountSlideWide = 28.0;
  static const finBillAccountSlideNarrow = 40.0;

  // Finances v2 ▸ encaisser (R5-R9).
  /// Avatar d'un payeur dans « Qui paie ? ».
  static const finCollectPayerAvatar = 36.0;

  /// M8 : la bande d'une tranche cochée.
  static const finCollectEdgeChecked = 6.0;

  /// La pastille numérotée d'une étape.
  static const finCollectStepBadge = 28.0;

  /// Le récapitulatif collé à droite, dès [finCollectSideMin] (spec §4).
  static const finCollectSummaryWidth = 328.0;
  static const finCollectSideMin = 940.0;

  /// Sous cette largeur de carte (÷ échelle du texte), les champs d'une
  /// tranche s'empilent.
  static const finCollectCardInlineMin = 470.0;

  /// Encaisser au pixel (maquette du 23/12) : bandeau, case,
  /// bascule $/FC, champs.
  static const finCollectGap = 14.0;
  static const finCollectHeadPadding = 18.0;
  static const finCollectHeadSide = 22.0;
  static const finCollectBigLine = 1.22;
  static const finCollectStepTitle = 16.0;
  static const finCollectAvatar = 46.0;
  static const finCollectClose = 40.0;
  static const finCollectName = 22.0;
  static const finCollectNameCompact = 18.0;
  static const finCollectCheck = 24.0;
  static const finCollectCheckIcon = 14.0;
  static const finCollectCheckRadius = 7.0;
  static const finCollectCheckFrom = 0.6;
  static const finCollectCheckPeak = 1.2;
  static const finCollectCheckBorder = 1.5;
  static const finCollectBodyIndent = 28.0;
  static const finCollectControl = 41.0;
  static const finCollectControlPad = 3.0;
  static const finCollectLabelRow = 24.0;
  static const finCollectPill = 28.0;
  static const finCollectChipIcon = 11.0;
  static const finCollectBig = 26.0;
  static const finCollectSwapIcon = 20.0;
  static const finCollectHoverLift = 1.0;
  static const finCollectStrong = 13.0;
  static const finCollectButton = 50.0;
  static const finCollectPopinButton = 44.0;
  static const finCollectGradientStop = 0.6;
  static const finCollectDash = 3.0;

  /// Popins de l'encaissement (vérifier, abandonner) et page « Paiement
  /// encaissé ».
  static const finCollectPopinWidth = 520.0;
  static const finCollectAbandonWidth = 440.0;
  static const finCollectPopinMaxPart = 0.92;
  static const finCollectPopinPinnedMin = 420.0;
  static const finCollectPopinAmount = 26.0;
  static const finCollectDoneWidth = 760.0;
  static const finCollectDoneSeal = 56.0;
  static const finCollectDoneTitle = 24.0;

  // ─── Assistant d'inscription v2 ──────────────────────────────────────────

  /// Pastille de la frise, au poste et à la tablette.
  static const asstStepDot = 40.0;

  /// Pastille de la frise sous 760 (cible portée à [minTouchTarget]).
  static const asstStepDotCompact = 32.0;

  static const asstStepGlyph = 18.0;
  static const asstStepGlyphCompact = 16.0;

  /// Étape Pièces : point d'une classe passée, bouton et fichier ajouté
  /// (hauteurs peintes ; la cible reste à [minTouchTarget]).
  static const asstDocDot = 8.0;

  /// Carte d'un écran de l'assistant : filet de couleur et médaillon.
  static const asstCardRail = 5.0;
  static const asstCardMedallion = 44.0;

  /// « Continuer », « Confirmer… » : largeur plancher du bouton principal.
  static const asstFooterPrimaryMin = 168.0;
  static const asstDocButtonHeight = 36.0;
  static const asstDocChipInset = 5.0;
  static const asstDocChipNameMax = 260.0;

  /// Épaisseur du trait entre deux pastilles.
  static const asstStepTrack = 3.0;

  /// Écran de fin : médaillon de réussite, pastille d'un geste.
  static const asstDoneBadge = 76.0;
  static const asstDoneBadgeGlyph = 40.0;

  /// Écran de fin : épaisseur de l'anneau autour de la coche (M10).
  static const asstDoneRingWidth = 2.0;

  /// Assistant (spec v2.1 §6.2) : glissement d'une étape (M2), montée d'un
  /// bloc (M7, M10, M11), anneau de confirmation élargi ×1,9 (M10).
  static const asstStepSlide = 28.0;

  /// Course de l'écran de fin qui part vers la gauche (v2.2 M13).
  static const asstDoneLeaveShift = 48.0;

  /// Frise : la pastille rebondit depuis 40 % de sa taille (M3).
  static const asstStepPopFrom = 0.4;

  /// Contour or doux du focus clavier (Q16).
  static const asstFocusRing = 3.0;
  static const asstBlockRise = 14.0;
  static const asstRingScale = 1.9;

  /// Popin d'alerte : elle entre à 97 % de sa taille (M11).
  static const asstAlertStartScale = 0.97;
  static const asstDoneActionIcon = 40.0;

  /// Fenêtre de sortie : largeur du texte de la carte récapitulative.
  static const asstLeaveSummaryTextMax = 240.0;

  /// Vérifier : hauteur visible des pastilles « Modifier » / « Compléter ».
  static const asstReviewPillHeight = 36.0;

  /// v2.2 : tuile d'icône d'une section dans un écran, et son glyphe.
  static const asstSectionTile = 36.0;
  static const asstSectionGlyph = 18.0;

  /// Largeur d'une colonne d'étape (pastille + libellé) au poste.
  static const asstStepColumn = 120.0;

  /// Halo de la pastille courante.
  static const asstStepHalo = 5.0;
  static const asstStepDoneHalo = 3.0;
  static const asstStepHaloAlpha = 0.18;
  static const asstStepIdleBorder = 1.5;

  // ── Assistant d'inscription v2 : disposition (§04.2) ──
  /// Aperçu du dossier à droite (dès `AppBreakpoints.sideBySideMin`, Q12).
  static const asstPreviewWidth = 330.0;

  /// Carte d'étape seule (bandeau d'aperçu au-dessus) : 820 dp au plus.
  static const asstCardMaxWidth = 820.0;

  /// Fenêtres de l'assistant v2.2 : doublons et « Voir sa classe » (la
  /// comparaison à trois colonnes), puis sortie et suppression.
  static const asstWideDialogMaxWidth = 640.0;
  static const asstDialogMaxWidth = 500.0;

  /// Pied de l'assistant : sous cette place, l'état du brouillon se tait
  /// (spec 360 « Vérifier » : flèche et « Confirmer l'inscription » seuls),
  /// plutôt que de couper « Brouillon » au milieu du mot.
  static const asstFooterSaveStateMin = 88.0;

  /// Carte + aperçu : contenu plafonné à 1240 et centré.
  static const asstContentMaxWidth = 1240.0;

  /// Vignette de l'élève dans l'aperçu (photo ou initiales).
  static const asstPreviewAvatar = 60.0;
  static const asstPreviewAvatarHeight = 72.0;
  static const asstPreviewAvatarCompact = 40.0;

  /// Pastille d'état d'une ligne de l'aperçu.
  static const asstPreviewLineDot = 22.0;
  static const asstPreviewLineLabel = 13.0;

  /// Liseré du haut de l'aperçu sombre et de la barre.
  static const asstPreviewAccent = 3.0;

  /// Liseré d'une carte de choix : épais quand elle est choisie.
  static const asstChoiceBorderOn = 2.0;
  static const asstChoiceBorderOff = 1.0;

  /// Barre de part d'un frais dans le détail de l'année.
  static const asstFeeBarWidth = 180.0;
  static const asstFeeBarHeight = 6.0;
  static const asstFeeAmountMin = 92.0;

  /// Le point de [SaveStateIndicator].
  static const saveStateDot = 8.0;

  // Listes de travail (spec Première inscription v2.1 §6.2).
  /// Une ligne ou un groupe monte de 16 px en arrivant (M1, M2).
  static const listCascadeRise = 16.0;

  /// La barre de la sélection monte de 14 px (M5).
  static const selectionBarRise = 14.0;

  /// Une ligne qui quitte la liste glisse de 28 px vers la droite (Q12).
  static const rowLeaveSlide = 28.0;

  /// Opacité de départ de l'éclat d'une ligne (M6, M7) : la teinte du geste
  /// posée sur la ligne, qui s'estompe jusqu'à zéro.
  static const rowFlashOpacity = 0.12;

  /// Contour or doux du focus clavier d'une ligne ou d'un bouton (M3, M4).
  static const rowFocusRing = 3.0;

  /// Bouton d'action d'une ligne : survol (monte de 1 px), appui (0,94),
  /// l'œil d'une ligne survolée (1,06) (M3, M4).
  static const rowActionHoverLift = 1.0;
  static const rowActionPressScale = 0.94;
  static const rowEyeHoverScale = 1.06;

  /// L'œil d'une ligne ([EteeloRowEyeButton]) : un carré arrondi de 36 dp
  /// dans une cible de 48, son glyphe.
  static const rowEyeSquare = 36.0;
  static const rowEyeIcon = 18.0;
  static const rowActionShadowY = 2.0;

  // Tableaux de bord v2.1 (spec Inscriptions ▸ Tableau de bord §6.2).
  /// Le contenu d'un onglet monte de 12 px (M2).
  static const tabContentRise = 12.0;

  /// Les lignes d'un panneau déplié descendent de 6 px (M3).
  static const discloseRowDrop = 6.0;

  /// La flèche d'une ligne survolée glisse de 4 px (M4).
  static const rowArrowSlide = 4.0;
  static const rowArrowIcon = 16.0;

  /// Les autres barres d'un graphique pâlissent au survol (M5).
  static const chartDimOpacity = 0.4;

  // ---- Kit de mouvement (Claude Design, 17/12/2026) ----
  /// Bloc ou ligne qui monte en apparaissant (= [listCascadeRise]).
  static const motionRiseBlock = 16.0;

  /// Champ, motif, suggestion qui descend en apparaissant.
  static const motionRiseSmall = 6.0;

  /// Survol d'une carte (`EtHoverLift`) et reflet d'un bouton (`EtShine`,
  /// largeur de la bande en part du bouton).
  static const motionHoverLift = 3.0;

  /// L'échelle de départ d'une case qui éclôt (`EtBloom`).
  static const motionBloomFrom = 0.6;
  static const motionLiftBlur = 22.0;
  static const motionLiftShadowY = 8.0;
  static const motionShineWidth = 0.45;

  /// Flou de la page derrière une popin ([EtPopinRoute], à la demande).
  static const motionPopinBlur = 4.0;

  /// Carte de popin qui monte ; feuille montante (sous
  /// [AppBreakpoints.detailCompactMax]).
  static const motionPopinRise = 14.0;
  static const motionSheetRise = 40.0;

  /// La carte d'une popin part de cette échelle.
  static const motionPopinFromScale = 0.97;

  /// Étape ou page qui glisse (= [rowLeaveSlide]).
  static const motionStepSlide = 28.0;

  /// Appui sur une carte (un petit bouton : [rowActionPressScale]).
  static const motionCardPressScale = 0.98;

  /// Rebond d'un compteur : 0,5 → 1,3 (à 55 %) → 1.
  static const motionBumpFrom = 0.5;
  static const motionBumpPeak = 1.3;
  static const motionBumpPeakAt = 0.55;

  /// Pulsation d'une cible : 1 → 1,08 → 0,98 → 1.
  static const motionPulsePeak = 1.08;
  static const motionPulseDip = 0.98;

  /// Tremblement d'une erreur (dp, aller-retour).
  static const motionShakeOffsets = <double>[0, -6, 6, -4, 3, 0];

  /// Halo : l'anneau s'élargit jusqu'à [motionHaloSpread], opacité de départ
  /// [motionHaloOpacity].
  static const motionHaloSpread = 16.0;
  static const motionHaloOpacity = 0.55;
  static const motionHaloRadius = 16.0;

  /// Confirmation tenue : tampon, trait, espacements ; le tampon part de
  /// 0,4 et −12°, dépasse à 1,12 et +3°.
  static const motionStampSize = 64.0;
  static const motionStampStroke = 4.0;
  static const motionStampFrom = 0.4;
  static const motionStampPeak = 1.12;
  static const motionStampTurnFrom = -12.0;
  static const motionStampTurnPeak = 3.0;
  static const motionStampGap = 14.0;
  static const motionStampSubGap = 4.0;

  /// Vol vers le panier : pastille, élan, hauteur de l'arc, arrivée.
  static const motionFlyChip = 44.0;
  static const motionFlyLift = 18.0;
  static const motionFlyArc = 120.0;
  static const motionFlyTargetInset = 28.0;

  /// Contour du focus clavier d'un élément pressable (= [rowFocusRing]).
  static const motionFocusRing = 3.0;
  static const motionPressableRadius = 14.0;

  // ─── Finances v2 · frais et échéances (spec fin-bareme) ──────────────────
  /// Titre du bandeau (Lora), poste puis téléphone.
  static const finFeesBannerTitle = 28.0;
  static const finFeesBannerTitleCompact = 24.0;

  /// La carte blanche Cycle / Classe du bandeau.
  static const finFeesSelectorsMaxWidth = 470.0;

  /// Repères du bandeau : liseré gauche, icône, valeur, flèche, hauteur.
  static const finFeesMarkerFilet = 3.0;
  static const finFeesMarkerIcon = 14.0;
  static const finFeesMarkerValue = 20.0;
  static const finFeesMarkerArrow = 14.0;
  static const finFeesMarkerMinHeight = 86.0;

  /// Carte d'un frais : liseré, soulèvement au survol (M2) et son ombre.
  static const finFeesCardFilet = 4.0;
  static const finFeesCardLift = 3.0;
  static const finFeesCardShadowBlur = 16.0;
  static const finFeesCardShadowY = 6.0;
  static const finFeesEditIcon = 16.0;
  static const finFeesPillPadV = 2.0;

  /// Demi-tour du chevron (M8), en tours.
  static const finFeesChevronHalfTurn = 0.5;

  /// Ligne d’échéance : pastille de rang, hauteur ; sous
  /// [finFeesInstallmentStackMax] la date passe sur sa propre ligne (Q6).
  static const finFeesRankBadge = 24.0;
  static const finFeesInstallmentMinHeight = 42.0;
  static const finFeesInstallmentStackMax = 340.0;

  /// Mesures relevées sur la maquette (échelle 1) : dessin des boutons (la
  /// cible reste de 48), bascule des vues, crayon, chevron, lignes, pavés.
  static const finFeesBannerInset = 12.0;
  static const finFeesBannerInsetV = 8.0;
  static const finFeesBannerButton = 42.0;
  static const finFeesTabHeight = 42.0;
  static const finFeesTabPadH = 18.0;
  static const finFeesTabInset = 5.0;
  static const finFeesTabGap = 4.0;
  static const finFeesMarkerFiletInset = 10.0;
  static const finFeesMarkerGap = 10.0;
  static const finFeesPanelIcon = 34.0;
  static const finFeesPanelGlyph = 18.0;
  static const finFeesPanelButton = 34.0;
  static const finFeesPanelRule = 1.0;
  static const finFeesPanelRuleStop = 0.7;
  static const finFeesPencil = 36.0;
  static const finFeesChevron = 18.0;
  static const finFeesRowGap = 3.0;
  static const finFeesAmountColumn = 78.0;
  static const finFeesDotRing = 2.0;
  static const finFeesDotIdle = 14.0;
  static const finFeesDotIdleRing = 3.0;
  static const finFeesEntryShift = 4.0;
  static const finFeesSegment = 28.0;
  static const finFeesFeeDotRadius = 3.0;
  static const finFeesMarkerValueCompact = 17.0;
  static const finFeesPanelPad = 22.0;
  static const finFeesRailDot = 16.0;
  static const finFeesFeeName = 14.5;
  static const finFeesEntryName = 13.5;
  static const finFeesBannerTop = 5.0;
  static const finFeesFirstColumnShare = 1.5;

  /// Comparaison : largeur d'une classe sans repli du total, puis la plus
  /// petite où il se replie sur deux lignes ; en dessous, le tableau défile.
  static const finFeesCompareColumn = 140.0;
  static const finFeesCompareColumnMin = 100.0;
  static const finFeesChipClose = 14.0;
  static const finFeesCellLift = 2.0;
  static const finFeesHeadCloseGlyph = 18.0;
  static const finFeesSegmentInset = 3.0;
  static const finFeesCompareRow = 35.0;
  static const finFeesCompareHead = 31.0;
  static const finFeesCompareTint = 0.07;
  static const finFeesCompareTotalTint = 0.1;
  static const finFeesCycleHeadTint = 0.13;
  static const finFeesCycleHeadStop = 0.7;
  static const finFeesCellRadius = 8.0;
  static const finFeesEditorButton = 44.0;
  static const finFeesEditorSwitch = 40.0;
  static const finFeesEditorTitle = 20.0;
  static const finFeesEditorClose = 36.0;

  /// L'état vide du panneau des frais.
  static const finFeesEmptyMinHeight = 260.0;

  /// Échéancier : frise (largeur, filet, points), pavé de date, puce du
  /// frais, opacité des échéances des autres frais au survol (M2).
  static const finFeesRailWidth = 22.0;
  static const finFeesTrackWidth = 2.0;
  static const finFeesDotNext = 23.0;
  static const finFeesDotNextRing = 6.0;
  static const finFeesDateTile = 44.0;
  static const finFeesFeeDot = 9.0;
  static const finFeesFadedOpacity = 0.3;

  /// Où la page amène un élément retrouvé (M3) : un peu sous le haut.
  static const finFeesFindAlignment = 0.2;

  /// Tableaux (comparaison, grille) : hauteur d’une ligne, voile de
  /// la teinte du cycle (survol M7, colonne de la classe affichée).
  static const finFeesGridRowHeight = 54.0;
  static const finFeesCycleWashAlpha = 0.08;
  static const finFeesCycleDot = 12.0;

  /// Le message vert monte de 10 px (M6) ; le contenu d'une vue aussi (M1).
  static const finFeesNoticeRise = 10.0;

  /// Fenêtre d'un frais : largeur, pastille d'en-tête, hauteur où le pied
  /// reste épinglé, décalage d'une ligne sous les libellés, puce de classe.
  static const finFeesEditorMaxWidth = 640.0;
  static const finFeesEditorLeading = 40.0;
  static const finFeesEditorMinPinned = 420.0;
  static const finFeesEditorLabelOffset = 26.0;
  static const finFeesChipDot = 8.0;

  // ── Finances v2 · tableau de bord ──────────────────────────────────────────

  /// `CycleBarChart(showBelowAxis)` : la zone sous l'axe garde au moins cette
  /// part de la hauteur au-dessus, pour qu'une petite annulation se voie.
  static const double chartBelowAxisMinShare = 0.12;

  /// La place d'un montant posé au sommet d'une barre : le texte, et l'écart
  /// de 16 dp que fl_chart laisse au-dessus de la barre.
  static const double chartBarLabelHeight = 34.0;

  /// Une tuile du bandeau : hauteur plancher (jamais fixe), filet de couleur.
  static const double finDashTileMinHeight = 112.0;
  static const double finDashTileAccent = 3.0;

  /// Le survol d'une tuile la soulève, sa flèche glisse (M2).
  static const double finDashTileHoverRise = 3.0;
  static const double finDashTileArrowSlide = 4.0;

  /// Le graphique d'une caisse (C).
  static const double finDashRhythmHeight = 180.0;

  /// La barre d'une rubrique (D).
  static const double finDashShareBarHeight = 8.0;

  /// Les pastilles de couleur devant une rubrique ou une légende.
  static const double finDashDot = 8.0;

  /// L'avatar d'un élève dans « Derniers encaissements ».
  static const double finDashAvatar = 40.0;

  /// Le journal (table) : largeur minimale et colonnes (élève, perçu le,
  /// reçu, réglé, perçu, œil).
  static const double finDashJournalMinWidth = 880.0;

  /// Largeurs en dp ; l'élève prend le reste (`null`).
  /// L'élève et « Réglé » se partagent le reste (`null`) : les étiquettes
  /// s'y rangent côte à côte, comme la maquette.
  static const List<double?> finDashJournalWidths = [
    null,
    104.0,
    150.0,
    null,
    130.0,
    64.0,
  ];

  /// L'avatar d'un élève dans une ligne du journal ou des derniers
  /// encaissements.
  static const double finDashRowAvatar = 34.0;

  /// La pastille carrée d'une rubrique sur une étiquette « Réglé ».
  static const double finDashPillDot = 6.0;
  static const double finDashPillDotRadius = 1.5;

  /// Le téléphone devant « Airtel Money », l'horloge devant l'heure.
  static const double finDashMethodIcon = 12.0;

  /// La colonne du montant des derniers encaissements, alignée à droite.
  static const double finDashLatestAmountWidth = 120.0;

  /// Les champs du journal sur une ligne : la recherche, plus large, puis
  /// Devise, Classe et Rubrique jusqu'au bord (maquette : 400 / 222).
  static const int finDashSearchFlex = 9;
  static const int finDashFilterFlex = 5;

  /// Une fiche du journal sous 760 : l'élève, puis au plus 2/5 pour le
  /// montant (« converti · taux 2 850 » se replie au lieu de déborder).
  static const int finDashCardInfoFlex = 3;
  static const int finDashCardAmountFlex = 2;

  /// Le liseré gauche d'un point « À traiter ».
  static const double finDashPointAccent = 3.0;

  /// Finances ▸ Tableau de bord : sous cette largeur, un point « À traiter »
  /// ne garde que la flèche de son action.
  static const double finDashPointArrowMax = 330.0;

  /// Le carré d'une rubrique, et l'épaisseur des barres « Part des dollars ».
  static const double finDashShareDotRadius = 2.5;
  static const double finDashSplitBarHeight = 10.0;

  /// La place d'un libellé de jour sous le rythme, et leur nombre au plus.
  static const double finDashRhythmLabelPitch = 56.0;
  static const int finDashRhythmLabelsMin = 5;
  static const int finDashRhythmLabelsMax = 12;

  /// Le coin des barres du rythme, et la hauteur d'une petite annulation :
  /// sous le poids d'un gros jour, elle tomberait sous le pixel.
  static const double finDashRhythmBarRadius = 3.0;
  static const double finDashRhythmBarMin = 4.0;

  /// La liste montre son ancienne page à 35 % pendant la relecture (M4).
  static const double finDashJournalFadedOpacity = 0.35;

  // ── Fiche du reçu et aperçu du ticket (maquette du 23/12) ──────────────────

  static const double finReceiptWidth = 486.0;
  static const double finReceiptMaxHeight = 650.0;
  static const double finReceiptMaxPart = 0.92;
  static const double finReceiptInset = 14.0;
  static const double finReceiptGap = 11.0;
  static const double finReceiptHeadH = 18.0;
  static const double finReceiptAvatar = 40.0;
  static const double finReceiptClose = 32.0;
  static const double finReceiptButton = 40.0;
  static const double finReceiptSmallButton = 36.0;
  static const double finReceiptIcon = 14.0;
  static const double finReceiptButtonIcon = 15.0;
  static const double finReceiptDotRadius = 2.0;
  static const double finReceiptEdge = 4.0;
  static const double finReceiptStrike = 1.0;
  static const double finReceiptAccountMin = 380.0;

  /// Le halo coloré en haut à droite de l'en-tête (vert, rouge une fois
  /// annulé).
  static const double finReceiptHaloRadius = 1.4;

  static const double finReceiptPreviewWidth = 1098.0;
  static const double finReceiptPreviewHeight = 678.0;
  static const double finReceiptPreviewMaxPart = 0.96;
  static const double finReceiptPreviewSide = 280.0;
  static const double finReceiptPreviewHead = 63.0;
  static const double finReceiptPreviewIcon = 38.0;
  static const double finReceiptPreviewTop = 29.0;
  static const double finReceiptZoomButton = 27.0;
  static const double finReceiptFormatIcon = 31.0;
  static const double finReceiptSwitchWidth = 34.0;
  static const double finReceiptSwitchHeight = 19.0;
  static const double finReceiptSwitchPad = 2.0;
  static const double finReceiptHaloSpread = 3.0;

  /// Le papier de l'aperçu à 100 %. Plus large que sur la maquette (272) : le
  /// vrai ticket compte 48 colonnes au lieu de 39, à la même taille de texte.
  static const double finReceiptPaper = 328.0;

  /// La page A4 à 100 % : elle se règle sur la place, sans dépasser ceci.
  static const double finReceiptSheetPaper = 595.0;
  static const double finReceiptDotStep = 14.0;
  static const double finReceiptDotSize = 1.0;

  // --- Résultats ▸ Tableau de bord v2 (maquette du 2026-12-23) ---
  static const double rdSide = 28.0;
  static const double rdHeroTop = 6.0;
  static const double rdHeroButton = 42.0;
  static const double rdHeroGap = 18.0;
  static const double rdFriseGroupRadius = 14.0;
  static const double rdFriseCellRadius = 10.0;
  static const double rdFriseCellHeight = 54.0;
  static const double rdFriseGap = 10.0;
  static const double rdFriseCellGap = 6.0;
  static const double rdFriseInset = 7.0;
  static const double rdFriseHead = 24.0;
  static const double rdFriseCellPad = 10.0;
  static const double rdFriseYear = 90.0;
  static const double rdFriseCellMin = 64.0;
  static const double rdFriseIcon = 12.0;
  static const double rdTileRadius = 14.0;
  static const double rdTilePad = 14.0;
  static const double rdTileGauge = 5.0;
  static const double rdTabInset = 6.0;
  static const double rdTabHeight = 46.0;
  static const double rdTabPad = 18.0;
  static const double rdTabRadius = 12.0;
  static const double rdTabIcon = 18.0;
  static const double rdTabGap = 9.0;
  static const double rdCardRadius = 18.0;
  static const double rdPanelPad = 22.0;
  static const double rdFilterPad = 10.0;
  static const double rdFilterHeight = 40.0;
  static const double rdFilterRadius = 12.0;
  static const double rdFilterCycle = 190.0;
  static const double rdFilterLevel = 210.0;
  static const double rdMedallion = 34.0;
  static const double rdMedallionRadius = 10.0;
  static const double rdMedallionIcon = 18.0;
  static const double rdRing = 120.0;
  static const double rdRingCompact = 104.0;
  static const double rdRingStroke = 12.0;
  static const double rdRingClass = 108.0;
  static const double rdRingClassStroke = 11.0;
  static const double rdRingLevel = 48.0;
  static const double rdRingLevelStroke = 5.0;
  static const double rdRingLevelCompact = 44.0;
  static const double rdRingDialog = 70.0;
  static const double rdRingDialogStroke = 8.0;
  static const double rdSummaryBar = 14.0;
  static const double rdSummaryBarGap = 4.0;
  static const double rdSummaryBarJoin = 2.0;
  static const double rdFigureRadius = 14.0;
  static const double rdLevelHead = 76.0;
  static const double rdLevelCells = 220.0;
  static const double rdLevelCell = 22.0;
  static const double rdLevelCellMin = 34.0;
  static const double rdLevelCellRadius = 6.0;
  static const double rdRowHeight = 58.0;
  static const double rdRowName = 146.0;
  static const double rdRowState = 130.0;
  static const double rdRowGauge = 166.0;
  static const double rdRowGaugeHeight = 8.0;
  static const double rdRowPercent = 54.0;
  static const double rdRowEye = 36.0;
  static const double rdRowEyeRadius = 10.0;
  static const double rdRowEyeIcon = 17.0;
  static const double rdRowEdge = 3.0;
  static const double rdStateIcon = 13.0;
  static const double rdDotSmall = 7.0;
  static const double rdClassEdge = 5.0;
  static const double rdDialogWidth = 680.0;
  static const double rdDialogMaxHeight = 704.0;
  static const double rdDialogRadius = 24.0;
  static const double rdDialogClose = 38.0;
  static const double rdDialogMargin = 48.0;
  static const double rdHandleWidth = 40.0;
  static const double rdHandleHeight = 4.0;
  static const double rdCourseGauge = 130.0;
  static const double rdCourseGaugeCompact = 92.0;
  static const double rdCourseGaugeHeight = 6.0;
  static const double rdCourseEdge = 3.0;
  static const double rdChipAvatar = 20.0;
  static const double rdStudentAvatar = 34.0;
  static const double rdGlowAlpha = 0.4;
  static const double rdFigureMin = 84.0;
  static const double rdStatMedallion = 38.0;
  static const double rdStatColumnGap = 26.0;
  static const double rdRateWidth = 266.0;
  static const double rdRateStroke = 24.0;
  static const double rdRateTick = 28.0;
  static const double rdTileStat = 88.0;
  static const double rdSplitHeight = 32.0;
  static const double rdSplitGap = 3.0;
  static const double rdSplitDot = 10.0;
  static const double rdSplitCount = 36.0;
  static const double rdShareHeight = 31.0;
  static const double rdShareBar = 8.0;
  static const double rdShareValue = 50.0;
  static const double rdCurveHeight = 92.0;
  static const double rdCurveDot = 5.0;
  static const double rdRankRow = 57.0;
  static const double rdRankMedal = 30.0;
  static const double rdRankBar = 104.0;
  static const double rdRankBarHeight = 9.0;
  static const double rdRankDelta = 54.0;
  static const double rdRankRate = 92.0;
  static const double rdPodiumLift = 20.0;
  static const double rdPodiumAvatar = 60.0;
  static const double rdPodiumAvatarSmall = 42.0;
  static const double rdPodiumAvatarSmallFirst = 48.0;
  static const double rdPodiumLiftSmall = 11.0;
  static const double rdListPercent = 48.0;
  static const double rdListDelta = 62.0;
  static const double rdPodiumAvatarFirst = 72.0;
  static const double rdPodiumRing = 3.0;
  static const double rdPodiumBadge = 24.0;
  static const double rdNextRow = 48.0;
  static const double rdNextRank = 36.0;
  static const double rdNextAvatar = 30.0;
  static const double rdAlertHeight = 154.0;
  static const double rdListWidth = 600.0;
  static const double rdTrackDot = 33.0;
  static const double rdTrackSlot = 42.0;
  static const double rdTrackLine = 3.0;
  static const double rdTrackRailMin = 5.0;
  static const double rdTrackHalo = 4.0;
  static const double rdClosePanel = 290.0;
  static const double rdCloseRing = 92.0;
  static const double rdCloseRingStroke = 9.0;
  static const double rdCloseCard = 125.0;
  static const int rdCloseCardsPerRow = 6;
  static const double rdCloseGauge = 4.0;
  static const double rdStepAvatar = 58.0;
  static const double rdStepAvatarCompact = 44.0;
  static const double rdStepBadge = 28.0;
  static const double rdCloseDialog = 560.0;
  static const double rdReopenDialog = 520.0;
  static const double rdListRank = 44.0;
  static const double rdHeroLoading = 300.0;

  // Résultats ▸ Résultats par classe v2 : mesures relevées sur la maquette.
  static const double rcvFinder = 276.0;
  static const double rcvFinderHeight = 44.0;
  static const double rcvSelect = 156.0;
  static const double rcvLandmark = 78.0;
  static const double rcvLandmarkAvatar = 44.0;
  static const double rcvFilterChip = 34.0;
  static const double rcvSearch = 240.0;
  static const double rcvSearchHeight = 38.0;
  static const double rcvHead = 33.0;
  static const double rcvMedal = 34.0;
  static const double rcvMedalCompact = 32.0;
  static const double rcvRank = 70.0;
  static const double rcvAvatar = 36.0;
  static const double rcvScore = 78.0;
  static const double rcvSpark = 72.0;
  static const double rcvEvolution = 94.0;
  static const double rcvBarHeight = 8.0;
  static const double rcvPercent = 54.0;
  static const double rcvPercentCompact = 44.0;
  static const double rcvTickBold = 18.0;
  static const double rcvTickThin = 14.0;
  static const double rcvCourseRow = 60.0;
  static const double rcvCourseGap = 9.0;
  static const double rcvCourseName = 226.0;
  static const double rcvCourseBar = 10.0;
  static const double rcvCourseScore = 108.0;
  static const double rcvCourseShare = 126.0;
  static const double rcvHeatRow = 30.0;
  static const double rcvHeatName = 230.0;
  static const double rcvHeatNameCompact = 150.0;
  static const double rcvHeatColumn = 62.0;
  static const double rcvHeatCellWidth = 46.0;
  static const double rcvHeatCellHeight = 25.0;
  static const double rcvHeatCellRadius = 7.0;
  static const double rcvHeatScale = 1.1;
  static const double rcvSheetWidth = 820.0;
  static const double rcvSheetAvatar = 60.0;
  static const double rcvSheetRing = 68.0;
  static const double rcvSheetChart = 84.0;
  static const double rcvSheetBar = 38.0;
  static const double rcvSheetLine = 48.0;
  static const double rcvSheetCourse = 25.0;
  static const double rcvSheetCourseName = 128.0;

  // ── Résultats ▸ Bulletins v2 (`bu2`) ──────────────────────────────────────
  static const double buStep = 112.0;
  static const double buStepExam = 148.0;
  static const double buStepHeight = 72.0;
  static const double buStepTag = 14.0;
  static const double buStepTagInset = 9.0;
  static const double buStepLift = 3.0;
  static const double buStepIcon = 14.0;
  static const double buSealSpread = 14.0;
  static const double buSealScale = 1.18;
  static const double buPill = 20.0;
  static const double buPillIcon = 12.0;
  static const double buGauge = 10.0;
  static const double buBigNumber = 34.0;
  static const double buStudentName = 170.0;
  static const double buRow = 55.0;
  static const double buHead = 44.0;
  static const double buPlace = 58.0;
  static const double buPercent = 60.0;
  static const double buNumber = 178.0;
  static const double buAvatar = 32.0;
  static const double buCheck = 18.0;
  static const double buCheckBox = 34.0;
  static const double buPreview = 640.0;
  static const double buPreviewSeal = 40.0;
  static const double buPreviewCourse = 160.0;
  static const double buSealDialog = 580.0;
  static const double buNavButton = 38.0;

  // ── Résultats ▸ Documents v2 ──────────────────────────────────────────────
  static const double docCardRadius = 22.0;
  static const double docStepPad = 20.0;
  static const double docStepBadge = 30.0;
  static const double docKindRadius = 16.0;
  static const double docKindIconBox = 34.0;
  static const double docKindCheck = 20.0;
  static const double docCellGap = 10.0;
  static const double docSuggestionIcon = 40.0;
  static const double docSuggestionHeight = 68.0;
  static const double docScopeRow = 36.0;
  static const double docSelectCycle = 190.0;
  static const double docSelectLevel = 200.0;
  static const double docSelectClassroom = 150.0;
  static const double docPeriodHeight = 36.0;
  static const double docPeriodTerm = 160.0;
  static const double docPeriodTermCompact = 130.0;
  static const double docPeriodCell = 64.0;
  static const double docPreviewWidth = 358.0;
  static const double docPreviewTile = 62.0;
  static const double docStateBox = 30.0;
  static const double docStateDetailMax = 220.0;
  static const double docStateClass = 50.0;
  static const double docCtaHeight = 50.0;
  static const double docCtaRadius = 14.0;
  static const double docCtaLift = 2.0;
  static const double docCtaPressed = 0.98;
  static const double docProgressBar = 10.0;
  static const double docProgressStripe = 14.0;
  static const double docRowIcon = 40.0;
  static const double docRowHeight = 65.0;
  static const double docRowEye = 36.0;
  static const double docRowDate = 150.0;
  static const double docRowPill = 120.0;
  static const double docFilterWidth = 220.0;
  static const double docSearchWidth = 260.0;
  static const double docDetailWidth = 560.0;
  static const double docDetailIcon = 52.0;
  static const double docDetailLabel = 84.0;
  static const double docFlightSize = 40.0;
  static const double docStickyTop = 13.0;
  // ── Dépenses v2 (registre) ────────────────────────────────────────────
  /// Relevés sur la maquette du 18 décembre 2026, au pixel.
  static const double depHeroTop = 8.0;
  static const double depHeroTextMax = 640.0;

  /// À partir de cette largeur, le bouton du bandeau tient à droite du titre.
  static const double depHeroBeside = 480.0;
  static const double depFilterMenuMax = 190.0;
  static const double depSearchHeight = 44.0;
  static const double depFilterRow = 640.0;
  static const double depReminderRow = 700.0;
  static const double depHeroFoot = 20.0;
  static const double depBlockGap = 18.0;
  static const double depHeroAction = 44.0;
  static const double depSegment = 32.0;
  static const double depSegmentPad = 3.0;
  static const double depSegmentTray = 40.0;
  static const double depTilePadH = 18.0;
  static const double depPeriodIcon = 13.0;
  static const double depTileIcon = 14.0;
  static const double depPillButton = 34.0;
  static const double depReminderTile = 34.0;
  static const double depReminderMedallion = 30.0;
  static const double depDaysHead = 37.0;
  static const double depDaysHeadStacked = 60.0;
  static const double depTileMinHeight = 96.0;
  static const double depTileHoverRise = 3.0;
  static const double depTileEdge = 3.0;
  static const double depFilterHeight = 42.0;
  static const double depFilterMenuWidth = 260.0;
  static const double depFilterMenuWideWidth = 320.0;
  static const double depFilterMenuMaxHeight = 420.0;
  static const double depStatusDot = 8.0;
  static const double depDayTile = 36.0;

  /// Le retrait des lignes et des filtres du journal des sorties.
  static const double depFlowPadH = 18.0;
  static const double depDayChevron = 24.0;
  static const double depDayTypeIcon = 16.0;
  static const double depDayTypeGlyph = 11.0;
  static const double depDayBarWidth = 70.0;
  static const double depDayBarHeight = 6.0;
  static const double depRowEdge = 3.0;
  static const double depRowMedallion = 38.0;
  static const double depRowTypeIcon = 24.0;
  static const double depTrackDot = 8.0;
  static const double depTrackLink = 12.0;
  static const double depRowDrop = -6.0;
  static const double depRowActionSize = 48.0;
  static const double depRowActionFace = 34.0;
  static const double depRowActionIcon = 16.0;
  static const double depRowIdleActions = 0.55;
  static const int depColExpense = 34;
  static const int depColType = 17;
  static const int depColAmount = 13;
  static const int depColCircuit = 16;
  static const int depColActions = 20;
  static const double depPayMaxWidth = 560.0;
  static const double depSheetEdge = 3.0;
  static const double depSheetThumb = 56.0;
  static const double depTabsTray = 56.0;
  static const double depTabsPill = 44.0;
  static const double depTdbHeadIcon = 34.0;
  static const double depTdbHeadGlyph = 18.0;
  static const double depTdbCardPad = 14.0;
  static const double depTdbSourceIcon = 28.0;
  static const double depTdbMarkIcon = 36.0;
  static const double depTdbFamilyIcon = 32.0;
  static const double depDialogMinPinned = 420.0;
  static const double depDayRow = 57.0;
  static const double depRowButton = 36.0;
  static const double depMedallionIcon = 20.0;
  static const double depVoucherThumb = 64.0;
  static const double depFormThumb = 46.0;
  static const double depFormMaxWidth = 620.0;
  static const double depDialogPad = 22.0;
  static const double depDialogClose = 38.0;
  static const double depDialogCloseIcon = 18.0;
  static const double depDialogButton = 40.0;
  static const double depDialogButtonIcon = 16.0;
  static const double depSheetMedallion = 46.0;
  static const double depSheetMaxWidth = 660.0;
  static const double depSheetBar = 4.0;
  static const double depSheetLabelWidth = 150.0;
  static const double depPaySourceStack = 420.0;
  // Validations : une ligne tranchée tient sa teinte avant de glisser.
  static const double depLeaveHold = 0.35;
  static const double depLeaveVeil = 0.92;
  static const double depVisaCardMin = 440.0;
  static const double depQueueAgeWidth = 168.0;

  /// Sous cette largeur, « Signaler » tient en une icône sur la carte à viser.
  static const double depVisaActionsMin = 300.0;

  /// Dépenses salariales : une carte d'ordre par colonne d'au moins 340, la
  /// barre des modes, les fenêtres.
  static const double depOrderCardMin = 340.0;
  static const double depSalaryBar = 6.0;
  static const double depMonthCardMin = 220.0;
  static const double depOrderProgressWidth = 260.0;
  static const double depOrderDialogWidth = 780.0;
  static const double depAgentDialogWidth = 620.0;
  static const double depFlowDialogWidth = 520.0;

  // Dépenses ▸ Tableau de bord v2.
  static const double depTdbChartHeight = 190.0;
  static const double depTdbAxisWidth = 44.0;
  static const double depTdbChartHeadroom = 22.0;
  static const double depTdbLabelRow = 26.0;
  static const double depTdbBarFill = 0.56;
  static const double depTdbGhostFill = 0.78;
  static const double depTdbBarRadius = 3.0;
  static const double depTdbValueLabelMin = 34.0;
  static const double depTdbTooltipWidth = 214.0;
  static const double depTdbLine = 2.5;
  static const double depTdbDot = 4.0;
  static const double depTdbShareBar = 8.0;
  static const double depTdbSplitBar = 12.0;
  static const double depTdbSkeletonPanel = 220.0;

  // Agenda & Horaires v2 : le bandeau et les bascules des trois écrans.
  static const double agendaHeroSide = 28.0;
  static const double agendaHeroTop = 8.0;
  static const double agendaHeroGlow = 220.0;
  static const double agendaActionHeight = 40.0;
  static const double agendaActionIcon = 16.0;
  static const double agendaRing = 44.0;
  static const double agendaRingStroke = 5.0;
  static const double agendaTileGap = 6.0;
  static const double agendaTilePad = 16.0;
  static const double agendaTilePadNarrow = 12.0;
  static const double agendaTilePadV = 10.0;
  static const double agendaTileRadius = 16.0;
  static const double agendaTileIcon = 14.0;

  /// La première tuile est plus large que les autres (maquette 292 / 248).
  static const int agendaTileLeadFlex = 47;
  static const int agendaTileFlex = 40;
  static const double agendaSegmentPad = 4.0;
  static const double agendaSegmentHeight = 34.0;
  static const double agendaSegmentRadius = 10.0;
  static const double agendaSegmentRailRadius = 14.0;
  static const double agendaSegmentIcon = 14.0;
  static const double agendaSegmentCount = 18.0;

  // Calendrier d'une année v2.
  static const double agdYearTrackWidth = 360.0;
  static const double agdYearTrackMinWidth = 200.0;

  /// La ligne d'état du bandeau (pastilles et publication) garde cette place
  /// avant que la barre des semaines ne prenne le reste.
  static const double agdYearStateWidth = 563.0;
  static const double agdYearTrackHeight = 7.0;
  static const double agdYearTrackMark = 11.0;
  static const double agdYearTrackMarkWidth = 2.0;
  static const double agdYearToolsRadius = 20.0;
  static const double agdYearToolsPad = 14.0;
  static const double agdYearNavLabelMin = 118.0;
  static const double agdYearSideWidth = 290.0;
  static const double agdYearKeyDash = 3.0;
  static const double agdYearKeyGap = 2.0;
  static const double agdYearKeyStroke = 1.2;
  static const double agdYearAddPillIcon = 11.0;
  static const double agdYearDayCard = 48.0;
  static const double agdYearDayCardHeight = 60.0;
  static const double agdYearDayDot = 5.0;
  static const double agdYearDayMedallion = 34.0;
  static const double agdYearDayMedallionIcon = 17.0;
  static const double agdYearUnderlineDepth = 5.0;
  static const double agdYearSkeletonHero = 286.0;
  static const double agdYearSkeletonPill = 100.0;
  static const double agdYearSkeletonShort = 0.4;
  static const double agdYearSkeletonLong = 0.7;
  static const double agdYearSkeletonView = 480.0;

  // Agenda ▸ Calendriers scolaires v2 : bandeau, frise, cartes, fenêtres.
  static const double agdCalYearLineStackMax = 440.0;
  static const double agdCalYearLineRowMin = 680.0;
  static const double agdCalTileMin = 168.0;
  static const double agdCalPad = 20.0;
  static const double agdCalPadNarrow = 14.0;
  static const double agdCalMedallion = 34.0;
  static const double agdCalMedallionIcon = 18.0;
  static const double agdCalArrow = 36.0;
  static const double agdCalArrowIcon = 18.0;
  static const double agdCalTodayWidth = 110.0;
  static const double agdCalTodayWidthNarrow = 92.0;
  static const double agdCalStep = 236.0;
  static const double agdCalStepNarrow = 210.0;
  static const double agdCalStepGap = 10.0;
  static const double agdCalRail = 32.0;
  static const double agdCalRailLine = 2.0;
  static const double agdCalRailDash = 5.0;
  static const double agdCalNode = 14.0;
  static const double agdCalNodeStroke = 3.0;
  static const double agdCalNodeInset = 18.0;
  static const double agdCalTodayHalo = 24.0;
  static const double agdCalTodayRing = 18.0;
  static const double agdCalTodayDot = 10.0;
  static const double agdCalCount = 20.0;
  static const double agdCalSectionPart = 0.4;
  static const double agdCalCardMin = 300.0;
  static const double agdCalPillIcon = 13.0;
  static const double agdCalPillV = 3.0;
  static const double agdCalStepBar = 4.0;
  static const double agdCalYearTile = 66.0;
  static const double agdCalYearMedallion = 40.0;
  static const double agdCalNewWidth = 520.0;
  static const double agdCalDuplicateWidth = 500.0;
  static const double agdCalPopinMaxPart = 0.92;

  /// Sous cette hauteur, toute la fenêtre défile avec son en-tête.
  static const double agdCalPopinPinnedMin = 420.0;
  static const double agdCalFrameSkeleton = 210.0;
  static const double agdCalEmptyTextMax = 400.0;
  static const double agdCalErrorTextMax = 430.0;

  // Emploi du temps v2 (agdTt).
  static const double agdTtSearchWidth = 272.0;
  static const double agdTtLabelWidth = 64.0;
  static const double agdTtDot = 8.0;
  static const double agdTtChipHeight = 36.0;
  static const double agdTtResultsMaxHeight = 320.0;
  static const double agdTtStepButton = 34.0;
  static const double agdTtStepIcon = 18.0;
  static const double agdTtBarButton = 40.0;
  static const double agdTtTile = 36.0;
  static const double agdTtEdge = 4.0;
  static const double agdTtSuspendedHatchGap = 14.0;
  static const double agdTtSuspendedHatchStroke = 6.0;
  static const double agdTtSuspendedVeil = 0.12;
  static const double agdTtSuspendedText = 0.55;
  static const double agdTtNowLine = 2.0;
  static const double agdTtMiniCell = 8.0;
  static const double agdTtMiniGap = 2.0;
  static const double agdTtPopinWidth = 520.0;
  static const double agdTtCopyWidth = 640.0;
  static const double agdTtDayTabMinWidth = 86.0;
  static const double agdTtHeaderSuspendedVeil = 0.18;
  static const double agdTtTextScaleStacked = 1.15;

  // Classes ▸ Répartition des élèves.
  static const double clsRepLetter = 38.0;
  static const double clsRepLetterSmall = 24.0;
  static const double clsRepBar = 8.0;
  static const double clsRepBarThin = 6.0;
  static const double clsRepAvatar = 30.0;
  static const double clsRepAvatarSmall = 26.0;
  static const double clsRepAvatarStep = 16.0;
  static const double clsRepGender = 22.0;
  static const double clsRepGenderBadge = 15.0;
  static const double clsRepGenderDot = 28.0;
  static const double clsRepIconButton = 30.0;
  static const double clsRepStudentMinHeight = 48.0;
  static const double clsRepMedallion = 34.0;
  static const double clsRepCardEdge = 4.0;
  static const double clsRepCardMinHeight = 150.0;
  static const double clsRepBarLetterWidth = 18.0;
  static const double clsRepBarTotalWidth = 32.0;
  static const double clsRepSearchWidth = 300.0;
  static const double clsRepIntroMax = 620.0;
  static const double clsRepTextMax = 520.0;
  static const double clsRepDotsMax = 620.0;
  static const double clsRepRebalanceWidth = 540.0;
  static const double clsRepToastWidth = 520.0;
  static const double clsRepSkeletonCard = 150.0;
  static const double clsRepDraggedOpacity = 0.45;
  static const double clsRepFeedbackWidth = 320.0;
  static const double clsRepAutoScroll = 24.0;
  static const double clsRepEdgeZone = 120.0;
  static const double clsRepTimelineDot = 11.0;
  static const double clsRepSoftAlpha = 0.1;
  static const double clsRepSlide = 28.0;

  // Classes v2 ▸ Listes d'élèves.
  static const double clsListTileLead = 1.18;
  static const double clsListTileGap = 6.0;
  static const double clsListIntroMax = 660.0;
  static const double clsListFinderHeight = 56.0;
  static const double clsListFinderAvatar = 34.0;
  static const double clsListMedallion = 36.0;
  static const double clsListCardMin = 300.0;
  static const double clsListCardEdge = 4.0;
  static const double clsListCardFigure = 21.0;
  static const double clsListSplit = 7.0;
  static const double clsListRailLabel = 52.0;
  static const double clsListRailUnderline = 2.0;
  static const double clsListSearchWidth = 260.0;
  static const double clsListTableMin = 780.0;
  static const double clsListGenderCol = 88.0;
  static const double clsListBirthCol = 132.0;
  static const double clsListStatusCol = 120.0;
  static const double clsListNumber = 26.0;
  static const double clsListGenderMark = 24.0;
  static const double clsListPopinStudent = 500.0;
  static const double clsListPopinExport = 900.0;
  static const double clsListPopinHomeroom = 480.0;
  static const double clsListPopinAvatar = 64.0;
  static const double clsListModelIcon = 32.0;
  static const double clsListPaperWidth = 340.0;
  static const double clsListPaperRatio = 1.4142;
  static const double clsListPaperRow = 11.6;
  static const double clsListPaperText = 6.0;
  static const double clsListPaperTitle = 11.0;
  static const double clsListPaperMark = 18.0;
  static const double clsListSheetWidth = 520.0;
  static const double clsListTeacherList = 320.0;
  static const double clsListStickyMinHeight = 600.0;
  static const double clsListGlow = 0.34;

  // Classes v2 ▸ Tableau de bord.
  static const double clsDashIntroMax = 660.0;
  static const double clsDashYearMin = 176.0;
  static const double clsDashTileFigure = 24.0;
  static const double clsDashTileFigureLead = 28.0;
  static const double clsDashDot = 8.0;
  static const double clsDashSwatch = 10.0;
  static const double clsDashCycleIcon = 38.0;
  static const double clsDashCycleName = 226.0;
  static const double clsDashCycleCounts = 110.0;
  static const double clsDashCycleTotal = 90.0;
  static const double clsDashCycleBar = 14.0;
  static const double clsDashClassCardMin = 168.0;
  static const double clsDashClassBar = 6.0;
  static const double clsDashSplitGap = 2.0;
  static const double clsDashSegment = 34.0;
  static const double clsDashSegmentInset = 4.0;
  static const double clsDashSegmentPad = 12.0;
  static const double clsDashSegmentLine = 2.0;
  static const double clsDashBadgeMin = 20.0;
  static const double clsDashBadgePad = 6.0;
  static const double clsDashIcon = 14.0;
  static const double clsDashChartBar = 46.0;
  static const double clsDashChartBarCompact = 30.0;
  static const double clsDashChartSlotMin = 58.0;
  static const double clsDashChartMax = 144.0;
  static const double clsDashChartHeadroom = 64.0;
  static const double clsDashChartRadius = 7.0;
  static const double clsDashDash = 4.0;
  static const double clsDashFade = 0.45;
  static const double clsDashRowBar = 6.0;
  static const double clsDashRowEdge = 4.0;
  static const double clsDashRowEdgeHeight = 32.0;
  static const double clsDashRowPadV = 10.0;
  static const double clsDashHeader = 35.0;
  static const double clsDashTableMin = 860.0;
  static const double clsDashTableCompactMin = 540.0;
  static const double clsDashColCycle = 168.0;
  static const double clsDashColLoad = 204.0;
  static const double clsDashColLoadCompact = 150.0;
  static const double clsDashColSplit = 238.0;
  static const double clsDashColSplitCompact = 170.0;
  static const double clsDashColInactive = 104.0;
  static const double clsDashColEye = 48.0;
  static const double clsDashLoadFigure = 36.0;
  static const double clsDashSearch = 260.0;
  static const double clsDashStudentSearch = 200.0;
  static const double clsDashClassPopin = 664.0;
  static const double clsDashInactivePopin = 620.0;
  static const double clsDashListMax = 300.0;
  static const double clsDashInactiveListMax = 380.0;
  static const double clsDashWhereMax = 230.0;
  static const double clsDashListScrollMin = 640.0;
  static const double clsDashAvatar = 30.0;
  static const double clsDashGenderBadge = 22.0;
  static const double clsDashStep = 40.0;
  static const double clsDashSkeletonBlock = 180.0;
  static const double clsDashSkeletonBlockTall = 260.0;

  // ── RH · Paie ▸ Paiements et ses assistants (v2) ────────────────────────
  static const double payTableMinWidth = 640.0;
  static const double payColDate = 130.0;
  static const double payColAgents = 80.0;
  static const double payColAmount = 150.0;
  static const double payColStatus = 170.0;
  static const double payColFigure = 130.0;
  static const double payColShare = 80.0;
  static const double payColMode = 150.0;
  static const double payRowInner = 40.0;
  static const double payKindSquare = 34.0;
  static const double payKindIcon = 16.0;
  static const double paySearchWidth = 240.0;
  static const double payPeriodWidth = 230.0;
  static const double payStepDot = 36.0;
  static const double payStepLine = 3.0;
  static const double payCardMark = 38.0;
  static const double payProofTile = 88.0;
  static const double payGauge = 8.0;
  static const double payRing = 80.0;
  static const double payRingStroke = 8.0;
  static const double payReasonWidth = 480.0;
  static const double payDisburseWidth = 760.0;
  static const double payAgentWidth = 880.0;
  static const double payTabIcon = 34.0;
  static const double payReferenceWidth = 220.0;
  static const double payAgentAvatar = 32.0;
  static const double payAgentAvatarLarge = 52.0;
  static const double payWizardWidth = 1100.0;
  static const double payWizardStep = 30.0;
  static const double payWizardMonthCard = 230.0;
  static const double payWizardField = 136.0;
  static const double payWizardShare = 100.0;
  static const double payWizardLowHeight = 620.0;
  static const double payWizardSearch = 260.0;

  // Cours v2
  static const double crsTeacherPickerWidth = 420.0;
  static const double crsSuspendedOpacity = 0.6;
  static const double crsTile = 40.0;
  static const double crsTileHero = 56.0;
  static const double crsTileRadiusPart = 0.28;
  static const double crsTileIconPart = 0.48;
  static const double crsTileTextPart = 0.34;
  static const double crsChoiceRadius = 16.0;
  static const double crsMetaIcon = 14.0;
  static const double crsGauge = 7.0;
  static const double crsGaugeWidth = 170.0;
  static const double crsColScale = 96.0;
  static const double crsColMarks = 200.0;
  static const double crsColNext = 200.0;
  static const double crsColAverage = 110.0;
  static const double crsColActions = 176.0;
  static const double crsColCourseActions = 200.0;
  static const double crsTableMin = 860.0;

  /// Cours d'une classe.
  static const double occTableMin = 780.0;
  static const double occColTeacher = 230.0;
  static const double occColWeek = 140.0;
  static const double occColScale = 130.0;
  static const double occColActions = 120.0;
  static const double occDomainDot = 10.0;
  static const double occHoursWidth = 64.0;
  static const double crsCoursesTableMin = 900.0;
  static const double crsPopin = 720.0;

  /// Évaluations d'une classe : le choix d'un élève à comparer, la plus haute
  /// barre de la répartition.
  static const double oevCompareField = 360.0;
  static const double oevBucketHeight = 120.0;

  /// Une option de liste doit loger « Alphabétique » d'un seul tenant.
  static const double oevChoiceMin = 120.0;
  static const double crsPopinHead = 21.0;
  static const double crsBandBar = 12.0;
  static const double crsRankWidth = 26.0;
  static const double crsStatWidth = 220.0;
  static const double crsCountBadge = 20.0;
  static const double crsCreationPopin = 820.0;
  static const double crsStepDot = 32.0;
  static const double crsCheck = 26.0;
  static const double crsNumberField = 180.0;
  static const double crsDateField = 300.0;
  static const double crsPanelActionsMin = 900.0;
  static const double crsEditorSideMin = 940.0;
  static const double crsEditorSide = 320.0;
  static const double crsCopySideMin = 720.0;
  static const double crsCopySheet = 620.0;
  static const double crsCopySheetShown = 360.0;
  static const double crsCopySheetRatio = 0.92;
  static const double crsAnswerLine = 28.0;
  static const double crsColNumber = 48.0;
  static const double crsColMark = 170.0;
  static const double crsColAbsence = 280.0;
  static const double crsColComment = 64.0;
  static const double crsMarksTableMin = 820.0;
  static const double crsMarkField = 140.0;
  static const double crsAvatar = 36.0;
  static const double crsSaveGauge = 260.0;
  static const double crsModeSwitch = 220.0;
  static const double crsGivePopin = 560.0;
  static const double crsJnTileGauge = 3.0;
  static const double crsJnHeroGauge = 90.0;
  static const double crsJnMeterBar = 9.0;
  static const double crsJnMeterHeight = 4.0;
  static const double crsJnMeterGap = 3.0;
  static const double crsJnHourBar = 44.0;
  static const double crsJnGoalText = 17.0;
  static const double crsJnColHour = 80.0;
  static const double crsJnColFill = 150.0;
  static const double crsJnColActions = 250.0;

  // Orga pédagogique ▸ Programmes
  static const double opgLeadMin = 220.0;
  static const double opgColClass = 170.0;
  static const double opgColClassCompact = 104.0;
  static const double opgColActions = 176.0;
  static const double opgColActionsCompact = 122.0;
  static const double opgColEye = 64.0;
  static const double opgSegments = 120.0;
  static const double opgSegment = 7.0;
  static const double opgCheck = 24.0;
  static const double opgClassCard = 240.0;
  static const double opgHandle = 32.0;
  static const double opgViewTileMin = 84.0;
  static const double opgOrderRowMin = 420.0;
  static const double opgUntreatedRowMin = 760.0;
  static const double opgUntreatedEnd = 248.0;

  // Orga pédagogique ▸ Journal des enseignants
  static const double tjnPill = 48.0;
  static const double tjnColWeek = 324.0;
  static const double tjnColFill = 190.0;
  static const double tjnColFilled = 160.0;
  static const double tjnColProgramme = 140.0;
  static const double tjnRowMin = 620.0;
  static const double tjnSearch = 380.0;

  // Cours ▸ Mes cours.
  static const double mcrColCourse = 250.0;
  static const double mcrColClassesMin = 300.0;
  static const double mcrColLessons = 210.0;
  static const double mcrClassTile = 34.0;
  static const double mcrPopinPairMin = 420.0;

  // Mes cours ▸ un chapitre.
  static const double crsChTab = 172.0;
  static const double crsChTabHeight = 48.0;
  static const double crsChRail = 290.0;
  static const double crsChLessonCard = 210.0;
  static const double crsChNumber = 34.0;
  static const double crsChAsideIcon = 38.0;
  static const double crsChBullet = 9.0;
  static const double crsChItemMin = 230.0;
  static const double crsChLegendDot = 14.0;
  static const double crsChClassCardMin = 220.0;
  static const double crsChCell = 150.0;
  static const double crsChCellCompact = 54.0;
  static const double crsChLeadMin = 104.0;
  static const double crsChFractionPart = 0.78;
}
