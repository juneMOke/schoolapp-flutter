"""RH · Personnel ▸ Tableau de bord, en lecture (TB1 à TB8 du catalogue).

Le jeu vient de `jeux/rh_personnel.py` : 13 agents par l'API avant la mise en
scène, 14 après. Rien n'est écrit en dur : l'attendu se lit dans la base."""
import re
import subprocess
import time

from scenarios import scenario

TDB = "/home/rh-personnel-tableau-de-bord"
ECOLE = "school_id = (select school_id from app_user where email = '{}')"


def _ouvrir(a, **question):
    a.aller(TDB, **question)
    a.voit("Qui travaille à l'école ?")


def _effectifs(a):
    """{catégorie: effectif}, compté dans la base sans passer par le serveur."""
    import os
    ou = ECOLE.format(os.environ[f"TNRA_{a.ecole.upper()}_EMAIL"])
    return {c: int(n) for c, n in (l.split("|") for l in a.base(
        f"select category, count(*) from staff_members where {ou} group by 1").splitlines())}


def _agents(n):
    return "1 agent" if n == 1 else f"{n} agents"


@scenario("les chiffres sont ceux de la base", "rh-tableau", "direction")
def tb1(a):
    _ouvrir(a)
    e = _effectifs(a)
    total = sum(e.values())
    a.voit(re.compile(rf"^{_agents(total)} · année .* · ancienneté moyenne \d+,\d ans$"))
    profs = e.get("ENSEIGNANT", 0)
    a.voit(f"{round(profs * 100 / total)} % · {total - profs} hors enseignement")
    for titre in ("Par catégorie", "Parité", "Ancienneté", "Dossiers administratifs"):
        a.voit(titre)
    for code, nom in (("ENSEIGNANT", "Enseignant"), ("ADMINISTRATIF", "Administratif"), ("APPUI", "Appui")):
        if e.get(code):
            a.voit(nom)
            a.voit(_agents(e[code]))


@scenario("chaque ligne ouvre la liste du nombre annoncé", "rh-tableau", "direction")
def tb2(a):
    e = _effectifs(a)
    for code, nom in (("ENSEIGNANT", "Enseignant"), ("ADMINISTRATIF", "Administratif"), ("APPUI", "Appui")):
        if not e.get(code):
            continue
        _ouvrir(a)
        a.voit("Par catégorie")
        a.toucher(nom)
        a.voit(f"{_agents(e[code])} · {nom}")
    for tranche in ("Moins de 2 ans", "2 à 5 ans", "6 à 10 ans", "Plus de 10 ans"):
        _ouvrir(a)
        a.voit("Par catégorie")
        lignes = a.lignes()
        bande = next((l for l in lignes if l[4] == tranche), None)
        a.verifie(bande, f"La tranche « {tranche} » manque.")
        annonce = min((l for l in lignes if re.fullmatch(r"\d+ agents?", l[4]) and l[0] > bande[0]),
                      key=lambda l: abs(l[1] - bande[1]))[4]
        a.toucher(tranche)
        a.voit(f"{annonce} · {tranche}")
    _ouvrir(a)
    bouton = a.voit(re.compile(r"^Voir les? .*dossiers? à compléter$"))
    a.toucher(bouton)
    n = re.search(r"\d+", bouton)
    a.voit(f"{_agents(int(n[0]) if n else 1)} · Dossier incomplet")


@scenario("la recherche ignore les accents et lit les matières", "rh-tableau", "direction")
def tb3(a):
    for mots, vus in (("math", ["KALALA"]), ("mutombo didier", ["KALALA"]), ("secretaire", ["BOKELE"])):
        _ouvrir(a, onglet="liste")
        a.voit("Nom, fonction, matière, matricule")
        a.taper(mots, champ=0)
        for nom in vus:
            a.voit(re.compile(nom, re.I))
        a.voit(re.compile(r" · recherche$"))
        # KALALA INVISIBLE, de l'autre école, répondrait aux deux premières.
        a.ne_voit_pas(r"INVISIBLE")
    _ouvrir(a, onglet="liste")
    a.taper("zzz", champ=0)
    a.voit("Aucun agent ne correspond")
    a.toucher("Tout afficher")
    a.voit(re.compile(r" · tout le personnel$"))


@scenario("les tris, la page 2 et le retour en page 1", "rh-tableau", "direction")
def tb4(a):
    import os
    ou = ECOLE.format(os.environ["TNRA_DIRECTION_EMAIL"])
    total = sum(_effectifs(a).values())
    _ouvrir(a, onglet="liste")
    a.voit(f"1–12 sur {total} agents")
    a.toucher("2", n=-1)
    a.voit(f"13–{total} sur {total} agents")
    a.toucher("Plus anciens")
    a.voit(f"1–12 sur {total} agents")
    doyen = a.base(f"select last_name from staff_members where {ou} order by entry_date, last_name limit 1")
    cadet = a.base(f"select last_name from staff_members where {ou} order by entry_date desc, last_name limit 1")

    def premier():
        noms = [l for l in a.lignes() if l[1] > 0 and re.match(r"[A-ZÉÈ-]{3,} ", l[4])]
        return min(noms, key=lambda l: l[1])[4] if noms else ""
    a.attendre(lambda: premier().startswith(doyen.upper()), f"{doyen} en tête")
    a.toucher("Plus récents")
    a.attendre(lambda: premier().startswith(cadet.upper()), f"{cadet} en tête")


@scenario("le PDF porte la liste affichée, dans son ordre", "rh-tableau", "direction")
def tb5(a):
    a.verifie(a.relais, "TNRA_PORT_RELAIS n'est pas réglé.")
    _ouvrir(a, onglet="liste", categorie="administrative", tri="oldest")
    a.voit(f"{_agents(_effectifs(a)['ADMINISTRATIF'])} · Administratif")
    noms = [l[4] for l in sorted(a.lignes(), key=lambda l: l[1])
            if re.match(r"[A-ZÉÈ'-]{3,} [A-ZÉÈ][a-zéè]", l[4])]
    a.verifie(noms, "Aucun agent lu à l'écran.")
    deja = len(a.relais.pdf)
    a.toucher("PDF")
    a.attendre(lambda: len(a.relais.pdf) > deja, "le PDF")
    texte = subprocess.run(["pdftotext", "-layout", "-", "-"], input=a.relais.pdf[-1][1],
                           capture_output=True, check=True).stdout.decode()
    a.verifie("Administratif" in texte, "Le PDF ne dit pas son critère.")
    places = [texte.upper().find(nom.split()[0]) for nom in noms]
    a.verifie(-1 not in places, f"Des agents manquent au PDF : {noms} → {places}")
    a.verifie(places == sorted(places), f"Le PDF n'est pas dans l'ordre de l'écran : {noms}")


@scenario("l'onglet, le filtre et le tri vivent dans l'adresse", "rh-tableau", "direction")
def tb6(a):
    _ouvrir(a, onglet="liste", categorie="support", tri="oldest")
    n = _effectifs(a)["APPUI"]
    a.voit(f"{_agents(n)} · Appui")
    a.toucher("Tous")
    a.voit(re.compile(r" · tout le personnel$"))
    adresse = a.adresse()
    a.verifie("onglet=liste" in adresse and "tri=oldest" in adresse and "categorie" not in adresse,
              f"L'adresse ne suit pas l'écran : {adresse}")


@scenario("sans réseau, la tablette compte et le dit", "rh-tableau", "direction")
def tb7(a):
    a.verifie(a.relais, "TNRA_PORT_RELAIS n'est pas réglé.")
    _ouvrir(a)
    a.voit("À jour", 120)
    avant = [t for t in a.textes() if re.search(r"agents?$|% du total$", t)]
    a.relais.couper()
    try:
        a.aller("/home")
        time.sleep(1)
        _ouvrir(a)
        a.voit(re.compile(r"^Sans réseau · chiffres calculés sur cette tablette"))
        apres = [t for t in a.textes() if re.search(r"agents?$|% du total$", t)]
        a.verifie(avant == apres, f"La tablette ne compte pas pareil : {avant} puis {apres}")
    finally:
        a.relais.retablir()


@scenario("une école vide propose le premier agent", "rh-tableau", "vide")
def tb8(a):
    _ouvrir(a)
    a.voit("Aucun agent dans le fichier")
    a.ne_voit_pas(r"^Effectif$")
    a.toucher("Ajouter un agent")
    a.attendre(lambda: "/nouveau" in a.adresse(), "la page de création")
