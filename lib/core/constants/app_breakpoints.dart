class AppBreakpoints {
  const AppBreakpoints._();

  // Global responsive breakpoints (single source of truth).

  /// Paliers génériques de grand écran, mesurés sur la fenêtre ou sur la
  /// largeur reçue. Les seuils propres à un écran s'y rattachent quand ils
  /// disent la même chose (« assez large pour deux colonnes »).
  static const double expanded = 1280.0;

  /// Fenêtre de bureau moyenne : au-dessus de la plus grande tablette en
  /// portrait (1 024, où l'on garde l'ordre au pouce), au-dessous d'un
  /// portable. Une fenêtre de navigateur de 1 100 n'a pas à attendre 1 280
  /// pour recevoir deux volets d'une page plein écran.
  static const double wideWindow = 1100.0;

  /// Finances ▸ Frais et échéances : frais et échéancier côte à côte dès
  /// 1080 de contenu (spec §04.1).
  static const double finFeesSideBySideMin = 1080.0;
  static const double large = 1600.0;
  static const double xlarge = 1920.0;

  static const double detailCompactMax = 760.0;

  /// Résultats par classe : les boutons à côté du titre du bandeau, les
  /// colonnes de période, puis la courbe et la barre du classement.
  static const double classHeroInlineMin = 900.0;
  static const double classRankingScoresMin = 600.0;
  static const double classRankingFullMin = 900.0;

  /// Largeur reçue sous laquelle les trois repères, encore côte à côte,
  /// laissent la photo : le titre et le nom prennent toute la carte.
  static const double classLandmarksAvatarMin = classRankingFullMin;

  /// Un cours sur une ligne, et la fiche d'un élève sur deux colonnes.
  static const double classCourseRowMin = 560.0;
  static const double classSheetColumnsMin = 640.0;

  /// Champ téléphone d'un tuteur : dès cette largeur, la pastille
  /// « Principal » et les actions se posent à droite du champ (maquette v1).
  static const double guardianPhoneActionsInlineMin = 520.0;
  static const double navigationCompactMax = 1024.0;

  /// Fenêtre sous laquelle le menu de la coquille n'existe qu'en tiroir
  /// (téléphone, 7" portrait). Entre ce seuil et [navigationCompactMax]
  /// (10" portrait, 7" paysage), il reste à l'écran en rail de 84 dp : un
  /// appui par navigation au lieu de deux.
  static const double navigationDrawerMax = detailCompactMax;

  /// Deux volets côte à côte (panier | catalogue, liste | détail) : 420 de
  /// volet + 24 d'écart + ~530 pour l'autre. Tient dans les 1 000 dp qu'une
  /// 10" paysage laisse au contenu barre latérale dépliée (1 280 − 280) —
  /// l'ancien seuil de 1 024 les en privait.
  static const double sideBySideMin = 976.0;

  /// Largeur de page dès laquelle une recherche de liste se montre dépliée ;
  /// en deçà, repliée en une ligne et un bouton flottant « Nouveau »
  /// apparaît (Première inscription v2, §4.1).
  static const double searchUnfoldMin = 820.0;

  /// Le mois du calendrier scolaire passe en compact (traits sans texte,
  /// initiales des jours) sous cette largeur **reçue** (spec Calendrier §4.1).
  static const double calendarMonthCompactMax = dataTableCardsMax;

  /// Hauteur de fenêtre sous laquelle le bandeau d'une année du calendrier
  /// passe en replié, comme sous [calendarMonthCompactMax] de large : la
  /// fenêtre basse de la spec (téléphone en paysage).
  static const double calendarBannerCompactMaxHeight = bannerCompactMaxHeight;

  /// Sous cette hauteur de fenêtre, un bandeau de tableau de bord se resserre
  /// pour ne pas occuper tout le premier écran (téléphone en paysage).
  static const double bannerCompactMaxHeight = 480.0;

  /// Dès cette largeur reçue, les jauges d'un bandeau tiennent sur une ligne
  /// (TDB Inscriptions v2, Q7).
  static const double dashboardGaugesRowMin = 540.0;

  /// Largeur reçue sous laquelle le mois du calendrier abrège les jours
  /// (« Lun. ») et baisse ses cases.
  static const double calendarMonthNarrowMax = 900.0;

  /// Fenêtre sous laquelle une modale de saisie (`EteeloFormDialog`) prend
  /// tout l'écran : centrée, elle gardait 40 dp de marge par côté, soit
  /// ~230 dp de champ sur un téléphone.
  static const double formDialogFullscreenMax = detailCompactMax;

  /// Fenêtre sous laquelle la prise de photo d'un élève prend tout l'écran :
  /// la même règle que les modales de saisie. Voir aussi
  /// [photoCaptureFullscreenMaxHeight].
  static const double photoCaptureFullscreenMax = formDialogFullscreenMax;

  /// Séance photo (largeur reçue) : la prise de vue (520 au moins), 20
  /// d'écart et la file (300 au moins) côte à côte au-delà ; empilées en
  /// deçà.
  static const double photoSessionSideBySideMin = 840.0;

  /// Hauteur restée visible au-dessus du clavier sous laquelle une barre
  /// basse (`AppPageBackground`) ne le suit plus : sur un téléphone en
  /// paysage, barre d'en-tête et barre basse ne laisseraient rien à la
  /// saisie.
  static const double bottomBarAboveKeyboardMinVisible = 320.0;

  /// Fenêtre sous laquelle la barre latérale s'ouvre repliée (rail), tant que
  /// l'utilisateur n'a rien choisi : à 1 280, ses 280 dp laissaient au
  /// contenu moins de 1 000 dp.
  static const double sidebarExpandedDefaultMin = 1366.0;

  /// Tuiles « À traiter » de la paie : le libellé de l'action se lit à côté de
  /// sa flèche à partir de cette fenêtre (spec Paie ▸ Tableau de bord §4.1).
  /// Un chapitre : sommaire des leçons à côté de la leçon.
  static const double chapterRailMin = 760.0;

  /// Un chapitre : ressources et stratégies à côté des notes.
  static const double chapterPreparationTwoColMin = 760.0;
  static const double payrollTbTileAction = 1180.0;
  static const double dataTableCardsMax = 600.0;
  static const double fabExtendedMinWidth = dataTableCardsMax;
  static const double tableFooterStackMax = 560.0;
  static const double dataTablePhoneMax = 390.0;

  /// Téléphone étroit : marges de page resserrées en deçà.
  static const double phoneNarrowMax = 420.0;

  /// Modale de téléphone : marges latérales resserrées jusqu'à ce seuil.
  static const double dialogCompactMax = 560.0;

  /// Grille de champs d'un formulaire (sur la largeur de sa carte) : deux
  /// colonnes au-delà de [formGridTwoColMin], trois au-delà de
  /// [formGridThreeColMin].
  static const double formGridTwoColMin = 560.0;

  /// Deux dates d'une même saisie (Du · Au) côte à côte dès que chacune
  /// garde 164 dp (maquette Calendrier : `minmax(160px, 1fr)`, empilées au
  /// téléphone de 390), mesuré sur la
  /// rangée elle-même.
  static const double datePairSideBySideMin = 340.0;

  /// Sous ce seuil, un filtre segmenté de période prend ses libellés courts
  /// (Trésorerie ▸ Clôture : Jour · Semaine · Mois, spec B1).
  static const double periodFilterShortLabelsMax = 560.0;

  /// Largeur reçue sous laquelle la courbe d'une caisse (Trésorerie ▸ Tableau
  /// de bord) passe à sa hauteur compacte, ses chiffres sous son nom (A4).
  static const double treasuryChartCompactMax = 520.0;

  /// Largeur reçue sous laquelle elle prend sa hauteur de téléphone.
  static const double treasuryChartPhoneMax = 360.0;

  /// Hauteur de fenêtre sous laquelle la courbe d'une caisse passe à sa
  /// hauteur basse : un téléphone en paysage (360 dp) n'a pas 208 dp à lui
  /// donner sans cacher son en-tête chiffré.
  static const double treasuryChartLowHeightMax = 480.0;

  /// Fenêtre basse (téléphone couché) : le choix de la classe d'un emploi du
  /// temps se replie en une ligne + « Changer » (EDT §4.6 A, même seuil).
  static const double timetablePickerCollapseMaxHeight =
      treasuryChartLowHeightMax;
  static const double formGridThreeColMin = 880.0;

  /// Écran de fin de l'assistant (v2.2, R16) : les trois actions et les
  /// trois suites tiennent sur une ligne dès cette largeur de carte (la
  /// carte plafonne à 820, la grille des champs n'y passerait jamais à 3).
  static const double asstDoneThreeColMin = 640.0;

  /// « Corriger ce dossier » dans la fenêtre des doublons : nom, post-nom et
  /// prénom sur une ligne dès cette largeur de carte.
  static const double asstDupFixThreeColMin = 480.0;

  /// Assistant d'inscription v2 : trois colonnes dès 640 dp de champs (la
  /// carte est plus étroite, la maquette aligne nom / post-nom / prénom).
  static const double asstFormGridThreeColMin = 640.0;

  /// En-tête de page à chiffres (Classes) : en deçà, le titre passe au-dessus
  /// des chiffres au lieu de les serrer.
  static const double pageHeroRowMin = 720.0;

  /// Carte de réglage à trois champs (taux de change) : sur une ligne au-delà.
  static const double settingsFieldsRowMin = 640.0;
  static const double enrollmentTableGridSwitchMax = dataTableCardsMax;
  static const double authWideMin = 800.0;

  // Panneau d'options d'un select (`EteeloSelectPanelMode.adaptive`). Au-delà,
  // popover ancré sous le champ : le formulaire reste visible autour du choix,
  // et la liste s'ouvre là où l'œil est déjà. En deçà, feuille modale — un
  // popover y serait à la fois trop étroit pour lire un libellé entier et trop
  // bas pour être atteint au pouce.
  static const double selectPopoverMin = detailCompactMax;
  // Feuille du bas ⇄ modale centrée (`showEteeloAdaptiveSheet`) : le même seuil
  // que le sélecteur, pour qu'une même largeur donne la même forme à tout.
  static const double adaptiveSheetDialogMin = selectPopoverMin;

  /// Assistant de mise en service — deux bascules seulement.
  ///
  /// À [configurationGridMax] les grilles de champs passent de quatre colonnes
  /// à deux, puis à une sous [configurationCompactMax] ; c'est aussi là que le
  /// stepper se réduit à ses seules pastilles. Un libellé tronqué au tiers ne
  /// dit rien de plus qu'un numéro et prend la place du contenu.
  static const double configurationGridMax = 900.0;
  static const double configurationCompactMax = 560.0;
  // Connexion (spec §01) — split deux panneaux ≥ 900 ; empilé 560–900 ;
  // bandeau slim (lockup seul) < 560.
  static const double loginSplitMin = 900.0;
  static const double loginStackedMin = 560.0;
  static const double formMediumMin = 860.0;
  static const double formWideMin = expanded;

  // Étape Tuteurs — en-tête (titre + bouton « Ajouter un tuteur »). Au-delà :
  // titre et bouton sur une même ligne (Row). En deçà (téléphone) : empilés,
  // bouton pleine largeur, sinon le titre serait écrasé/illisible.
  static const double guardianHeaderRowMin = 520.0;

  // Pied d'actions du stepper d'inscription. En deçà (téléphone) : boutons en
  // icônes seules (Précédent / Enregistrer / Suivant) pour éviter l'overflow ;
  // au-delà : boutons avec labels + indicateur d'état.
  static const double stepperControlsCompactMax = 600.0;

  // Étape Frais — tableau des frais. En deçà (téléphone) : colonne Actions
  // (icône edit/lock) masquée → 2 colonnes (Libellé | Montant) pour que le
  // montant ne soit pas tronqué. Au-delà : 3 colonnes.
  static const double studentChargesActionColMin = 480.0;

  // Facturation — seuils responsive dédiés (spec §00 : occupation de l'espace).
  // Au-delà : la page détail élargit son contenu et juxtapose Paiements | Frais.
  static const double financeDetailTwoColMin = sideBySideMin;
  // Pied de modale : en deçà, les deux boutons s'empilent (sinon Row).
  static const double financeModalFooterRowMin = 360.0;
  // Barre d'encaissement de la page « Encaisser un paiement » : au-delà, le
  // total et le bouton tiennent sur une même ligne ; en deçà, le bouton passe
  // sous le total et prend toute la largeur — le CTA d'un guichet ne se
  // discute pas avec un montant pour quelques dizaines de dp.
  static const double financeCollectBarRowMin = 640.0;
  // Encaissement (page plein écran, hors coquille) : au-delà, les créances à
  // gauche, le payeur et la date en colonne à droite. Au-dessus d'une grande
  // tablette portrait (1 024, payeur d'abord, au pouce) : une fenêtre de
  // navigateur de 1 100 restait sinon sur une colonne de 880, et ~650 dp
  // suffisent aux créances.
  static const double paymentTwoColumnMin = wideWindow;
  // Facturation (largeur reçue) : au-delà, la fiche de l'élève s'ouvre à côté
  // de la liste — 440 de liste, ~940 de fiche, assez pour ses deux colonnes.
  static const double facturationSplitMin = 1400.0;
  // Journal, direction : au-delà, les professeurs en colonne à gauche (300)
  // et la feuille du jour à droite, assez large pour rester une feuille.
  static const double journalDirectionSplitMin = 1260.0;

  /// Mon journal : six jours avec leur compte et deux flèches sur une ligne.
  static const double journalDaysFullMin = 960.0;

  /// Le cahier d'un enseignant, lu par la direction : neuf colonnes.
  static const double journalBookMin = 760.0;
  // Présences, fiche mensuelle (largeur de l'onglet) : au-delà, les élèves en
  // colonne à gauche, la fiche du mois à droite.
  static const double studentMonthSplitMin = 1100.0;
  // Contrôle des frais (largeur reçue) : au-delà, l'aperçu d'un élève s'ancre
  // à droite du tableau, qui garde ses ~900 dp de disposition large.
  static const double feeControlDockedSheetMin = 1400.0;
  // Récapitulatif d'une inscription (largeur de sa carte) : au-delà, l'élève
  // et sa famille à gauche, sa scolarité et ses frais à droite.
  static const double enrollmentSummaryTwoColumnMin = 900.0;
  // Contrôle des frais — table à 7 colonnes (identité + attendu/payé/reste +
  // statut). En deçà, les colonnes de montant seraient tronquées par l'ellipse :
  // on replie sur 3 colonnes et Attendu/Payé passent en ligne secondaire.
  //
  // Mesuré sur le CONTENU, déjà amputé de la barre latérale (280) et des
  // marges (48) : à 1024 il fallait un écran de 1352 px, et un poste en 1280
  // restait en disposition étroite (952 dp de contenu). À 900, une colonne de
  // montant garde ~130 dp — « 1 250 000,00 FC » tient sans ellipse (mesuré
  // par `fee_control_data_table_wide_test`).
  static const double feeControlTableWideMin = 900.0;
  // Caisse boutique : panier en colonne à côté du catalogue. Mesuré sur la
  // zone de la page (sous la barre latérale) : 420 de panier + 24 d'écart
  // laissent au catalogue au moins ~530 dp, deux tuiles d'articles.
  static const double boutiqueSideCartMin = sideBySideMin;
  // Fiche d'une dépense : le fil passe en colonne quand le corps de la
  // modale dépasse ~820 dp — 340 de fil, 480 de faits au moins.
  static const double expenseDetailTwoColMin = 820.0;
  // Feuille du bulletin : l'identité sur trois colonnes au-delà, deux en
  // deçà ; le solde (net, perçu, reste) en ligne au-delà, empilé en deçà.
  static const double payrollPayslipIdentityThreeColMin = 400.0;
  static const double payrollPayslipBalanceRowMin = 440.0;
  // Fiche d'un agent (paie) : deux colonnes au-delà de ~820 dp de contenu —
  // 300 de colonne gauche, 24 d'écart, 480 de panneau du mois au moins.
  static const double payrollAgentTwoColumnsMin = 820.0;
  // RH · Paie v2 : les quatre tuiles d'un bandeau sur un rang au-delà.
  static const double payrollHeroTilesInRowMin = 900.0;
  // RH · Paie v2 : en deçà, les colonnes secondaires d'une liste se retirent.
  static const double payrollListFullMin = 900.0;
  // Dossier d'un agent : la colonne des prêts, arriérés et cumuls à côté de la
  // fiche du mois au-delà.
  static const double payrollRecordSideMin = 1000.0;
  // Bandeau de la fiche : quatre tuiles en ligne au-delà, 2 × 2 en deçà.
  static const double payrollAgentTilesInRowMin = 720.0;

  /// RH · Présences ▸ Registre, vue Arrivées : « À pointer » et la chronologie
  /// côte à côte dès que chacune garde ~470 dp ; en deçà, des onglets.
  static const double hrRegisterTwoColumnsMin = 960.0;

  /// RH · Présences ▸ Registre : en deçà, lignes de téléphone (boutons
  /// réduits, glisser pour pointer).
  static const double hrRegisterPhoneMax = 760.0;

  /// RH · Présences ▸ Registre, jour validé : au-delà, l'envoi et « Rouvrir »
  /// se tiennent à droite du texte.
  static const double hrRegisterValidatedRowMin = 640.0;

  /// En dessous, les gestes d'un agent arrivé passent sous son nom, qui sinon
  /// se casse mot à mot.
  static const double hrRegisterArrivalActionsMin = 480.0;

  /// Au-dessus, le bandeau du registre écrit son avancement sur une ligne à
  /// côté du jour, de l'horaire et des gestes ; en dessous, sur deux.
  static const double hrRegisterBannerRoomyMin = 1240.0;

  /// RH · Présences ▸ Tableau de bord : deux cartes côte à côte dès que
  /// chacune garde 380 dp.
  static const double hrPresDashTwoColumnsMin = 776.0;

  /// RH · Présences ▸ Tableau de bord : en deçà, « Récapitulatif pour la
  /// paie » passe sous le texte de sa carte.
  static const double hrPresDashPayRowMin = 600.0;

  /// RH · Présences ▸ Récapitulatif : largeur reçue sous laquelle le tableau
  /// s'empile. La fenêtre, elle, passe au téléphone sous [detailCompactMax].
  static const double hrRecapStackedMax = 760.0;

  // Composition des classes — vue répartie.
  // Bandeau de synthèse : au-delà, KPI et basculeur sur une même ligne ;
  // en deçà, le basculeur passe dessous.
  static const double classesSummaryBandRowMin = 860.0;
  // Grille de cartes de classe : 2 colonnes / 3 colonnes.
  static const double classesGridTwoColMin = 700.0;
  static const double classesGridThreeColMin = 1080.0;
  // Quatre colonnes sur grand écran : à trois, une page de 1 760 donnait des
  // cartes de classe de ~580 dp.
  static const double classesGridFourColMin = 1440.0;
  // Cascade Cycle/Niveau : au-delà, les 2 selects côte à côte ; en deçà, empilés.
  static const double classesCascadeRowMin = 520.0;
  // Tuile élève : en deçà, le bouton d'action passe en icône seule (+ tooltip).
  static const double classesMemberTileCompactMax = 300.0;

  /// Largeur d'une ligne élève à partir de laquelle un geste de plus
  /// (« Désactiver ») tient à côté du nom et de « Transférer ».
  static const double classesMemberTileExtraActionMin = 360.0;

  /// Largeur d'écran sous laquelle les actions de dossier de la barre sombre
  /// passent en icône seule (Désactiver, Fiche d'inscription, Modifier).
  /// Une 7" en paysage (960, rail compris) garde les libellés ; une 10" en
  /// portrait (800) ne loge pas les trois à côté du nom.
  static const double enrollmentJourneyActionLabelsMin = 900.0;

  /// Vue dossier d'un élève (spec Détail de l'élève §4.1) : sous ce seuil de
  /// fenêtre, la feuille passe en mise en page étroite (champs sur deux
  /// colonnes, tuteurs en liste, cases de scolarité empilées).
  static const double enrollmentDossierNarrowMax = 620.0;

  /// Vue dossier : sous ce seuil, le pied ne garde que « Fermer · Modifier »
  /// et la Fiche passe par l'icône de la barre.
  static const double enrollmentDossierFooterFullMin = 760.0;

  // Tableau de bord des présences (Disciplines) — la paire 1fr/1fr
  // (Jour/Top classes) passe en colonne sous ce seuil.
  static const double attendanceOverviewTwoColMin = 880.0;

  /// Saisie des notes par classe (largeur reçue) : en deçà, la colonne des
  /// cours se resserre et la liste des élèves laisse place à un sélecteur.
  static const double coteGridCompactMax = formMediumMin;

  /// En deçà, un téléphone : une colonne à la fois, le total sans jauge, et
  /// plus d'aide clavier.
  /// En deçà, la disposition téléphone des pages Résultats : cours en rangée,
  /// un élève à la fois.
  static const double coteCourseRailMin = 700.0;

  /// Au-delà, la grille de saisie gagne la colonne « Rappel ».
  static const double coteCourseReminderMin = 1160.0;

  /// Au-delà, la barre du cours tient sur une ligne.
  static const double coteBarOneLineMin = 760.0;

  /// Au-delà, les boutons du bandeau Résultats tiennent à côté de la bascule.
  static const double resultsBannerActionsMin = 480.0;

  static const double coteGridPhoneMax = dataTableCardsMax;

  /// Saisie de notes, mode Focus, en paysage : le pavé passe à côté de la
  /// note au lieu d'en dessous — sans quoi une tablette de 600 dp de haut
  /// défilait à chaque élève.
  static const double saisieFocusSideBySideMin = 720.0;
  // Paire large Évolution(2fr)/Motifs(1fr) : reste côte à côte plus haut, pour
  // que le donut Motifs (1fr) ait assez de place avant de s'empiler.
  static const double attendanceOverviewWideTwoColMin = 920.0;
  // Donut des motifs : bascule en disposition Row (donut + légende listée
  // motif·%·effectif) dès cette largeur utile — découplé de detailCompactMax
  // (pensé pour les panneaux pleine largeur), adapté à un panneau 1fr.
  static const double reasonDonutRowMin = 300.0;

  // Emploi du temps — vue par défaut. En deçà (téléphone / petit écran), on ouvre
  // en mode Jour : la grille hebdomadaire (5 jours) y est trop serrée. Au-delà,
  // mode Semaine. L'utilisateur peut toujours basculer via la barre.
  static const double scheduleWeekDefaultMin = dataTableCardsMax; // 600

  // ---------------------------------------------------------------------------
  // Seuils de composants, mesurés sur la largeur REÇUE (`LayoutBuilder`) —
  // rangés ici et non dans `AppDimensions` : ce sont des bascules de
  // disposition, pas des tailles.
  // ---------------------------------------------------------------------------

  /// Carte de section (`EteeloStatsCard.actionsBeside`) : au-delà, les
  /// actions restent à droite du titre ; en deçà, elles passent dessous. La
  /// largeur d'un téléphone : une carte pleine page y garde ses exports à
  /// côté du titre, une carte en demi-colonne non.
  static const double statsCardActionsBesideMin = 360.0;

  /// En-tête d'une personne du registre de présence : en deçà, le badge
  /// (« VAC · H ») passe sous le nom — avatar, nom lisible et badge ne
  /// tiennent plus sur une ligne.
  static const double presencePersonHeadingInlineBadgeMin = 220.0;

  /// Ligne de profil (fiche de présence d'un agent) : en deçà, la barre et
  /// les taux passent sous le nom.
  static const double presenceProfileRowInlineMin = 640.0;

  /// Montant d'une rubrique de paie (variables du mois) : en deçà, le champ
  /// passe sous son libellé.
  static const double payrollVarsAmountRowMin = 300.0;

  /// RH · Personnel, tableau de bord : au-delà, « Par catégorie » et
  /// « Parité » se tiennent côte à côte — le palier où une fiche cesse
  /// d'être compacte laisse ~370 dp à chaque carte, assez pour ses barres.
  static const double hrDashboardTwoColumnsMin = detailCompactMax;

  /// RH · Personnel ▸ Tableau de bord : les panneaux vont par deux dès que
  /// chacun garde 360 dp (2 × 360 et 16 d'écart), mesuré sur la largeur reçue.
  static const double hrDashPanelsTwoColumnsMin = 736.0;

  /// RH · Personnel, « Par catégorie » : en deçà, une ligne passe sur deux
  /// niveaux (libellé et compte, puis la barre) — à côté d'un libellé de
  /// 132 dp et d'un compte au texte ×1,3, la barre n'avait plus de place.
  /// Le palier où un tableau se lit déjà en téléphone.
  static const double hrCategoryRowStackedMax = dataTablePhoneMax;

  /// En-tête de la saisie des notes (bulletin d'un élève) : en deçà, les
  /// chiffres et les flèches passent sous l'identité. Huit tuiles de
  /// `AppDimensions.coteHeaderKpiMinWidth` (86) : les chiffres et les
  /// flèches en prennent ~440, l'identité garde le reste.
  static const double coteBulletinHeaderRowMin = 688.0;

  /// Ligne d'élève de la saisie d'une évaluation : en deçà, la note, le
  /// statut et le commentaire passent sous l'identité. Le même palier que
  /// la grille de champs à deux colonnes.
  static const double saisieTableRowInlineMin = formGridTwoColMin;

  // ---------------------------------------------------------------------------
  // Seuils de HAUTEUR (les seuls du fichier — tous les autres portent sur la
  // largeur). Le clavier logiciel n'ouvre pas un panneau par-dessus l'écran :
  // il retire sa hauteur au body (`resizeToAvoidBottomInset`). En paysage il ne
  // reste qu'une centaine de dp au parcours d'inscription, quand sa barre
  // d'étapes, ses marges et son pied en coûtent près de deux cents.
  // ---------------------------------------------------------------------------

  // Parcours d'inscription — au-dessus, chrome complet (barre d'étapes avec
  // chips et libellés, marges pleines).
  static const double wizardStepperFullChromeMinHeight = 420.0;
  // En deçà, même la barre réduite à sa progression prend la place du champ en
  // cours de saisie : elle disparaît et seul le pied d'actions subsiste.
  static const double wizardStepperBreadcrumbMinHeight = 150.0;

  /// Prise de photo : sous cette hauteur, le panneau passe en plein écran
  /// même sur une fenêtre large. Le panneau complet pèse ~570 dp (viseur
  /// 4:3 de 532 de large, en-tête, déclencheur) ; centré, il lui faut ses
  /// marges en plus.
  static const double photoCaptureFullscreenMaxHeight = 640.0;

  /// Séance photo, hauteur visible de la page (sous son en-tête) : en deçà,
  /// la prise de vue passe en paysage — le viseur à gauche ; l'élève, la
  /// progression et le déclencheur à droite. Empilés, ils demandent la
  /// réserve de la séance (`AppDimensions.photoSessionShootChromeReserve`,
  /// 320) plus le viseur à sa hauteur plancher (150) : 470, arrondi à 480.
  /// Un téléphone couché (360 − 68 d'en-tête = 292) passe en paysage ; une
  /// 7" paysage (600 − 68 = 532) et un portable gardent la colonne.
  static const double photoSessionLandscapeMaxHeight = 480.0;

  /// … et seulement à partir de cette largeur de page : marges de page et
  /// de panneau (2 × 16 + 2 × 16), la colonne des gestes
  /// (`AppDimensions.photoSessionLandscapeControlsMin`, 320), 16 d'écart et
  /// un viseur à sa hauteur plancher (150, soit 200 de large). Une fenêtre
  /// basse et étroite (écran partagé, 370 × 360) garde la colonne : à côté
  /// du viseur, « Passer » et « Absent » n'y avaient plus que quelques dp.
  static const double photoSessionLandscapeMinWidth = 600.0;

  /// Résultats ▸ Tableau de bord : « Par niveau » et « Répartition » côte à
  /// côte au-delà (spec §4.1, « empilés sous 900 environ »).
  static const double resultsPanelsSideBySideMin = 900.0;

  /// Résultats ▸ Tableau de bord : les listes de temps et de périmètre sur
  /// une seule ligne au-delà ; en deçà, deux lignes.
  static const double resultsPickersOneLineMin = 1100.0;

  /// Résultats par classe (spec §4.1, largeur de la zone de contenu) : sous
  /// 700 le classement passe en cartes ; dès 1100 toutes les colonnes et la
  /// répartition à côté des repères ; dès 1240 la fiche met la progression à
  /// gauche et points forts / à renforcer empilés à droite.
  static const double classResultsCardsMax = 700.0;
  static const double classResultsFullMin = 1100.0;
  static const double classResultsSheetWideMin = 1240.0;

  /// Résultats ▸ Saisie des notes : largeur utile du bandeau au-delà de
  /// laquelle les cinq listes tiennent sur une ligne (maquette, poste 1280).
  static const double coteBandPickersOneLineMin = 1000.0;

  /// Palmarès (spec §4.1, largeur de la zone de contenu) : sous ce seuil,
  /// podium empilé, décision sous le nom, grille resserrée (Place 46, Élève
  /// 118, sans le genre).
  static const double palmaresCompactMax = 700.0;

  /// Largeur de la carte sous laquelle la feuille de cotes resserre Place
  /// et Élève : à 620 (tablette, menu replié) les noms restent entiers.
  static const double palmaresGridCompactMax = 520.0;

  /// Palmarès v2 : l'état et ce qui bloque sur une ligne, puis sur deux.
  static const double palmaresStateRowMin = 860.0;
  static const double palmaresStateChecksMin = 520.0;

  /// Les prix par branche et la suite de l'excellence : quatre colonnes,
  /// puis deux.
  static const double palmaresPrizeFourMin = 900.0;
  static const double palmaresPrizeTwoMin = 500.0;

  // Première inscription v2 : seuils de largeur du panneau de résultats.
  /// Tête de résultats : sous cette largeur de panneau, Excel et PDF passent
  /// sous le titre (img04).
  static const feHeadOneRowMin = 480.0;

  /// « Trier par » et « Masquer les désactivés » sur une ligne (v2.2, img20)
  /// dès cette largeur de panneau ; en deçà, l'interrupteur passe dessous.
  static const feSortToggleOneRowMin = 780.0;

  /// Largeur du tableau dès laquelle Classe et Frais ont leur colonne : la
  /// maquette les sépare dès ~1060 (avant : 1240, recette du 15/12).
  static const feTableSplitMin = 1060.0;

  /// Carte de l'étape Pièces : gestes à droite du titre à partir d'ici, sous
  /// le titre en deçà (largeur de la carte, pas de l'écran).
  static const double asstDocInlineMin = 520;

  /// Résultats ▸ Tableau de bord v2 : les filtres sur une ligne, et la
  /// synthèse à côté de ses compteurs.
  static const double resultsFiltersRowMin = 600.0;

  /// Bandeaux d'Agenda & Horaires : l'action se place à droite du titre.
  static const double agendaHeroActionRowMin = 600.0;
  static const double resultsFillSummaryRowMin = 860.0;
  static const double resultsFillRowMin = 760.0;
  static const double resultsRateThreeColumnsMin = 900.0;
  static const double resultsPodiumMin = 280.0;
  static const double resultsRankRowMin = 440.0;

  /// Bulletins v2 : la liste passe en tableau, puis montre les numéros.
  static const double bulletinsTableMin = 700;
  static const double bulletinsNumberMin = 940;

  /// Documents v2 : l'aperçu passe à droite des étapes, et les documents sur
  /// trois colonnes ; l'historique passe en colonnes.
  static const double documentsPreviewSideMin = 640;
  static const double documentsKindMin = 180;
  static const double documentsSuggestionMin = 260;
  static const double documentsTableMin = 760;

  /// Journal des sorties : mode, nature et recherche sur un même rang.
  static const double salaryFlowFiltersOneLineMin = 1000.0;

  /// RH · Présences ▸ Fiche individuelle : sous 900 de fenêtre, le tableau
  /// devient des cartes, les tuiles défilent et l'année montre cinq mois.
  static const double hrPresFileNarrowMax = 900.0;

  /// Agenda ▸ Emploi du temps : la fiche d'une séance range ses faits deux par
  /// ligne à partir d'ici (largeur reçue, ramenée à la taille du texte).
  static const double timetableFactsTwoColMin = 280.0;

  /// Répartition des élèves — largeurs reçues par les blocs : quatre tuiles
  /// sur une ligne, trois puis quatre cartes de niveaux, trois colonnes de
  /// classes, deux colonnes.
  static const double clsRepTilesRowMin = 700.0;
  static const double clsRepCardsTwoMin = 600.0;
  static const double clsRepCardsThreeMin = 900.0;
  static const double clsRepCardsFourMin = 1122.0;
  static const double clsRepColumnsTwoMin = 560.0;
  static const double clsRepColumnsThreeMin = 960.0;

  /// Sous cette largeur, le sexe passe sur l'avatar pour laisser le nom entier.
  static const double clsRepStudentWideMin = 340.0;

  /// Classes ▸ Tableau de bord : sous cette fenêtre, le tableau perd Cycle et
  /// Inactifs (spec v2, §4.1).
  static const double clsDashTableFullMin = 1000.0;

  /// Les cinq tuiles tiennent sur une ligne dès cette largeur de bandeau.
  static const double clsDashTilesOneRowMin = 860.0;
}
