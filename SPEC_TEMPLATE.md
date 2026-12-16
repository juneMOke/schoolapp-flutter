# Gabarit de spec front — besoin & écrans

> **Principe** : la spec décrit le **besoin** et l'**attendu** — ce que
> l'utilisateur voit, fait, et pourquoi. Elle ne dit **ni comment le front le
> construit** (pas de BLoC, d'états, de cas d'usage, de code), **ni comment le
> back le sert** (pas d'endpoint, de champ d'API, de code d'erreur technique).
> Ces deux analyses viennent après, chacune de son côté (voir le circuit).
>
> Une contrainte **née du métier** s'écrit, en mots métier : « deux classes ne
> peuvent pas avoir le même professeur au même créneau », « une publication
> ne notifie qu'une fois », « dollars et francs ne s'additionnent jamais ».
>
> **Une spec = un lot livrable.** Identifiants stables (R1, D1, E1, I1, A1)
> pour en parler et les citer dans les commits.
>
> **Ordre de vérité** : maquette rendue > prose. Une maquette qui ne suit pas
> les seuils du socle est **fausse** : on corrige la maquette, le texte ne la
> rattrape pas (§4).

Légende des décisions : ✅ décidé · ❓ à trancher (avec qui tranche).

## Le circuit d'une spec

1. **Spec design** (Claude Design), avec le design system « ETEELO CONNECT » :
   besoin, règles métier, maquettes par format, états, textes. Elle cite les
   écrans existants dont elle part et nomme les composants du socle qu'elle
   reconnaît ; un composant neuf est marqué 🆕.
2. **Deux analyses indépendantes**, en parallèle :
   - **back** — ce qui existe déjà (données, règles, routes), comment
     intégrer la fonctionnalité, contrat proposé, ce qui coûte ;
   - **front** — chaque bloc rattaché à un composant ou un écran existant
     (socle et modules), écarts, ce qui ne tient pas sur un format,
     questions Q… .
3. **Synchronisation front / back** : les deux analyses se confrontent, les
   questions se tranchent (✅), le contrat est figé par la PR back
   (`openApi.yaml`). Tampon en tête de spec : « v1 figée — contrat PR back #… ».
   Ce qui change le besoin revient au design en amendement.
4. **Implémentation** de chaque côté. Une découverte en cours de route
   devient un **amendement daté** de la spec, jamais une décision silencieuse.

Le design system se régénère depuis le code
(`dart run scripts/design_system/export_design_system.dart`) : ce qu'il
montre est ce qui existe.

---

## 0. Fiche d'identité

| | |
|---|---|
| Où dans l'app | menu ▸ sous-menu (ex. Trésorerie ▸ Clôture de caisse) |
| Ce que l'adresse retient | les filtres, l'onglet, la date… qu'un rafraîchissement ne doit pas perdre |
| Qui | rôles qui consultent, rôles qui agissent ; ce que voit quelqu'un sans le droit (masqué, lecture seule, accès refusé) |
| Sans réseau | ce qui doit rester possible hors ligne, ce qui peut attendre le réseau |
| Écran(s) de référence | l'écran existant le plus proche, et ce qu'on lui reprend (« comme Trésorerie ▸ Clôture, sauf l'en-tête ») |
| Dépend de | les autres écrans ou données métier nécessaires (ex. le programme de la classe, la grille horaire de l'école) |

## 1. Besoin

Trois à cinq lignes : **qui** utilise l'écran, **pour faire quoi**, **ce qui
change** pour lui par rapport à aujourd'hui.

## 2. Règles métier

Une règle par ligne, testable, avec ses cas limites.

| Id | Règle | Cas limites | Statut |
|---|---|---|---|
| R1 | … | zéro, vide, doublon, deux devises, hors ligne, droit absent | ✅ |
| R2 | … | … | ❓ (direction) |

## 3. Données affichées

| Id | Élément visible | D'où vient l'information (en mots métier) | Format | Si absent |
|---|---|---|---|---|
| D1 | Total encaissé | les encaissements du jour, toutes devises séparées | `12 500,00 USD` | `—` |

Dire ce qui est **calculé à l'écran** (un total, « aujourd'hui ») et ce qui
est **une donnée de l'école** ; les tris, regroupements et volumes attendus
(« une classe : 36 créneaux au plus »). Pas de nom de route ni de champ.

## 4. Écrans par format

### 4.1 Plan de disposition

Avant les maquettes détaillées : **un schéma par format** de quels blocs vont
où (« A au-dessus, B en bande, G à gauche de D », « G en feuille du bas »).
C'est lui qui dit la mise en page ; les maquettes la montrent.

### 4.2 Maquettes

- **Une maquette par format qui change, et pour chaque état qui change la
  mise en page** (consultation / édition, liste vide / pleine…), aux largeurs
  réelles : au minimum 360, 600, 800, 1280, 1440 ; 740×360 et 960×600 quand
  la hauteur ou la barre latérale change quelque chose.
- **La maquette suit les seuils du socle** (section *Règles de conception
  d'un écran*, jetons `bp-*`) : menu en tiroir sous 760, rail jusqu'à 1366,
  tableau → cartes sous 600, modales plein écran sous 760, deux volets dès
  976. Une recréation qui a ses propres seuils produit des captures fausses.
- **Texte ×1,3** rendu sur le téléphone au moins.
- **Aucun outil de revue dans les captures** (sélecteur « démo état »,
  panneau de réglages) : il se décrit à part.

| Format | Largeur | Maquette(s) | Ce qui change |
|---|---|---|---|
| Téléphone | 360×740 | lien / ancre | ex. filtres dans une feuille, tableau → cartes |
| Téléphone paysage | 740×360 | … | ce que la faible hauteur fait au haut de page |
| Tablette 7″ portrait / paysage | 600 / 960 | … | … |
| Tablette 10″ portrait / paysage | 800 / 1280 | … | … |
| Poste | 1440 / 1920 | … | largeur max du contenu |
| Texte ×1,3 | — | … | ce qui a le droit de passer à la ligne |

Dans les maquettes :
- **Jetons nommés** (couleurs, espacements, styles du socle) plutôt que
  hex/px libres.
- **Composants du socle par leur nom** (`EteeloKpiBand`, `DataTableView`,
  `EteeloEmptyResult`…) quand on les reconnaît ; sinon la description du
  bloc suffit, la revue front fera le rattachement.
- **Écarts à l'écran de référence** explicites. Un composant nouveau est
  signalé comme tel (🆕) et justifié.

## 5. États par zone

| Zone | Chargement | Vide (+ action) | Réseau | Session expirée | Accès refusé | Erreur serveur | Hors ligne | Partiel |
|---|---|---|---|---|---|---|---|---|
| Liste | squelette | « Aucun … » + bouton … | … | … | sans « Réessayer » | … | … | … |

## 6. Interactions

| Id | Geste | Effet (métier) | Confirmation | Après succès | Après échec |
|---|---|---|---|---|---|
| I1 | Tap « Clôturer » | la journée de caisse est close | modale (texte exact §7) | snackbar + rafraîchit | message §7, saisie conservée |

Ne pas oublier : double tap, bouton retour avec saisie en cours, filtres dans
l'adresse, raccourcis clavier (poste), rafraîchissement de la page (web).

### 6.1 Mouvement, écran par écran

Le mouvement fait partie du livrable : ce qui n'est écrit qu'en CSS dans la
maquette animée ne se voit ni sur une capture ni dans ce texte, et se perd.
Une ligne par effet, pour **chaque** écran ou étape, même pour dire « aucun ».

| Écran / zone | Déclencheur | Effet | Durée · ordre | Répétition | Réduire les animations |
|---|---|---|---|---|---|
| Fin · médaillon | arrivée sur l'écran | la coche saute, puis un anneau s'élargit et s'efface | 420 ms, puis 1,8 s | en boucle tant que l'écran est ouvert | coche posée, pas d'anneau |
| Fin · gestes | arrivée | les 4 cartes montent en fondu, l'une après l'autre | 260 ms, décalage 60 ms | une fois | posées d'emblée |
| Frais · montants | arrivée | les totaux montent depuis 0, les barres poussent | 550 ms | une fois | valeurs finales |

Vocabulaire commun (pour que le front retrouve les jetons existants) :
entrée en fondu-montée, cascade, compteur, jauge qui pousse, saut (pop),
halo / anneau qui pulse, tremblement, point qui pulse, survol (élévation).
Toujours dire ce qui reste à l'écran quand les animations sont réduites.

## 7. Textes (français, exacts)

| Clé suggérée | Texte |
|---|---|
| titre | … |
| vide | … |
| confirmation | … |
| refus métier (ex. « professeur déjà pris ») | … |

L'anglais est traduit côté front.

## 8. Hors périmètre

- …

## 9. Critères d'acceptation

- A1 — Quand …, alors … .
- A2 — …
- A… — Chaque ligne du tableau §6.1 est visible à l'écran ; avec « réduire
  les animations », rien ne bouge et l'état final est affiché.

## 10. Questions ouvertes

| Id | Question | Qui tranche | Défaut si pas de réponse |
|---|---|---|---|
| Q1 | … | direction / design / back / front | … |

---

### À ne pas mettre

- Architecture front (BLoC, states, usecases, repositories, DI, dossiers).
- Contrat back (routes, champs d'API, codes HTTP, idempotence technique) :
  c'est l'analyse back qui le propose.
- Code d'exemple.
- Historique des débats — la décision finale, plus une ligne de *pourquoi*
  si elle n'est pas évidente.
- Liste des tests (déduits de §9).
