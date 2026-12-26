# TNRA — rejouer la recette dans la vraie application

Un pilote fait dans l'application ce qu'une personne ferait en recette, puis
compare l'écran, la base et les captures à ce qui est attendu.

```bash
./tnra/preparer.sh             # une fois : base de référence + serveur
./tnra/tnra.sh                 # tout rejouer
./tnra/tnra.sh saisie          # une page, ou un mot du nom d'un scénario
./tnra/tnra.sh --module=resultats   # un seul module
./tnra/tnra.sh --lecture       # sans les scénarios qui écrivent
./tnra/tnra.sh --explorer      # ouvrir la scène, pour écrire un scénario
./tnra/tnra.sh --accepter      # les captures du dernier passage font référence
```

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
