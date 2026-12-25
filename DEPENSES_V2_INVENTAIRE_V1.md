# Dépenses v2 — inventaire de l'existant et besoins par page

Relevé le 2026-12-25 sur `feat/v2-expenses`, depuis `origin/v2` (`c02887c43`).
Lecture du code seule : rien n'a été exécuté. Chaque case se coche dans la v2
avant la recette.

Abréviations : `ex/` = `lib/features/expense/`, `pr/` = `ex/presentation/`,
`py/` = `lib/features/payroll/`.
Specs : `Depenses-{Registre,Validations,Salariales,Tableau-Bord}-V2-Spec.html`.

## 0. Décisions reçues (2026-12-25, relayées par la session back)

| Sujet | Décision |
|---|---|
| Approuver, refuser, viser, signaler | direction seule (`expense.decide`), réseau exigé |
| Constater un paiement | possible hors ligne |
| Dépôt en banque | reste dans le formulaire, hors totaux |
| Avances au personnel | hors totaux partout en v2 |
| Budget | hors périmètre |
| Supprimer | accord technique front/back : `deleted_at` conservé, ligne affichée « annulée », hors totaux |

## 1. Ce que l'existant garantit (à ne pas perdre)

### Lecture
- [ ] Registre et file lus **en entier dans la base locale**, tous filtres et totaux calculés en mémoire — `ex/data/local/expense_read_dao.dart`.
- [ ] Descente par pages de 50, sans borne d'ancienneté, fil complet joint à chaque dépense — `ex/data/repositories/expense_pull_repository_impl.dart:61`.
- [ ] Un droit `hr.pay.read` gagné relance la descente depuis le début : une avance reçue sans ce droit arrive **sans son bloc R.H.** — `ex/data/local/expense_rh_visibility.dart`.
- [ ] Type masqué : il nomme encore ses dépenses ; il n'est plus proposé en saisie — `pr/pages/expense_register_actions.dart:320`.
- [ ] Un statut inconnu se lit « en attente », un mode inconnu « autorisation », un visa inconnu « à viser » — `ex/domain/entities/expense_enums.dart`.
- [ ] Tri du registre : jour décroissant, sans numéro d'abord, puis numéro décroissant — `ex/domain/services/expense_register_query.dart:137`.
- [ ] Recherche sans casse ni accents sur intitulé, fournisseur, numéro, type et description — `:158`. **La v2 y ajoute le demandeur.**
- [ ] La file ignore la période — `pr/projections/expense_queue_view.dart`.

### Circuit
- [ ] Transitions : en attente → approuvée, refusée, retirée ; approuvée → payée ; toute décision → en attente (annulation) ; refusée ou retirée → en attente (renvoi). Une déclaration payée ne va que vers annulée, définitivement — `ex/domain/services/expense_transitions.dart`.
- [ ] Trois filtres cumulés pour offrir un geste : état, propriété (par identifiant, jamais par nom), permission — `ex/domain/services/expense_gesture_policy.dart`, `pr/helpers/expense_gesture_access.dart`.
- [ ] Modifier : sa propre demande, tant qu'elle est en attente — `pr/widgets/detail/expense_detail_actions.dart`.
- [ ] « Corriger et renvoyer » = deux écritures dans l'ordre, le contenu puis le renvoi ; saisie abandonnée ⇒ aucun renvoi — `pr/pages/expense_register_actions.dart:209`.
- [ ] Commenter ne ferme pas la fiche, et son échec se lit dans le champ — `:182` et alentour.
- [ ] L'état est relu juste avant l'écriture ; s'il a bougé, le geste est abandonné avec son propre message — `ex/data/repositories/expense_repository_impl.dart`.
- [ ] Un geste est daté au moins 1 ms après le dernier message du fil — `:228`.

### Déclaration
- [ ] Proposée seulement avec `expense.declare` — `pr/pages/expense_declaration_actions.dart`.
- [ ] Photo du bon obligatoire (JPEG, PNG ou PDF, 5 Mo), écrite **avant** la ligne — `ex/data/repositories/expense_declaration_repository_impl.dart`.
- [ ] Jamais une avance au personnel ; décaissement jamais dans le futur ; date de la dépense = jour du décaissement.
- [ ] Déclarée par qui détient `expense.decide`, elle **naît visée** ; au-delà de 72 h de retard, le serveur ne pose pas ce visa — `ex/domain/services/expense_declaration_delay.dart`.
- [ ] **On ne vise pas un bon qu'on n'a pas vu** : « Viser » reste grisé tant que la photo ne s'est pas affichée — `pr/widgets/detail/expense_detail_dialog.dart`.
- [ ] « Annuler » caché si la journée de caisse est close ou si la règle n'a pas répondu, et rejugé au moment du geste — `ex/domain/services/expense_declaration_cancellation.dart`.
- [ ] Refusée par le serveur : « à régulariser », hors totaux, jamais effacée ; elle se remplace par une nouvelle déclaration.

### Avances au personnel
- [ ] Déposées depuis la Paie (`ExpenseStaffAdvanceBridge`), pas par le formulaire ; jamais dupliquées ; type non modifiable.
- [ ] Reconnues par le **code du type** `STAFF_ADVANCE`, car le bloc R.H. peut manquer.
- [ ] Payer exige le mois de la première retenue et une preuve ; refus si le mois est clos — `ex/data/repositories/expense_repository_impl.dart:200`.
- [ ] Rouvrir est refusé si une retenue existe ou si le mois est figé.

### Écriture et envoi
- [ ] Une entrée d'outbox par geste ; l'uuid du message est la clé d'idempotence.
- [ ] Seul le plus ancien message en attente d'une dépense peut partir ; un échec condamne la suite — `ex/data/sync/expense_gesture_outbox_handler.dart`.
- [ ] `DECISION_ALREADY_TAKEN` : se réaligner, ne pas rejouer. `TRANSITION_OUT_OF_ORDER` : rejouer, ne pas se réaligner — `ex/data/sync/expense_push_failure.dart`.
- [ ] Dépense purgée au serveur (410) : ligne locale supprimée.
- [ ] Suppression réversible par « Annuler » dans le message ; jamais acceptée par le serveur ⇒ retrait local seul — `ex/data/repositories/expense_repository_impl.dart:376`.
- [ ] Un paiement ou une déclaration en espèces non envoyés retiennent la clôture de caisse — `lib/features/treasury/data/local/cash_pending_probe_sql.dart`.

### Formulaire
- [ ] Le type propose sa devise tant que ni la devise ni le montant n'ont été touchés — `pr/helpers/expense_form_model.dart:49`.
- [ ] Date plafonnée à aujourd'hui ; aucune erreur pendant la frappe ; toucher hors de la fenêtre ne ferme pas.
- [ ] Le statut n'est jamais saisi.

## 2. Registre : existant et v2

**Lit** : `expenses`, `expense_messages`, `ref_expense_types`, taux, rentrée, clôtures de caisse, photo du bon.
**Écrit** : contenu, gestes, déclaration, suppression.

| Élément v2 | Aujourd'hui | À faire |
|---|---|---|
| Période « du … au … » | jour, semaine, mois, année, avec pas précédent / suivant | plage libre ; la spec ne montre plus les pas : vérifier sur capture |
| « Cette année » | depuis le **jour** de la rentrée | depuis le **1er du mois** de rentrée, sur 12 mois (contrat §1.2) ; libellé « depuis le 1er août 2026 » |
| 4 tuiles-filtres | aucune tuile | calcul local sur vecteurs partagés |
| Décaissé | un seul total : approuvées + payées, au jour de la dépense, **avances et dépôts compris** | payées seulement, à `paid_on`, sans avances ni dépôts |
| Jours repliés, 10 par page | 40 lignes de plus, jours ouverts | nouveau |
| Types par famille | puces de types | `family_*` sur `ref_expense_types` |
| Actions sur la ligne | dupliquer seul | approuver, payer, viser, relancer, corriger… |
| N° de bon et son état | absent | colonne `disbursement_slip_number` |
| Source choisie au paiement | fixée à la création | champ au paiement (accordé, M1) |
| Fonds insuffisants | absent | solde espèces ; motif structuré (M3, M4) |
| « Divers » exige une précision | non exigé | règle locale et serveur (B4) |
| Facture facultative au paiement | aucune pièce au paiement | route des pièces jointes, contrat §2.4 |
| Refusées à garder visibles une fois supprimées | supprimées masquées | « annulée », hors totaux |
| Récurrentes (R14) | absent | lot L5 |

## 3. Validations : existant et v2

**Lit** : les mêmes tables que le registre, sans période.
**Écrit** : décision, visa, signalement, relance, retrait.

| Élément v2 | Aujourd'hui | À faire |
|---|---|---|
| Onglet « À viser » pour tous | onglets réservés à `expense.decide` ; les autres ne voient que les demandes | l'ouvrir en lecture |
| Choix À viser / Visée / Signalée | une liste : à viser et signalées ensemble | séparer ; ajouter les visées |
| Rangement par jour, « Sélectionner le jour » | liste plate, sélection ligne par ligne ou totale | nouveau |
| Lot | existe, écrit localement et annonce le succès **avant** l'envoi | réseau exigé, résultat par ligne après accusé |
| Totaux de la file | avances comprises, équivalent en dollars | par devise, « dont {n} avance(s) » |
| Tri « Montant » | équivalent en dollars | dollars d'abord, puis montant (défaut Q10) |
| Retard | tiède à 3 jours, rouge à 5, depuis la date de la dépense | or à 3, rouge à 7, depuis `submittedAt` |
| Payer depuis la file | carte « approuvées » sous la file | tuile vers le registre filtré |
| Viser depuis la carte | seulement depuis la fiche | **conflit avec « photo vue »** (B1) |
| Signaler sur la carte | fenêtre de motif | formulaire dans la carte |

## 4. Dépenses salariales : ce qui existe dans la Paie

Page neuve, mais les données et les gestes existent déjà en local.

| Besoin v2 | Source existante |
|---|---|
| Ordre de paiement | `payrolls` + `payroll_lines` ; dérivable, aucun numéro stocké (`OP-AAAAMM` se calcule du mois) |
| Net, versé, reste, différé | `PayrollSettlement` — `py/domain/entities/payroll_settlement.dart` |
| Verser un agent | `PayrollPayDialog` et `DisbursePayrollUseCase` : acomptes, trois modes, hors ligne |
| Part du mois proposée par défaut, raccourcis 50 % et 30 % | déjà en place — `py/presentation/widgets/dialogs/payroll_pay_amount.dart` |
| Annuler un versement | déjà en place : le dernier seulement, motif obligatoire |
| Journal des décaissements | `payroll_disbursements` + `salary_advances` ; écran à créer |
| Rapprochement, caisse du jour, fiche agent | calculables en local ; écrans à créer |
| Versement en lot | **absent** : une boucle de versements, référence commune |

À conserver :
- [ ] Rien ne se verse tant que les lignes figées ne sont pas descendues (`awaitingFrozenLines`).
- [ ] Le geste est rejugé sur le livre du moment, pas sur celui de l'ouverture — `py/presentation/widgets/ledger/payroll_ledger_actions.dart:201`.
- [ ] Un versement refusé reste « à régulariser », il n'est jamais effacé.
- [ ] Droits : `hr.pay.read` pour lire, `hr.pay.write` pour verser.

Écarts :
- Le virement exige une référence, sans longueur minimale sur la tablette ; la spec et le serveur (`PayrollDisbursementInput`) en veulent 6. Une référence trop courte part donc en outbox puis est refusée : à contrôler dès la saisie.
- L'état de paie (EP) n'a **aucune colonne de signature par agent** (seulement économe, caisse, direction) : ce n'est pas une feuille d'émargement.
- La spec suppose des dollars seuls ; la Paie accepte la devise de chaque contrat (B6).

## 5. Tableau de bord : existant et v2

**Lit** : `GET /expense-stats/dashboard`, en ligne, sans cache. **N'écrit rien.**

- [ ] Francs et dollars jamais additionnés ni convertis.
- [ ] Heure du calcul affichée ; une réponse en retard n'écrase pas la plus récente.
- [ ] Année courante ou précédente seulement : le serveur exige l'identifiant de l'année.
- [ ] Toucher un poste ouvre le registre filtré ; la période est partagée avec le registre, par compte et par école.
- [ ] Tendance absente ⇒ aucun pourcentage, jamais « 0 % ».

À ajouter au serveur : salaires versés et restants, reste à payer « à ce jour » hors avances, visas et signalements, points « à traiter », familles, sources, délais moyens, série de l'an dernier, paiements à fonds insuffisants.
Côté front : cache de la dernière réponse, datée.

## 6. Points réglés avec le contrat

Contrat **figé le 2026-12-25**. Reste ouvert : B5, chez l'utilisateur. B13 (feuille d'émargement) : avenant avant L3.

| Id | Point | Proposition front |
|---|---|---|
| B1 | La carte « Viser » de la spec contourne la règle « photo vue » | garder la règle : actif sur la carte une fois la vignette affichée |
| B2 | Attendre l'accusé : `SyncEngine.flush()` rend « ignoré » si un envoi est déjà en cours, et l'entrée peut rester en attente | le front attend l'état du **message**, avec un délai ; passé ce délai : « en cours d'envoi », jamais « refusé » |
| B3 | Pièces jointes (contrat §2.4) : une par nature suffit à la maquette | l'envoi d'une pièce ne doit jamais retenir le paiement qui la suit |
| B4 | Précision obligatoire pour « Divers » | nouveau code 422 ; ne pas l'opposer aux tablettes v1 |
| B5 | Dépense payée par banque ou mobile money : la supprimer reste possible | à confirmer avec l'utilisateur : même refus que pour les espèces ? |
| B6 | Salaires dans une autre devise que le dollar | un bloc par devise, comme le reste du module |
| B7 | Une dépense annulée puis restaurée : que devient l'état du bon ? | le bon reprend l'état de la dépense, même numéro |
| B8 | « Depuis l'ouverture de la caisse » | **RÉGLÉ** : 1er du mois de rentrée, déduit de `ref_academic_years.start_date`, jamais l'ouverture de caisse |
| B9 | Paiement hors ligne : pas de solde fiable | aucune alerte affichée hors ligne ; le serveur ne refuse pas et peut signaler après coup |
| B10 | Paiement hors ligne d'une source différente de celle de la demande | la sonde de clôture locale doit lire la source **du paiement** |

| B11 | Familles : le contrat isole « Transports 61 » ; les captures le rangent dans les Achats | voir ci-dessous |
| B12 | Libellé court et comptes affichés (« Achats », « comptes 60 »), absents du contrat | `familyShortLabel`, `familyAccounts` |
| B13 | La feuille d'émargement n'existe pas | pièce distincte, ou pas de bouton en L3 |

Familles lues sur les captures (Registre « Types », Tableau de bord « Famille ouverte ») :

| Libellé long | Court | Comptes | Rubriques |
|---|---|---|---|
| Achats et consommables | Achats | 60 | Fournitures, Matériel, Électricité & eau, Carburant & transport |
| Services extérieurs | Services | 62-63 | Entretien, Internet, Sécurité |
| Activités et charges diverses | Activités & divers | 65 | Événements, Divers |
| Hors dépenses | Hors dépenses | aucun | Avances (et dépôt en banque) |
| Salaires (personnel) | n/a | 66 | tableau de bord seulement |

« Impôts » n'apparaît que dans le panneau Budget, hors périmètre.

## 7. Base locale

- Paliers occupés : v209 (Résultats), v210 (Boutique). Dépenses v2 : **v211 et suivants**.
- `ref_expense_types` : `family_code`, `family_label`, `family_order`. Famille absente ⇒ « Autres ».
- `expenses` : `disbursement_slip_number`, `submitted_at`, source du paiement, `insufficient_funds_reason`. **En fin de table**, sinon une base montée diffère d'une base neuve.
- Lignes déjà descendues : elles n'auront pas les nouveaux champs sans nouvelle descente. Prévoir de remettre à zéro le curseur `expenses@{école}` au palier.
- Nouvelle table : dernière réponse du tableau de bord.

## 8. Composants v2 déjà disponibles

Dans `lib/core/components/` : bandeau et onglets (`banners/kuba_banner_*`), entête sombre de fenêtre (`dialogs/eteelo_dialog_dark_header`), motif (`dialogs/eteelo_reason_dialog`), tampon de confirmation (`motion/et_confirm_overlay`), chiffres qui montent, éclat, appui, mouvement de ligne (`motion/`), repli (`motion/eteelo_disclosure`), graphiques (`charts/`), champ de recherche (`search/eteelo_search_field`), pastille de filtre (`results/results_filter_chip`), note hors ligne (`states/dashboard_offline_note`). Réseau : `OnlineOnly` et `NetworkStatusCubit` (`lib/core/offline/`).

## 9. Code et tests touchés

- Extérieur au module : la Paie et la Trésorerie importent `features/expense` ; changer l'entité `Expense` les touche.
- Tests à relancer d'abord : `test/features/expense`, `test/features/payroll`, `test/features/treasury`, `test/core/database`.
- Navigation : trois sous-menus existants ; **Dépenses salariales** est à ajouter au menu, à l'accueil, au routeur, au `shell_screen` et au registre des droits.
