# TNRA — rejouer la recette dans la vraie application

Un pilote fait dans l'application ce qu'une personne ferait en recette, puis
compare l'écran, la base et les captures à ce qui est attendu.

```bash
./tnra/preparer.sh             # une fois : base de référence + serveur
./tnra/tnra.sh                 # tout rejouer
./tnra/tnra.sh saisie          # une page, ou un mot du nom d'un scénario
./tnra/tnra.sh --module=resultats   # un seul module
./tnra/tnra.sh --lecture       # sans les scénarios qui écrivent
./tnra/tnra.sh --ecriture      # seulement ceux qui écrivent
./tnra/tnra.sh --explorer      # ouvrir la scène, pour écrire un scénario
./tnra/tnra.sh --accepter      # les captures du dernier passage font référence
```

Scène ouverte, écrire le nom d'un scénario dans `jouer` (à côté des rapports) le
rejoue aussitôt, relu sur le disque. `TNRA_AVANT` (facultatif) désigne
l'exécutable d'une version précédente, compilée à part avec la même adresse de
serveur : le scénario de mise à jour (SE17) en a besoin, ceux d'Agenda (DR5, DR6)
aussi, avec `TNRA_V1` pour la version en service.

- **Isolé** : base `schoolapp_tnra` recréée à chaque passage, ports 8090 et
  8798, installation neuve, aucun WhatsApp ni SMS. La recette n'est pas touchée.
- **Rapport** : le chemin de la page s'affiche à la fin, échecs en premier.
- **Hors du dépôt** : mot de passe (`~/.config/eteelo-tnra/config.env`), base,
  captures et rapports (`~/.local/share/eteelo-tnra`) — ils portent des noms
  d'élèves.
- **Mémoire** : 6 Go libres au moins. Ne pas compiler autre chose à côté.
- **Après un changement du serveur** : `./tnra/preparer.sh serveur`.

Un scénario est une fonction décorée, dans `tnra/scenarios/<module>/`. Ceux qui
écrivent portent `ecrit=True` et passent en dernier, module par module, dans
l'ordre de `ordre`.

## Ajouter un module

1. Créer `tnra/scenarios/<module>/lecture.py` (et `ecriture.py`) ; une page
   s'ouvre par son adresse : `a.aller("/home/boutique-stock")`.
2. Un autre compte : `TNRA_<NOM>_EMAIL` dans `config.env`, puis `<nom>` à la
   place de « etapes » ou « mixte ». Mot de passe commun, sauf
   `TNRA_<NOM>_MOT_DE_PASSE`.
3. Deux TNRA en même temps sur un poste : donner au second ses propres
   `TNRA_BASE_REF`, `TNRA_BASE_JEU`, `TNRA_PORT`, `TNRA_PORT_SERVEUR`,
   `TNRA_DONNEES`, `TNRA_CACHE` et `TNRA_CONFIG`.
4. Besoin de données que la recette n'a pas ? Un script dans
   `tnra/jeux/<module>.py` les crée par l'API, scène ouverte (`--explorer`),
   sans doublon s'il est rejoué. Scène refermée, la base du jeu devient la base
   de référence (`CREATE DATABASE <ref> TEMPLATE <jeu>`).

## Rejouer à une date simulée

Une maquette datée (la Trésorerie est au jeudi 22 octobre 2026, 14 h) se compare à cette date-là. `TNRA_DATE`,
dans `config.env`, y met le serveur, PostgreSQL et l'application ; le reste du poste garde son heure.

```bash
export TNRA_CONFIG=~/.config/eteelo-tnra/tresorerie.env
export TNRA_DONNEES=~/.local/share/eteelo-tnra-tresorerie TNRA_CACHE=~/.cache/eteelo-tnra-tresorerie
./tnra/preparer.sh serveur                 # le serveur
./tnra/horloge/horloge.sh jeu tresorerie   # une fois : l'historique, jour par jour (une dizaine de minutes)
./tnra/tnra.sh --module=tresorerie         # autant de fois que voulu
./tnra/horloge/horloge.sh arreter          # quand c'est fini
```

- Un PostgreSQL à part est nécessaire : `TNRA_PG_CONTENEUR` et `TNRA_PG_PORT` le nomment, `TNRA_PG_SOURCE` est celui
  de `TNRA_BASE_SOURCE`, seulement lu. Après un redémarrage du poste : `./tnra/horloge/horloge.sh postgres`.
- Le décalage tient en secondes dans `$TNRA_HORLOGE/decalage`, relu chaque seconde. Un scénario change de jour en
  remplaçant ce fichier d'un coup (`os.replace`), jamais en le réécrivant sur place.
- libfaketime ne convient pas : il fige les minuteries de Dart et fait tourner la machine Java à vide.

## Inscriptions (`--module=inscriptions`)

Demande une date simulée (samedi 5 septembre 2026, 15 h 45), le relais (`TNRA_PORT_RELAIS`) et le jeu
`tnra/jeux/inscriptions.py` : 468 élèves, ceux des maquettes, plus une école vide. Sept comptes : `secretaire`,
`direction`, `prefet`, `comptabilite`, `enseignant`, `reinscription`, `vide`.

- Les scénarios `ins-*` jugent l'app contre la base et la réponse du serveur ; les `maquette-*` prennent chaque écran
  au format de sa maquette (`TNRA_MAQUETTES`, hors du dépôt : `Tableau-Bord/`, `Liste/`, `Assistant/`, `Dossier/`).
- Une scène déjà écrite n'a plus 468 élèves : les scénarios qui comptent se jouent sur une base neuve.
- Une fenêtre ouverte se ferme si l'on touche au menu : `_reduire(a)` avant de l'ouvrir, `fenetre=True` pour la prise.

## Multi-école (`--module=multi_ecole`)

Demande une date simulée (vendredi 11 décembre 2026, 10 h), le relais (`TNRA_PORT_RELAIS`) et le jeu
`tnra/jeux/multi_ecole.py`. Sept comptes : `promoteur`, `equipe`, `enseignant2`, `mixte2`, `seule`, `sans_ecole`, `temoin`.

- `relais.garder(motif)` puis `relais.liberer()` : le serveur a répondu, l'app l'apprend plus tard. C'est ainsi que la
  réponse d'une école arrive quand une autre est ouverte.
- `relais.passages(motif, depuis)` : chaque requête avec le compte et l'école de son jeton, jamais le jeton.
- `appli.session()` : l'école ouverte, celle du jeton, et ce qui attend de partir.
- Le serveur garde une photo des chiffres : un scénario la fait recalculer avant de comparer.

Les onglets du navigateur ne sont pas couverts : l'outil pilote l'application Linux.

## Cours (`--module=cours`)

Demande une date simulée (mardi 12 janvier 2027, 10 h 30), le relais et le jeu `tnra/jeux/cours.py`. Trois comptes :
`enseignant`, `direction`, `sanscours`, et `export JOURNAL_EVALUATION_REQUIRED_FROM=2026-12-28` pour le serveur. Emploi du temps, Mes évaluations, Évaluation et Mon journal, avec la preuve en
base ; l'annonce est vérifiée jusqu'au portail du parent. S15 (mise à jour depuis la v1) demande `TNRA_AVANT`.
`tnra.sh op-prog` ne joue que Programmes (P1 à P11, compte `direction`) : il part des chapitres v1 du jeu, repris par le serveur au démarrage.

## Finances (`--module=finances`)

Tableau de bord, Encaissement, Frais et échéances. Date simulée : samedi 5 septembre 2026, 16 h 50 (celle des maquettes).

- Le jeu `tnra/jeux/finances.py` écrit tout par l'API : trois écoles (`GO` la vraie, `TE` témoin, `VI` sans versement),
  478 élèves, le barème, 536 versements et leurs annulations, puis contrôle les totaux en base. Environ cinq minutes.
- Comptes : `direction`, `caisse`, `comptable`, `vide`. Chaque scénario qui écrit a son propre élève.
- `finances-…` : le métier, page par page ; `maquette-finances-…` : les vues prises au format de leur maquette.
- Le Tableau de bord garde hors ligne une photo par école : ses états à froid se jouent sur une tablette neuve.
