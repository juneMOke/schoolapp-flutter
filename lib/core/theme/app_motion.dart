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
  // Battement d'un point « enregistrement en cours » (aller ou retour).
  static const Duration savePulse = Duration(milliseconds: 900);

  /// Le tampon d'un visa qui tombe et s'écrase.
  static const Duration visaStamp = Duration(milliseconds: 460);

  /// Un reflet qui traverse une carte, une seule fois.
  static const Duration shine = Duration(milliseconds: 900);

  /// Le repos entre deux passages du reflet (`EtShine`).
  static const Duration shinePause = Duration(milliseconds: 2300);

  /// « Paiement encaissé » : l'aperçu du ticket s'ouvre après ce délai.
  static const Duration finCollectTicketDelay = Duration(milliseconds: 520);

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
  // Saisie des notes (R8) : le temps de revenir sur une note remplacée.
  static const Duration coteUndo = Duration(seconds: 5);

  /// « Annuler » après une séance remplie d'un geste.
  static const Duration crsJnUndo = Duration(seconds: 7);
  // Assistant d'inscription (R4) : le brouillon s'enregistre après ce silence.
  static const Duration draftAutosaveDebounce = Duration(milliseconds: 900);
  // Saisie des notes : le temps qu'une cellule remplacée par une écriture plus
  // récente reste surlignée.
  static const Duration changedCellHighlight = Duration(seconds: 2);

  // Famille Résultats (saisie des notes §4.7) : une ligne qui arrive en
  // cascade et son décalage, une case qui tremble, le halo d'un cours
  // complet (joué deux fois).
  static const Duration cascade = Duration(milliseconds: 450);
  static const Duration cascadeStagger = Duration(milliseconds: 35);
  // Les lignes de la grille de saisie qui rejouent à chaque cours.
  static const Duration gridStagger = Duration(milliseconds: 32);
  static const Duration shake = Duration(milliseconds: 380);
  static const Duration halo = Duration(milliseconds: 900);
  static const int haloRepeat = 2;
  // La bascule Par cours / Par élève : le fond qui glisse.
  static const Duration modeSwitch = Duration(milliseconds: 350);
  // Le titre du bandeau de la saisie qui se renouvelle.
  static const Duration titleSwap = Duration(milliseconds: 400);

  /// Cérémonie du palmarès (spec §4.10) : les éléments d'un écran montent
  /// l'un après l'autre ; les places 1 à 3 luisent en boucle.
  static const Duration ceremonyStagger = Duration(milliseconds: 120);
  static const Duration ceremonyGlow = Duration(milliseconds: 2400);
  // Le bulletin qui glisse vers l’élève suivant ou précédent.
  static const Duration slideIn = Duration(milliseconds: 400);

  // Jetons communs des assistants (spec Assistant d'inscription v2.1 §6.2,
  // Q19 : « créer les jetons communs », même question que Boutique Q15).
  /// Une étape qui glisse de 28 px en entrant (M2).
  static const Duration stepSlide = Duration(milliseconds: 380);

  /// La pastille d'une étape qui éclot (page agent, M2).
  static const double staffDotFromScale = 0.8;

  /// Un bloc qui monte de 14 px en apparaissant (M7, M10).
  static const Duration blockRise = Duration(milliseconds: 450);

  /// Décalage entre deux cartes d'un récapitulatif (M7).
  static const Duration reviewStagger = Duration(milliseconds: 50);

  /// Décalage entre deux résultats d'une recherche dans un assistant (v2.2
  /// M8, « Déjà chez nous »).
  static const Duration resultStagger = Duration(milliseconds: 40);

  /// Décalage entre deux lignes d'une liste dans une fenêtre (v2.2 M12,
  /// « Voir sa classe ») ; la cascade s'arrête à [rowCascadeCap] lignes.
  static const Duration rowStagger = Duration(milliseconds: 28);
  static const int rowCascadeCap = 12;

  /// Un écran qui part vers la gauche avant le suivant (v2.2 M13).
  static const Duration screenLeave = Duration(milliseconds: 320);

  /// La piste d'une frise et le rebond de sa pastille (M3, M10).
  static const Duration trackFill = Duration(milliseconds: 550);

  /// Un fond or qui s'estompe derrière une valeur recalculée (M4).
  static const Duration valueFlash = Duration(milliseconds: 1100);

  /// L'anneau qui s'élargit autour d'une icône de confirmation (M10).
  static const Duration ringPulse = Duration(milliseconds: 1400);

  /// L'anneau autour de l'icône d'une popin d'alerte (M11).
  static const Duration alertRing = Duration(milliseconds: 1300);

  /// L'entrée d'une popin d'alerte (M11).
  static const Duration alertIn = Duration(milliseconds: 320);

  /// Décalage entre deux lignes d'explication d'une popin (M11).
  static const Duration lineStagger = Duration(milliseconds: 70);

  /// Écran de fin (M10, Q18 ≈ 1 s) : matricule, classe, anneau, suites.
  static const Duration doneMatricule = Duration(milliseconds: 250);
  static const Duration doneLevel = Duration(milliseconds: 320);
  static const Duration doneRing = Duration(milliseconds: 350);
  static const Duration doneActions = Duration(milliseconds: 400);

  /// Popin d'alerte (M11) : l'anneau part à 250 ms, les lignes à 200 ms.
  static const Duration alertRingDelay = Duration(milliseconds: 250);
  static const Duration alertLinesDelay = Duration(milliseconds: 200);

  // Jetons communs des listes de travail (spec Première inscription v2.1
  // §6.2, Q14 : « créer les jetons communs »).
  /// Une ligne qui monte de 16 px en apparaissant, en cascade (M1, M2).
  static const Duration listCascade = Duration(milliseconds: 600);

  /// Décalage entre deux lignes d'une liste qui arrive (M1).
  static const Duration listStagger = Duration(milliseconds: 30);

  /// Décalage entre deux groupes de la vue Par classe (M2).
  static const Duration groupStagger = Duration(milliseconds: 45);

  /// La barre d'une sélection qui monte au-dessus de la liste (M5).
  static const Duration selectionBar = Duration(milliseconds: 300);

  /// L'éclat d'une ligne touchée par un geste, qui s'estompe (M6, M7) ; il
  /// part après [entrance], le temps que la popin ou le dossier s'efface.
  static const Duration rowFlash = Duration(milliseconds: 1100);

  /// Une ligne qui quitte la liste : elle glisse et s'efface (M7, Q12).
  static const Duration rowLeave = Duration(milliseconds: 500);

  /// Le message d'un geste reste affiché, puis sort (M7, Q11).
  static const Duration noticeHold = Duration(milliseconds: 2600);

  /// Un accusé au retour d'une fiche (RH · Personnel) : le temps de lire deux
  /// lignes.
  static const Duration returnNoticeHold = Duration(milliseconds: 3800);

  // Tableaux de bord v2.1 (spec Inscriptions ▸ Tableau de bord §6.2, Q13 :
  // « créer les jetons communs »).
  /// Un chiffre qui défile, une jauge qui se remplit (M1).
  static const Duration dashFigure = Duration(milliseconds: 900);

  /// Les barres d'un tableau qui poussent (M1, 600-700 ms).
  static const Duration dashBars = Duration(milliseconds: 650);

  /// Un export à retour d'état (Finances ▸ Tableau de bord M5) : « en
  /// cours » tenu au moins 650 ms, « fait » jusqu'à ≈ 2,4 s après l'appui.
  static const Duration exportBusyMin = Duration(milliseconds: 650);
  static const Duration exportDoneHold = Duration(milliseconds: 1750);

  /// Les barres d'un rythme qui poussent l'une après l'autre (Finances ▸
  /// Tableau de bord M1 : 25 ms d'écart).
  static const Duration dashBarStagger = Duration(milliseconds: 25);

  /// Un anneau, une courbe qui se tracent (M1).
  static const Duration dashTrace = Duration(milliseconds: 1200);

  /// Le premier panneau part après les fantômes (M1 : 140 ms + 60 ms par
  /// panneau).
  static const Duration dashPanelLead = Duration(milliseconds: 140);

  /// À l'arrivée sur la page, les panneaux attendent que le bandeau ait
  /// presque fini de compter (maquette animée v2.1 : « À traiter » paraît
  /// ≈ 600 ms après le bandeau).
  static const Duration dashArrivalLead = Duration(milliseconds: 560);

  /// Le curseur d'un onglet qui glisse, le contenu qui monte (M2).
  static const Duration tabCursor = Duration(milliseconds: 380);
  static const Duration tabContent = Duration(milliseconds: 450);

  /// Un panneau qui s'ouvre ou se referme en hauteur, ses lignes qui
  /// descendent ; le chevron qui tourne (M3).
  static const Duration disclose = Duration(milliseconds: 400);
  static const Duration chevronTurn = Duration(milliseconds: 300);

  /// Une page ouverte en fenêtre par-dessus un écran (dossier d'un élève
  /// après une inscription, spec dossier v2.2 M8) : la fenêtre monte en
  /// 360 ms, son voile paraît en 200 ms.
  static const Duration windowRise = Duration(milliseconds: 360);
  static const Duration windowVeil = Duration(milliseconds: 200);

  /// Trésorerie ▸ Clôture : la lueur de la carte qu'on vient de clôturer,
  /// celle du rapport qui se déverrouille (trois fois), et l'attente avant
  /// que ce rapport s'ouvre seul.
  static const Duration treasuryCardGlow = Duration(milliseconds: 1600);
  static const Duration treasuryReportGlow = Duration(milliseconds: 1400);
  static const Duration treasuryReportOpens = Duration(milliseconds: 1200);

  /// Une liste qui se déplie sous sa case.
  static const Duration treasuryDetail = Duration(milliseconds: 240);

  /// Entre deux essais d'un rapport que le serveur compose encore (429).
  static const Duration treasuryReportRetry = Duration(seconds: 2);

  /// Trajet doux, sans dépassement : cubic-bezier(.2, .75, .2, 1).
  static const Curve glide = Cubic(0.2, 0.75, 0.2, 1);

  /// Rebond qui dépasse un peu : cubic-bezier(.2, .9, .3, 1.3).
  static const Curve overshoot = Cubic(0.2, 0.9, 0.3, 1.3);

  /// Entrée d'une popin d'alerte : cubic-bezier(.2, .8, .2, 1).
  static const Curve alertCurve = Cubic(0.2, 0.8, 0.2, 1);

  static const Curve inCurve = Curves.easeInCubic;

  /// Sortie d'écran, symétrique (v2.2 M13, cubic-bezier(.4,0,.6,1)).
  static const Curve leaveCurve = Cubic(0.4, 0, 0.6, 1);
  static const Curve outCurve = Curves.easeOutCubic;
  static const Curve gentleOut = Curves.easeOut;

  // ---- Kit de mouvement (Claude Design, décision du 17/12/2026) ----
  // Cinq jetons créés par le kit, et les pas qu'il nomme. Les motifs `Et*`
  // (lib/core/components/motion/et_*.dart) s'en servent ; le registre des
  // moments est `docs/motion/motion_moments.json`.

  /// 420 ms — rebond, tremblement d'erreur, étape ou page qui glisse
  /// (= [pop]).
  static const Duration emphasis = Duration(milliseconds: 420);

  /// 720 ms — trajet (pastille qui vole vers le panier).
  static const Duration travel = Duration(milliseconds: 720);

  /// 900 ms — surlignage, halo, chiffre qui défile, pulsation (= [halo]).
  static const Duration highlight = Duration(milliseconds: 900);

  /// 1 100 ms — confirmation tenue dans une popin, éclat d'une ligne après
  /// un geste (= [rowFlash]).
  static const Duration confirm = Duration(milliseconds: 1100);

  /// Fondu de sortie d'une confirmation tenue.
  static const Duration confirmFade = Duration(milliseconds: 200);

  /// Pulsation d'une cible qui reçoit (le panier) : 1 → 1,08 → 0,98 → 1.
  static const Duration targetPulse = Duration(milliseconds: 380);

  /// L'éclat d'une ligne démarre après la sortie de la popin (= [entrance]).
  static const Duration flashDelay = Duration(milliseconds: 260);

  /// Pas d'une cascade de lignes (= [listStagger]), au plus
  /// [cascadeMaxSteps] lignes décalées.
  static const Duration cascadeStep = Duration(milliseconds: 30);
  static const int cascadeMaxSteps = 14;

  /// Pas d'une cascade de panneaux ou de sections (= [stagger]).
  static const Duration panelStep = Duration(milliseconds: 60);

  /// easeOutCubic du kit (= [outCurve]).
  static const Curve easeOut = Cubic(0.215, 0.61, 0.355, 1);

  /// easeInCubic du kit (= [inCurve]) : les sorties.
  static const Curve easeIn = Cubic(0.55, 0.055, 0.675, 0.19);

  /// « Ressort doux » : départ vif, arrivée très douce, sans dépassement
  /// (cubic-bezier(.2, .8, .2, 1) ; les variantes (.2, .75, .2, 1) de la
  /// maquette s'y rangent, voir [glide]).
  static const Curve spring = Cubic(0.2, 0.8, 0.2, 1);

  /// Trajet : cubic-bezier(.45, .05, .35, 1).
  static const Curve travelCurve = Cubic(0.45, 0.05, 0.35, 1);

  /// Aller-retour doux (tremblement, pulsation).
  static const Curve inOut = Curves.easeInOut;

  /// « Enregistrement… » reste lisible avant le tampon « Versement annulé ».
  static const Duration finReceiptSaving = Duration(milliseconds: 500);

  /// Documents v2 (§6.2, M4) : la rayure de la barre, l'envol vers l'onglet
  /// et la ligne qui flashe.
  static const Duration docStripe = Duration(milliseconds: 600);
  static const Duration docFlight = Duration(milliseconds: 900);
  static const Duration docRowFlash = Duration(milliseconds: 2400);

  /// RH · Présences ▸ fenêtre d'un agent (§6.2) : les jours éclosent en
  /// 320 ms, 22 ms d'écart ; les cases de l'année en 400 ms.
  static const Duration hrPresFileDay = Duration(milliseconds: 320);
  static const Duration hrPresFileDayStep = Duration(milliseconds: 22);
  static const Duration hrPresFileHeat = Duration(milliseconds: 400);

  /// RH · Présences ▸ Registre (§6.2) : le voile balaie la ligne ([standard]),
  /// puis elle part ; la pastille d'un statut éclot, une vague traverse la
  /// ligne ; « Tout le monde est pointé » éclot.
  static const Duration hrPresRegLeave = Duration(milliseconds: 300);
  static const Duration hrPresRegPill = Duration(milliseconds: 380);
  static const Duration hrPresRegWave = Duration(milliseconds: 600);
  static const Duration hrPresRegBloom = Duration(milliseconds: 350);

  /// RH · Présences ▸ Tableau de bord (§6.2 M1) : les points de la tendance
  /// éclosent après le tracé, 70 ms d'écart.
  static const Duration hrPresDashDot = Duration(milliseconds: 350);
  static const Duration hrPresDashDotStep = Duration(milliseconds: 70);
}
