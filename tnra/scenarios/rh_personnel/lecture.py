"""RH · Personnel en lecture : tableau de bord (TB1 à TB8) et fichier (FP1, FP2,
FP3, FP7 du catalogue).

Le jeu vient de `jeux/rh_personnel.py` : 13 agents par l'API avant la mise en
scène, 14 après. Rien n'est écrit en dur : l'attendu se lit dans la base."""
import os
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
    ou = ECOLE.format(os.environ[f"TNRA_{a.ecole.upper()}_EMAIL"])
    return {c: int(n) for c, n in (l.split("|") for l in a.base(
        f"select category, count(*) from staff_members where {ou} group by 1").splitlines())}


def _noms(a):
    """Les agents du tableau, de haut en bas : ce qui s'aligne sous « AGENT »."""
    lignes = a.lignes()
    tete = next((l for l in lignes if l[4] == "AGENT"), None)
    if not tete:
        return []
    return [l[4] for l in sorted(lignes, key=lambda l: l[1])
            if l[1] > tete[1] and tete[0] < l[0] < tete[0] + 80
            and re.match(r"[A-ZÀ-Þ'’-]{3,} [A-ZÀ-Þ]", l[4])]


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
    # Relu après la mise en scène, ce nombre passe de 0 à 1.
    neufs = int(a.base(
        "select count(*) from staff_members m join academic_years y on y.school_id = m.school_id and y.is_current "
        f"where m.{ECOLE.format(os.environ['TNRA_DIRECTION_EMAIL'])} and m.entry_date >= y.start_date::date"))
    if neufs:
        a.voit(f"{neufs} nouveau{'x' if neufs > 1 else ''} cette année")
    else:
        a.ne_voit_pas(r"nouveaux? cette année")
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
        return next(iter(_noms(a)), "")
    a.attendre(lambda: premier().startswith(doyen.upper()), f"{doyen} en tête")
    a.toucher("Plus récents")
    a.attendre(lambda: premier().startswith(cadet.upper()), f"{cadet} en tête")


@scenario("le PDF porte la liste affichée, dans son ordre", "rh-tableau", "direction")
def tb5(a):
    a.verifie(a.relais, "TNRA_PORT_RELAIS n'est pas réglé.")
    _ouvrir(a, onglet="liste", categorie="administrative", tri="oldest")
    a.voit(f"{_agents(_effectifs(a)['ADMINISTRATIF'])} · Administratif")
    noms = a.attendre(lambda: _noms(a), "des agents à l'écran")
    deja = len(a.relais.pdf)
    a.toucher("PDF")
    a.attendre(lambda: len(a.relais.pdf) > deja, "le PDF")
    # Refermée tout de suite : elle couvrirait la page des scénarios suivants.
    a.voit("Liste du personnel")
    a.toucher("Fermer")
    a.ne_voit_plus("Liste du personnel")
    texte = subprocess.run(["pdftotext", "-layout", "-", "-"], input=a.relais.pdf[-1][1],
                           capture_output=True, check=True).stdout.decode()
    nom = a.relais.pdf[-1][2]
    a.verifie(re.search(r"personnel-administratif-\d{8}\.pdf", nom), f"Le nom du PDF surprend : {nom}")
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
    a.voit("Nouvel agent")  # page empilée : l'adresse, elle, ne bouge pas


# ── Fichier du personnel ──
FICHIER = "/home/rh-personnel-fichier"
TIRET = "–"


def _fichier(a, **question):
    a.aller(FICHIER, **question)
    a.voit(re.compile(r"^\d+ agents? · enseignants, administratifs"))


def _cartes(a):
    """Les agents en cartes : une fiche par nom, comptée sous le bandeau."""
    return sum(1 for t in a.textes() if re.match(r"[A-ZÀ-Þ'’-]{3,} [A-ZÀ-Þ]", t) and "ETEELO" not in t)


def _pied(a, n, total):
    a.voit(f"{n} agent{'s' if n > 1 else ''} sur {total}")


@scenario("les tuiles, les filtres combinés et le pied disent la base", "rh-fichier", "direction")
def fp1(a):
    ou = ECOLE.format(os.environ["TNRA_DIRECTION_EMAIL"])
    e = _effectifs(a)
    total = sum(e.values())
    _fichier(a)
    for titre in ("Enseignants", "Administratifs", "Personnel d'appui", "Dossiers à compléter"):
        a.voit(titre)
    # Le contrat en vigueur : la dernière période commencée parmi celles qui couvrent le jour.
    en_vigueur = ("select distinct on (c.staff_member_id) m.category, c.kind from staff_contracts c "
                  f"join staff_members m on m.id = c.staff_member_id where m.{ou} and c.replaced_by is null "
                  "and c.effective_from <= current_date "
                  "and (c.ends_on is null or c.ends_on >= current_date) order by c.staff_member_id, c.effective_from desc")
    compte = {tuple(l.split("|")[:2]): int(l.split("|")[2]) for l in a.base(
        f"select category, kind, count(*) from ({en_vigueur}) v group by 1, 2").splitlines()}
    for cat, code_cat in (("teacher", "ENSEIGNANT"), ("administrative", "ADMINISTRATIF"), ("support", "APPUI")):
        _fichier(a, categorie=cat)
        _pied(a, e[code_cat], total)
    for contrat, kind in (("Permanents", "PERMANENT"), ("Vacataires", "VACATAIRE"), ("Conventionnés", "CONVENTIONNE")):
        n = compte.get(("ENSEIGNANT", kind), 0)
        if not n:
            continue
        _fichier(a, categorie="teacher")
        a.toucher(contrat)
        _pied(a, n, total)
        a.verifie(_cartes(a) == n, f"{_cartes(a)} cartes pour {n} annoncées ({contrat}).")


@scenario("cartes et liste : douze par page, puis la suite", "rh-fichier", "direction")
def fp2(a):
    total = sum(_effectifs(a).values())
    for vue in ("Cartes", "Liste"):
        _fichier(a)
        a.toucher(vue)
        a.voit(f"1{TIRET}12 sur {total} agents")
        a.toucher("2", n=-1)
        a.voit(f"13{TIRET}{total} sur {total} agents")


@scenario("une recherche sans résultat propose de créer cet agent", "rh-fichier", "direction")
def fp3(a):
    _fichier(a)
    a.taper("Ilunga Kabongo Prosper", champ=0)
    a.voit("Aucun agent trouvé")
    a.toucher("Créer cet agent")
    a.voit(re.compile("^Nouvel agent · étape 1 sur 4$", re.I))
    for mot in ("Ilunga", "Kabongo", "Prosper"):
        a.verifie(mot in a.textes(), f"« {mot} » manque à la fiche préremplie : {a.textes()}")
    a.ordre("pop")


@scenario("l'agent de l'autre école ne se trouve jamais", "rh-fichier", "direction")
def fp7(a):
    a.verifie(int(a.base("select count(*) from staff_members where middle_name = 'INVISIBLE'")) == 1,
              "L'agent témoin manque à la base.")
    _fichier(a)
    a.taper("Kalala", champ=0)
    a.voit(re.compile(r"KALALA MUTOMBO", re.I))
    a.ne_voit_pas("INVISIBLE")
    a.taper("Invisible", champ=0)
    a.voit("Aucun agent trouvé")
