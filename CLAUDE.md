# CLAUDE.md — school_app_flutter

Guide opérationnel pour Claude Code sur ce projet.
Pour les patterns détaillés (Retrofit, BLoC, FeatureScope…), lire **AGENTS.md**.

---

## Stack en une ligne

Flutter + Clean Architecture (3 couches) · flutter_bloc · GetIt · Dio + Retrofit ·
GoRouter · SQLCipher (offline) + FlutterSecureStorage · dartz (`Either<Failure, T>`).

## Commandes essentielles

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs   # après tout @RestApi / @JsonSerializable
flutter gen-l10n                                                  # après modif app_fr.arb / app_en.arb
flutter analyze
flutter test
flutter run

# Design system de Claude Design (jetons, seuils, composants) — après une
# évolution de lib/core/theme, lib/core/constants ou des composants partagés
dart run scripts/design_system/export_design_system.dart --out <dossier> --merge <tokens.json publié>

# Première fois après clone — activer les hooks locaux Git
bash scripts/install_git_hooks.sh
```

Si `build_runner` casse : `flutter clean` puis relancer (cf. AGENTS.md §"When Build Runner Fails").

## Règles non-négociables (ne pas enfreindre sans demander)

1. **Either pattern partout** — toujours `.fold()`, jamais d'unwrap direct de `Left`/`Right`.
2. **BLoCs en `registerFactory`** dans `lib/core/di/injection.dart`. Jamais singleton.
3. **Models → Entities dans le repository** (via `.toEntity()`), jamais dans le BLoC.
4. **Zéro string UI hardcodée** → tout passe par `AppLocalizations` (`app_fr.arb` + `app_en.arb`).
5. **Zéro couleur/dimension/style hardcodés** → `AppColors`, `AppDimensions`, `AppTextStyles`.
6. **Zéro endpoint en dur** → `AppConstants`.
7. **Cible ~250 lignes max par fichier** — au-delà, décomposer en widgets/usecases.
8. **`mounted` guard après chaque `await`** dans un `StatefulWidget`.
9. **`buildWhen` / `listenWhen`** dès qu'un rebuild partiel est possible.
10. **États (chargement / vide / erreur) via les widgets partagés** — jamais de spinner ni `StateCard` ad hoc pour une zone de résultats. Chargement → `EteeloListSkeleton` / `EteeloSkeletonBox` (reduced-motion respecté). Vide → `EteeloEmptyResult` (médaillon pointillé + action). Erreur → `EteeloErrorResult` via un wrapper `XxxResultsErrorState` (anatomie 4 types : réseau / 401 / 403 / 500, 403 ne propose jamais « Réessayer »). Détails dans AGENTS.md §"États partagés".
11. **Formatage des champs texte par défaut** — `EteeloTextInput` capitalise
    seul (mot par mot pour une identité, première lettre pour un texte libre).
    C'est l'**exception** qui se déclare (`EteeloTextCapitalization.none`),
    jamais la règle.
12. **Recherche bi-mode → bascule exclusive** (`SearchModeSwitch` /
    `BiModeSearchForm`), jamais deux blocs concurrents reliés par un « OU ».
    Classe en premier, identité en second ; seuls les critères du mode actif
    partent. Détails dans AGENTS.md §"Formulaires de recherche".
13. **Un écran neuf tient sur tous les formats dès sa première version** —
    téléphone 360×740, 7″ et 10″ dans les deux sens, poste 1440/1920, texte
    ×1,3. Seuils pris dans `AppBreakpoints`, cibles ≥ 48 dp, raccourcis
    (`PageActionShortcut`), filtres dans l'adresse, test de formats. Pas de
    passe responsive après coup. Détails dans AGENTS.md §"Écran neuf".
14. **Tableau de bord = une seule source serveur** — chiffres, liste et PDF
    sur les mêmes paramètres ; le PDF d'une liste nominative est composé par
    le serveur, jamais sur l'appareil.

## Branche `v2` — refonte (décidée le 2026-12-14)

La v2 (refonte d'écrans, de parcours et de certains contrats) se construit sur
la branche longue `v2`, en front **et** en back (même nom des deux côtés).
Elle n'est exposée à aucun utilisateur avant la bascule.

1. **`main` = prod, figée** — n'y entrent que les correctifs majeurs.
   Tout correctif fusionné dans `main` est fusionné dans `v2` **le jour même**
   (`git merge`, jamais de rebase de `v2`).
2. **Chantiers** — `feat/v2-<sujet>` partent de `v2` et y reviennent par PR
   (base `v2`, jamais `main`). Le gabarit et les règles non-négociables
   ci-dessus valent aussi en v2.
3. **Paliers de base hors ligne séparés** — `main` garde la suite v101, v102…
   (correctifs seulement) ; la v2 démarre à **v200**
   (`AppConstants.offlineDbSchemaVersion`). Le passage v1 → v2 est une
   **migration de bascule** testée sur une copie de vraie base de tablette,
   pas seulement sur une base neuve. Côté back, V500+ réservé à la v2
   (cf. CLAUDE.md du back).
   **Correctif de base venu de `main`** : une tablette v2 déjà au-delà de
   v200 ne rejoue jamais un palier v10x (le moteur ne fait que monter, pas
   d'équivalent de `out-of-order`). Tout palier de `main` fusionné dans `v2`
   est donc **recopié en un nouveau palier v2** (v2xx suivant), écrit pour
   être rejoué sans risque (`IF NOT EXISTS`, colonne testée avant
   `ALTER TABLE`, mise à jour de données idempotente). Le palier v10x
   d'origine reste tel quel pour les bases v1 qui montent à la bascule.
4. **Contrats** — un contrat v2 par chantier, figé avant de coder ; chaque
   contrat liste ce qu'il **casse** par rapport à la v1 (pour préparer la
   bascule). Les contrats v1 ne sont pas modifiés depuis `v2`.
5. **Bascule — invariants money-grade** : la v2 vide l'outbox v1 avant de
   migrer (ou refuse de démarrer tant qu'elle ne l'est pas) ; le back expose
   une version minimale d'app, en dessous l'app demande la mise à jour au lieu
   d'appeler des routes disparues.
   **Coexistence (décidée le 2026-12-14)** : après la bascule, le back v2
   sert encore la v1 pendant **quelques jours** (durée fixée dans le plan de
   bascule), puis relève la version minimale. Conséquences pour chaque
   contrat v2 :
   - les routes v1 restent servies pendant la coexistence, et une entrée
     d'outbox v1 qui arrive après la bascule est acceptée telle quelle
     (jamais perdue, jamais rejouée deux fois) ;
   - la synchro v1 (`/sync`) continue de livrer des données lisibles par une
     tablette v1 : pas de valeur d'énum, d'état ou de champ obligatoire
     nouveau qu'elle ne saurait pas lire — sinon le contrat dit comment le
     back le replie pour la v1 ;
   - les routes v1 ne sont retirées qu'après la coexistence, dans un lot
     séparé.
6. **Environnements** — aucun build v2 sur les canaux de mise à jour
   staging/prod : back v2 + base v2 dédiés (staging-v2), canal de MAJ propre,
   et pour la recette une variante d'app distincte (identifiant d'app, base
   locale) installable à côté de la v1. Ne jamais lancer `build_*` /
   `release_prod` vers staging ou prod depuis la ref `v2`.

## Modules (`lib/features/`)

| Module | Rôle | Spécificités |
|---|---|---|
| `auth` | Login, OTP, reset password, JWT | flow complexe · voir `lib/features/auth/CLAUDE.md` |
| `splash` | Écran d'attente initial | bloque la navigation via `AcademicYearContextBloc` (gate) |
| `home` | Dashboard post-connexion | pattern standard |
| `student` | CRUD élèves | pattern standard |
| `classes` | Gestion des classes | pattern standard |
| `enrollment` | Inscriptions des élèves | utilise `FeatureScope` (cf. AGENTS.md §11) ; **tableau de bord v2** (refonte v2, 2026-12-15) : trois onglets (Vue d'ensemble, Élèves, Réinscription) **calculés par le serveur** (`/enrollment-dashboard/*`, contrat `INSCRIPTIONS_TDB_V2_CONTRAT_BACK.md` côté back), onglet, période et filtres dans l'adresse ; l'écran v1 (`enrollment-stats`, entrées, registre PDF local) est **supprimé** ; le filtre Arriérés n'est jamais envoyé sans `arrearsAvailable` (422) ni gardé après un 403 |
| `attendances` | Présences | pattern standard |
| `academic_year` | Contexte académique (année courante/précédente + cycles/niveaux) | remplace l'ex-module `bootstrap` — lecture 100% locale du référentiel Inscription (`ref_academic_years`/`ref_school_level_groups`/`ref_school_levels`), scopée par école (`CurrentUserContext`) ; `AcademicYearContextBloc` sert aussi de gate de navigation |
| `finance` | Paiements et frais scolaires ; le tableau de bord Finances lit les **encaissements** (tous moyens de paiement, année affichée) — la caisse en espèces, elle, vit dans `treasury` | voir aussi `FINANCE_MOTION_MAP.md` ; décision du 2026-11-15 : l'écran Encaissements perd le mot « caisse » (pas encore fait) |
| `recouvrement` | Où en est la dette : tableau de bord (frais, périmètre, règle « en ordre », taux, classement des classes, liste nominative verte/rouge, simulation de renvoi) + contrôle nominatif par classe | ex `fee_control`, renommé le 2026-09-10 (`RECOUVREMENT_PLAN.md`) ; **v2 (2026-11-22)** : le **tableau de bord est calculé par le serveur** (`GET /finance-stats/recovery/dashboard` et `/students`, exports `students.pdf` pièce `ER` / `.xlsx`) sous `finance.stats.read` (+ `finance.charge.read` pour la liste), dernière photo datée hors ligne pour la dernière question seulement (`recouvrement_dashboard_cache`, palier v87) ; le **contrôle des frais reste local**, maille classe (un seul champ, « Non affectés » en dernier), exports par `POST /finance/relance-list` au format v2 (`filter` vérifié ligne par ligne) ; la règle « en ordre » (`RecoveryStanding`) est vérifiée contre les vecteurs partagés du back (`test/fixtures/recouvrement/recovery-status-vectors.json`) ; jamais de conversion entre devises ; la question des deux pages vit dans l'adresse |
| `documents` | Éditique — émission des pièces PDF scellées (attestation, note de perception, reçu, relevé, quitus) | **socle only, aucune UI** · 100% online (pas d'outbox) · seul module à réponses binaires · RL/QT NON idempotents : jamais de rejeu automatique (cf. `UncertainOutcomeFailure`) · bulletin hors périmètre |
| `hr_personnel` + `staff` | RH · Personnel v2 : Tableau de bord, Fichier du personnel, Page agent (une seule page : consultation, modification, création) | `hr_personnel` porte les écrans du tableau de bord et du fichier, `staff` la page agent, les données et la sync ; tableau de bord **serveur** (`/hr/staff-stats`) avec repli calculé sur la tablette, règles communes vérifiées par vecteurs partagés ; fiche, contrat et pièces = trois envois en séquence par agent (outbox) ; un contrat refusé se corrige, se renvoie ou s'écarte, jamais effacé en silence ; matricule provisoire `PROV-AG-…` **à l'écran seulement** ; salaires sous `hr.pay.read`, pièces sous `hr.document.read` (préfet et comptabilité ne voient que le **nombre** de dossiers incomplets, en ligne) ; onglets en consultation et modification, étapes en création seulement ; palier v213 ; scénarios `tnra/scenarios/rh_personnel/` |
| `hr_presence` + `staff` | RH · Présences v2 : Tableau de bord, Registre du jour, Fiche individuelle (et la fenêtre d'un agent), Récapitulatif pour la paie | `hr_presence` porte les écrans, `staff` les pointages, leur synchronisation et leurs gestes ; écriture 100 % outbox ; **lecture au serveur (`/hr/attendance-stats`) quand tout est envoyé, sinon calcul sur la tablette** avec les mêmes règles — le Registre et « Ce matin » lisent toujours la tablette ; taux = (présents + retards) ÷ jours **pointés**, profil à partir de 10 jours pointés ; jour validé = figé, mais une absence se justifie jusqu'à la clôture du mois ; pièce jointe d'une justification envoyée **après** elle ; « Retenir » une absence reste sur la tablette (`hr_absence_retentions`, palier v215) ; clore demande `hr.attendance.write` + `manage`, rouvrir `write` + `reopen` ; les fenêtres de `lib/core/presence` sont partagées avec l'appel des élèves : l'habillage kuba s'y demande (`popin` / `kuba`), il n'est jamais le défaut ; contrat `RH_PRESENCES_V2_CONTRAT_BACK.md` ; TNRA `tnra/scenarios/rh_presences`, à trois dates simulées |
| `payroll` | Paie du personnel (RH, sous-module C) : paiements et leur circuit économe → direction, versements, dossiers des salariés, avances, arriérés, bulletins | la tablette **calcule pour afficher**, le serveur **recalcule pour figer** (même moteur en centimes, empreinte `linesDigest` sur VALIDATE, refus `PAYROLL_STALE` ⇒ écran de confrontation) ; lecture 100 % locale, écriture 100 % outbox, ordre par mois / ligne / avance via `OutboxDao.hasOlderPending` ; un versement refusé n'est **jamais effacé** (« à régulariser ») ; bulletin BP scellé en ligne, provisoire local avant validation ; contrat : pages back `WqqLRf9TJxcMJax7PRk3Wb` et tablette `J5apq7bAc9dLGvVZyby7at` ; **v2** (`feat/hr-payroll-v2`, palier v68) : cinq retenues réglées par école (absence via les jours prestés du Pointage M−1 — retenue seulement si l'école l'active), taux du mois / montant fixe, versements multiples bornés par le reste, registre des arriérés (sous-menu `paie-arrieres`), avance = dépense `STAFF_ADVANCE` (bloc `rh`, PAY `advance`) ; contrats v2 : doc back `FHz5hh9iQb3mSqnDrnCj9Y`, tablette `BycHUTmiPbngkS2d4JzFzn` ; **retenues de l'école** (palier v74) : rubriques propres à l'école, catalogue dans `paie-configuration`, saisies agent par agent, hors finance, formule 3 inchangée — contrat `KTVmyRefKXA7LaVkMmXMWN`, plan `BnUqg1b9nWEdFJj5YDqRCp` ; **Paie v2, tableau de bord et configuration** : le tableau de bord vient du serveur (`/hr/payrolls/{mois}/dashboard`), dernière réponse gardée par compte, mois et filtre (`payroll_dashboard_cache`, palier v221), jamais sur un refus ni pour une recherche ; ses liens passent par `PayrollDashboardLinks` (dans la coquille) ; la configuration s'enregistre **en ligne** sur la version vue (409 ⇒ relire, jamais rejouer), la saisie vit dans `PayrollConfigDraft`, l'écart et l'historique partagent les noms du serveur (`PayrollSettingsDiff`), une liste de l'école s'archive ; seules les retenues de l'école gardent l'outbox ; **l'ancien livre du mois (`paie`) est retiré** : ce qu'il faisait sur un mois est dans Paiements, période = un mois (`PaymentsMonthTools` : rouvrir, état de paie, recueil, envoi des bulletins par WhatsApp ; `PaymentsMonthNotices` : gestes et retenues refusés), et son adresse y mène (`legacyHrShellRedirect`) |
| `cotes` | Résultats ▸ Saisie des notes : la cote finale par (élève, cours, colonne), en vue bulletin | une cote prime sur la moyenne des évaluations ; chargement en ligne par classe (ETag) mis en cache, écriture 100 % outbox par lots de 200 ; **la frappe recalcule en mémoire, la cote ne s'écrit qu'en quittant la case** ; sous `academics.grade.enter` (`GRADE_CLERK`, directeur) ; la tablette enseignant ne fait que lire (`ref_cote_cours`) ; contrat : doc `T7B9zXKUgrSWVtkLiYtVa7` ; palier v77 à livrer **après** les retenues de l'école (v74-v76) |
| `school_programmes` | Orga pédagogique ▸ Programmes (`op-prog`) : le programme commun d'une matière à un niveau, l'avancement de chaque classe, l'ordre des chapitres, les leçons laissées de côté | **en ligne** (lecture et gestes), aucune outbox ; droit `academics.programme.manage` (direction, conseiller pédagogique) ; part vue, attendu et retard **calculés par le serveur** ; chaque geste porte la `revision` et rend le programme entier, `PROGRAMME_CHANGED` ⇒ on relit, jamais de rejeu ; un chapitre commencé garde sa place et sa période, aucun autre ne passe devant lui (`ChapterOrder`) ; un chapitre d'enseignant ne se réécrit pas, il s'adopte ; à ne pas confondre avec `course_programme` (les chapitres de classe et leur envoi, hors ligne : sans écran depuis la v2, mais ses envois servent encore aux saisies v1 en attente sur les tablettes) |
| `teacher_courses` | Cours ▸ Mes cours (`course-programme`) : un cours par matière et par niveau, pour toutes les classes de l'enseignant ; ses chapitres ajoutés ; la leçon citée au journal | **lecture 100 % locale** (programme du niveau + suivi des leçons descendus), écriture 100 % outbox ; rend la même forme que Programmes (`ProgrammeDetail`), d'où les composants partagés de `school_programmes/presentation/widgets` ; l'avancement est calculé sur la tablette et vérifié contre les vecteurs partagés du back (`class_progress_vectors_test`) ; un chapitre ajouté reste « Sur la tablette » jusqu'à l'accusé ; au journal, `lessons` (`JournalProgrammes`) prime sur les chapitres du cours ; l'**écran Chapitre** (`ChapterPage`, adresse `chapitre` / `partie` / `lecon`) : lire et rédiger une leçon en blocs (enregistrée après chaque pause et à la fermeture), « Ne pas traiter » par classe avec un motif, objectifs atteints par classe, préparation et notes ; un geste = une entrée d'outbox déterministe qui pose l'état entier (`LessonGesture`) ; un chapitre commencé ne se supprime pas ; les fractions s'écrivent `[[1/2]]` |
| `treasury` | Trésorerie : les **caisses en espèces**, une par devise (USD, CDF) — configuration, clôture du soir, tableau de bord | **en ligne** (lecture et gestes), aucune outbox ; montants en centimes pour les deux devises, jamais additionnés ni convertis ; un refus métier se lit dans `detailCode` (`guardTreasury`, car l'intercepteur réduit tout 409 à un conflit muet) ; droits `treasury.read` (caissière, préfet), `treasury.close` (caissière, promoteur), `treasury.register.write` (promoteur) ; contrat : PR back #222 (`openApi.yaml`, tag Treasury), spec `Tresorerie-V1.4-Spec.html` ; livré : Configuration (`tr-config`), Clôture de caisse en vue journalière (`tr-cloture`) — la clôture n'est offerte qu'en ligne et sans fait d'argent encore sur la tablette (`CashPendingProbe`, **toutes dates confondues**) ; une ligne arrivée après une clôture se règle sur sa propre journée ; une caisse close aujourd'hui retient tout nouvel encaissement en espèces de sa devise (versement, remplaçant d'une correction, vente boutique) par `CashRegisterLock`, lu dans `treasury_closures` (flux `treasury.closures`, palier v80) ; vues hebdo/mensuelle (`GET /treasury/periods`, PR back #228) ; tableau de bord (`tr-dash`, `/overview` + `/evolution`, granularité choisie par le serveur) ; rapports A5/A6 et barre B6 (contrat PR back #229 : rien n'est stocké, l'id encode type et plage, le fichier est généré à chaque appel, partage = le fichier lui-même) — le journalier reste verrouillé dans Clôture tant que la journée n'est pas close (R12, règle d'écran) ; **signataires des rapports** (Configuration, promoteur) : `PUT` de toute la liste gardé par `expectedUpdatedAt` renvoyé tel que reçu (microsecondes), `409 SIGNATORIES_CHANGED` ⇒ la liste actuelle remplace la saisie, jamais de rejeu ; un rapport `archived` a figé les siens ; **v2** (`feat/v2-treasury`, palier v214, contrat back PR #284) : bandeau à tuiles et onglets, vue et date dans l'adresse, **dernière photo datée hors ligne** (`treasury_snapshots`, `TreasurySnapshotStore`) — jamais sur un refus ni une panne serveur, et aucun geste sur une photo ; un rapport s'ouvre dans le lecteur commun (`CashReportViewer(reader: true)`) ; montants négatifs au vrai signe moins (`TreasuryFormat`) ; nom de l'élève coupé au **dernier** « — » pour un frais (`MovementColumns.split`) ; vérifié par `tnra/scenarios/tresorerie` à date simulée (`tnra/horloge`) |
| `expense` | Dépenses de fonctionnement : registre, tableau de bord, **file de validation**, et le **circuit** (une dépense est une demande — déposée, tranchée, puis payée) | plan et état dans `DEPENSES_PLAN.md` (partie I = V1, partie II = v2) ; lecture 100 % locale, écriture 100 % outbox ; un geste = **une** entrée d'outbox, en séquence par dépense (le fil est le registre d'ordre) ; les sept routes de geste sont livrées par le back (v0.17.0) et le circuit est en prod ; pas d'auto-approbation interdite : la direction tranche aussi ses propres demandes (A11 abandonnée) ; **v3 — déclarer puis viser** (`DEPENSES_PLAN.md` partie III, contrat `8oKtzW4JJynUbo17eSchK5`, palier v89) : une dépense peut naître **déclarée** (payée, photo du bon obligatoire, une entrée d'outbox multipart `EXPENSE_DECLARATION`), puis être visée ou signalée (`expense.decide`) ; le droit `expense.declare` est l'interrupteur ; une déclaration refusée n'est jamais effacée (« à régulariser », hors totaux) ; l'annuler = `reopen` → `RETRACTED`, caché si la journée de caisse est figée ; **v2 (refonte, palier v211)** : quatre écrans `register_v2`, `queue_v2`, `salaries_v2`, `dashboard_v2` (les écrans v1 sont retirés) ; décider et viser = direction, réseau exigé, confirmés sur l'accusé du serveur ; payer reste possible hors ligne ; une dépense payée ne se supprime jamais ; avances et dépôts en banque hors totaux ; retard à 7 jours ; tableau de bord calculé par `GET /expense-stats/overview`, dernière réponse gardée par compte et par période ; contrat `DEPENSES_V2_CONTRAT_BACK.md` (dépôt back) |

## Fichiers où atterrir en premier

| Pour... | Aller voir |
|---|---|
| Patterns détaillés (BLoC, Retrofit, Model, FeatureScope) | `AGENTS.md` |
| Gabarit de spec front (besoin, écrans, états — sans BLoC) | `SPEC_TEMPLATE.md` |
| Demander une spec à Claude Design (prompts types) | `SPEC_PROMPT_DESIGN.md` |
| Templates de nouvelle feature | `FEATURE_TEMPLATE.md`, `QUICK_TEMPLATE.md`, `USAGE_GUIDE.md` |
| Index général de la doc | `INDEX.md` |
| Registrations DI | `lib/core/di/injection.dart` |
| Routes & redirect logic | `lib/router/app_router.dart`, `lib/router/app_routes_names.dart` |
| Types de Failure | `lib/core/error/failures.dart` |
| Couplage Auth ↔ Contexte académique (ex-Bootstrap) | `lib/main.dart` |
| Référence de test BLoC | `test/features/auth/presentation/bloc/auth_bloc_test.dart` |

## Fichiers générés (ne PAS éditer à la main)

- `lib/**/*.g.dart` (json_serializable, retrofit)
- `lib/l10n/app_localizations*.dart` (flutter gen-l10n)
- `lib/gen/`, `lib/generated/`
- `.dart_tool/`, `build/`

Pour modifier → éditer la source (`.dart` annoté, `.arb`) et relancer le générateur.

## Workflow "nouvelle feature" (résumé)

1. Créer `lib/features/{feature}/{data,domain,presentation}/…`
2. Domain → Data → Presentation (cf. `FEATURE_TEMPLATE.md`)
3. Enregistrer dans `injection.dart` (ordre : DataSource → Repository → UseCase → BLoC)
4. Route dans `app_router.dart` + constante dans `app_routes_names.dart`
5. Strings FR + EN dans `lib/l10n/`, puis `flutter gen-l10n`
6. `build_runner` si modèles/Retrofit
7. Tests miroir dans `test/features/{feature}/`

## Checklist avant commit

- [ ] `flutter analyze` clean
- [ ] `flutter test` vert
- [ ] `build_runner` relancé si modèle/Retrofit touché
- [ ] Strings ajoutées dans **les deux** `.arb` + `gen-l10n` relancé
- [ ] Chaque `Failure` mappée dans `_mapFailureToMessage()` du BLoC
- [ ] Pas de string/couleur/dimension hardcodée
- [ ] `FeatureScope` ferme bien son BLoC dans `dispose()` si scopé
- [ ] Écran neuf : test aux formats de référence (+ texte ×1,3), aucun seuil
      hors `AppBreakpoints`, cibles ≥ 48 dp (AGENTS.md §"Écran neuf")

## Langue & ton

- Commits, PR, commentaires de code en **français**.
- Code (identifiants, types) en **anglais**.
- Strings UI : sources dans `app_fr.arb`, traduites dans `app_en.arb`.
