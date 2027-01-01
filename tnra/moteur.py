"""Déroule les scénarios du TNRA et écrit le rapport. Lancé par tnra.sh."""
import html
import importlib
import json
import os
import shutil
import sys
import time
import traceback
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from relais import Relais  # noqa: E402
from pilote import DONNEES, REFERENCES, Appli, Echec  # noqa: E402
from scenarios import SCENARIOS  # noqa: E402

RAPPORTS = DONNEES / "rapports"
GARDES = 10


def charger(args=()):
    # Un dossier par module de l'application. Avec --module, lui seul : un autre
    # module peut lire dans l'environnement un état qui n'est pas le sien.
    modules = [a.removeprefix("--module=") for a in args if a.startswith("--module=")]
    for f in sorted((Path(__file__).parent / "scenarios").glob("[a-z]*/[a-z]*.py")):
        if not modules or f.parent.name in modules:
            importlib.import_module(f"scenarios.{f.parent.name}.{f.stem}")
    # Les scénarios qui écrivent passent en dernier : les autres lisent la base
    # telle qu'elle est livrée. Ceux-là se suivent module
    # par module. Puis par école, pour se connecter moins souvent.
    return sorted(SCENARIOS, key=lambda s: (s.ecrit, s.module if s.ecrit else "", s.ordre, s.ecole))


def choisir(scenarios, args):
    if "--lecture" in args:
        scenarios = [s for s in scenarios if not s.ecrit]
    if "--ecriture" in args:
        scenarios = [s for s in scenarios if s.ecrit]
    modules = [a.removeprefix("--module=") for a in args if a.startswith("--module=")]
    if modules:
        scenarios = [s for s in scenarios if s.module in modules]
    mots = [a.lower() for a in args if not a.startswith("--")]
    return [s for s in scenarios if not mots or any(m in f"{s.page} {s.nom}".lower() for m in mots)]


def accepter(mots):
    dernier = max((d for d in RAPPORTS.glob("*") if (d / "resultats.json").exists()), default=None)
    if dernier is None:
        sys.exit("Aucun passage à accepter.")
    REFERENCES.mkdir(parents=True, exist_ok=True)
    n = 0
    for r in json.loads((dernier / "resultats.json").read_text()):
        for c in r["captures"]:
            if c["etat"] == "ok" or (mots and not any(m in c["nom"] for m in mots)):
                continue
            shutil.copy(dernier / f"{c['nom']}.png", REFERENCES / f"{c['nom']}.png")
            print(f"  référence : {c['nom']}")
            n += 1
    print(f"{n} capture(s) acceptée(s).")


def jouer(appli, s):
    appli.captures, appli.ecarts = [], []
    debut, probleme = time.time(), None
    try:
        if appli.relais:
            appli.relais.retablir()
        appli.ordre("errors")  # repart d'une ardoise propre
        appli.connexion(s.ecole)
        appli.format("poste")
        s.jouer(appli)
        appli.aucune_erreur()
        if appli.ecarts:
            probleme = "\n".join(appli.ecarts)
    except Echec as e:
        probleme = "\n".join([str(e), *appli.ecarts])
    except Exception:  # un scénario cassé n'arrête pas les autres
        probleme = traceback.format_exc()[-900:]
    photo = None
    if probleme and not appli.ecarts:
        photo = f"echec-{s.cle}.png"
        try:
            appli.ordre("shot", path=str(appli.dossier / photo))
        except Exception:
            photo = None
        # La suite repart d'un écran propre : une saisie abandonnée en route
        # retiendrait la page, et tous les scénarios d'après.
        try:
            appli.ordre("go", to="/home")
            if "Abandonner" in appli.textes():
                appli.toucher("Abandonner", -1)
        except Exception:
            pass
    return {"nom": s.nom, "page": s.page, "ecole": s.ecole, "ecrit": s.ecrit, "probleme": probleme,
            "secondes": round(time.time() - debut), "captures": appli.captures, "photo": photo}


def rapport(dossier, resultats, serveur):
    e = html.escape
    ko = sum(1 for r in resultats if r["probleme"])
    corps = []
    for r in sorted(resultats, key=lambda r: not r["probleme"]):
        images = "".join(
            f'<figure><a href="{f}"><img loading="lazy" src="{f}"></a><figcaption>{t}</figcaption></figure>'
            for c in r["captures"]
            for f, t in ([(f"{c['nom']}.reference.png", "Avant"), (f"{c['nom']}.png", "Maintenant"),
                          (f"{c['nom']}.ecart.png", "Ce qui a changé, en rouge")] if c["etat"] == "ecart"
                         else [(f"{c['nom']}.png", f"{e(c['nom'])}{' — nouvelle' if c['etat'] == 'nouvelle' else ''}")])
            if (dossier / f).exists())
        if r["photo"]:
            images += f'<figure><a href="{r["photo"]}"><img src="{r["photo"]}"></a><figcaption>Écran au moment de l\'échec</figcaption></figure>'
        corps.append(
            f'<details class="{"ko" if r["probleme"] else "ok"}"{" open" if r["probleme"] else ""}>'
            f'<summary>{"✗" if r["probleme"] else "✓"} {e(r["page"])} · {e(r["nom"])} <small>école {e(r["ecole"])} · {r["secondes"]} s</small></summary>'
            + (f'<pre>{e(r["probleme"])}</pre>' if r["probleme"] else "") + f"<div>{images}</div></details>")
    (dossier / "index.html").write_text(f"""<!doctype html><html lang="fr"><meta charset="utf-8"><title>TNRA</title><style>
body{{font:16px/1.5 system-ui;max-width:1100px;margin:2rem auto;padding:0 1rem;color:#1c2b36;background:#fafaf6}}
details{{background:#fff;border:1px solid #ddd;border-left:5px solid #3d6b4a;border-radius:8px;margin:.6rem 0;padding:.6rem 1rem}}
.ko{{border-left-color:#c0392b}}summary{{cursor:pointer;font-weight:600}}small{{color:#667;font-weight:400}}
pre{{white-space:pre-wrap;background:#fdf1ef;padding:.8rem;border-radius:6px}}div{{display:flex;flex-wrap:wrap;gap:1rem}}
figure{{margin:.5rem 0;width:320px}}img{{width:100%;border:1px solid #ccc}}figcaption{{font-size:.85rem;color:#556}}</style>
<h1>{"✗ " + str(ko) + " scénario(s) en échec" if ko else "✓ Tout est conforme"}</h1>
<p>{len(resultats)} scénarios joués le {datetime.now():%d/%m/%Y à %H:%M} · serveur {e(serveur)}</p>{"".join(corps)}</html>""")


def explorer(appli, args):
    """La scène reste ouverte. Écrire des noms dans `jouer` (à côté des
    rapports) déroule ces scénarios, relus sur le disque : on corrige, on rejoue."""
    demande = RAPPORTS.parent / "jouer"
    demande.unlink(missing_ok=True)
    print(f"Application prête : {appli.url} (textes : curl {appli.url}texts). Ctrl+C pour finir.\n"
          f"Rejouer : echo SE3 > {demande}", flush=True)
    while True:
        time.sleep(0.5)
        if not demande.exists():
            continue
        # Un scénario par ligne ; le module reste celui de la commande.
        mots = [m for m in demande.read_text().splitlines() if m]
        demande.unlink()
        for nom in [m for m in sys.modules if m.split(".")[0] == "scenarios"]:
            del sys.modules[nom]
        try:
            global SCENARIOS
            from scenarios import SCENARIOS
            for s in choisir(charger(args), [a for a in args if a.startswith("--module=")] + mots):
                r = jouer(appli, s)
                print(f"{'✗' if r['probleme'] else '✓'} {s.nom} ({r['secondes']} s)\n{r['probleme'] or ''}", flush=True)
        except Exception:
            traceback.print_exc()
        print("— fini —", flush=True)


def main(args):
    scenarios = choisir(charger(args), args)
    if "--accepter" in args:
        return accepter([a for a in args if not a.startswith("--")])
    if "--liste" in args:
        for s in scenarios:
            print(f"  {s.module:<10} {s.page:<13} {s.ecole:<7} {s.nom}{'  (écrit)' if s.ecrit else ''}")
        return
    dossier = RAPPORTS / f"{datetime.now():%Y-%m-%d_%Hh%M%S}"
    dossier.mkdir(parents=True)
    appli = Appli(dossier)
    if port := os.environ.get("TNRA_PORT_RELAIS"):
        appli.relais = Relais(int(port), int(os.environ["TNRA_PORT_SERVEUR"]))
    appli.demarree()
    if "--explorer" in args:
        return explorer(appli, args)
    if not scenarios:
        sys.exit("Aucun scénario ne correspond.")
    resultats = []
    for s in scenarios:
        print(f"  … {s.page} · {s.nom}", end="", flush=True)
        r = jouer(appli, s)
        resultats.append(r)
        print(f"\r  {'✗' if r['probleme'] else '✓'} {s.page} · {s.nom} ({r['secondes']} s)")
        if r["probleme"]:
            print("      " + r["probleme"].replace("\n", "\n      "))
    (dossier / "resultats.json").write_text(json.dumps(resultats, ensure_ascii=False, indent=1))
    texte = DONNEES / "serveur.txt"
    rapport(dossier, resultats, texte.read_text().strip() if texte.exists() else "?")
    for vieux in sorted(RAPPORTS.glob("20*"))[:-GARDES]:
        shutil.rmtree(vieux)
    ko = sum(1 for r in resultats if r["probleme"])
    neuves = sum(c["etat"] == "nouvelle" for r in resultats for c in r["captures"])
    print(f"\n{len(resultats) - ko} réussi(s), {ko} en échec. Rapport : {dossier}/index.html")
    if neuves:
        print(f"{neuves} capture(s) sans référence : les regarder, puis ./tnra/tnra.sh --accepter")
    sys.exit(1 if ko else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
