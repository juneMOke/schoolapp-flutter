# TNRA — rejouer la recette dans la vraie application

Un pilote fait dans l'application ce qu'une personne ferait en recette, puis
compare l'écran, la base et les captures à ce qui est attendu.

```bash
./tnra/preparer.sh             # une fois : base de référence + serveur
./tnra/tnra.sh                 # tout rejouer
./tnra/tnra.sh saisie          # une page, ou un mot du nom d'un scénario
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

Un scénario est une fonction décorée de `tnra/scenarios/`. Ceux qui écrivent
portent `ecrit=True` et passent en dernier, dans l'ordre de `ordre`.
