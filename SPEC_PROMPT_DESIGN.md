# Demander une spec d'écran à Claude Design

Mode d'emploi court pour faire écrire une spec front par Claude Design, avec
le design system **ETEELO CONNECT**
(https://claude.ai/artifact/PYG6Lzt3xLwqQtLcwR1ZjX).

## Ce que Claude Design trouve déjà dans le design system

| Ce qu'il doit savoir | Où c'est dans le design system |
|---|---|
| Format de la spec (§0 à §10, R1/D1/I1/A1, « À ne pas mettre ») | section *Gabarit de spec front* (copie de `SPEC_TEMPLATE.md`) |
| Formats d'écran, bascules, états, cibles 48 dp, pas de contrat back | section *Règles de conception d'un écran* |
| Composants du socle et des modules | onglet Composants, sections *Composants partagés* et *Composants de module* |
| Couleurs, espacements, typographie (avec nom Dart) | onglets Jetons, section *Teintes partagées* |
| Ordre de lecture | README, section « LIRE D'ABORD » |

Inutile de redire tout ça dans le prompt : il suffit de **nommer les
sections** pour qu'il les suive.

## Prompt type — nouvelle spec

```text
Dans le design system ETEELO CONNECT, écris la spec de
« [Menu ▸ Écran] ».

Suis le README « LIRE D'ABORD », le « Gabarit de spec front » et les
« Règles de conception d'un écran ». Pars de l'écran existant
« [Menu ▸ Écran proche] » (section « Composants de module », module
[nom]).

Besoin : [qui, pour faire quoi, ce qui change pour lui].
Règles métier connues : [les deux ou trois que vous avez en tête].

Remplis le tableau « 6.1 Mouvement » pour chaque écran et chaque étape :
tout effet animé de la maquette (entrée, cascade, compteur, pulsation,
survol) y a sa ligne, avec durée, ordre, répétition et ce qui reste en
« réduire les animations ».
```

## Ce que vous seul apportez

- **Le besoin** : qui, quoi, pourquoi, et les règles métier connues.
- **L'écran de départ**, si vous le connaissez. Sinon Claude Design le
  cherche dans *Composants de module*, au risque d'en choisir un moins
  pertinent.

## Prompt type — reprendre une spec après la revue front

```text
Produis la v[N+1] de la spec « [Menu ▸ Écran] » ([lien de la vN]), dans le
design system ETEELO CONNECT. Relis le « Gabarit de spec front » et les
« Règles de conception d'un écran ».

Garde : [ce qui est bon].
Change : [les points de la revue, un par ligne].

Livrable : la v[N+1] au format du gabarit, avec un encadré « Changements
depuis la v[N] » en tête.
```

## Le circuit, ensuite

1. Spec design (ci-dessus), tampon « vN brouillon — prête pour les analyses
   back et front ».
2. Deux analyses indépendantes : back (existant, intégration, contrat
   proposé) et front (rattachement aux composants, formats).
3. Synchronisation front / back, contrat figé par la PR back
   (`openApi.yaml`) : tampon « v1 figée — contrat PR back #… ».
4. Implémentation ; toute découverte devient un amendement daté.

## À garder en tête

1. **Nommer les sections dans le prompt** : Claude Design a accès à tout le
   design system mais ne lit pas forcément chaque section de lui-même.
2. **Le design system ne se met pas à jour seul.** Après une évolution de
   `lib/core/theme`, `lib/core/constants`, des composants partagés ou des
   écrans d'un module :
   ```bash
   dart run scripts/design_system/export_design_system.dart \
     --out <dossier> --merge <tokens.json publié>
   ```
   puis republier dans l'artefact ETEELO CONNECT (lire la version publiée
   avant, `project/design-system.json` en dernier).
3. **La revue front reste nécessaire** : elle repère ce que la spec aurait
   réinventé ou mal dimensionné.
