"""Les gestes communs aux scénarios de Trésorerie : ouvrir une page, lire une
carte, changer de jour, et le « second poste », qui passe par l'API."""
import functools
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
import uuid
from datetime import date
from pathlib import Path

TABLEAU, CLOTURE, CONFIG = "/home/tr-dash", "/home/tr-cloture", "/home/tr-config"
AUJOURDHUI = date(2026, 10, 22)
CLORE = r"POST .*/treasury/days/[^/]+/closures"
USD, CDF = "USD", "CDF"


@functools.cache
def jeu():
    """Le jeu de données : ses identifiants fixes et ses appels à l'API."""
    sys.path.insert(0, str(Path(__file__).parents[2] / "jeux"))
    import tresorerie
    return tresorerie


# ── Nombres : l'app sépare les milliers par des espaces insécables ──
def lisse(texte):
    return re.sub(r"[\u00a0\u202f\u2009]", " ", texte).replace("\u2212", "-").replace("’", "'")


def argent(centimes, devise):
    signe, n = "-" if centimes < 0 else "", abs(centimes)
    entier = f"{n // 100:,}".replace(",", " ")
    return f"{signe}{entier},{n % 100:02} $" if devise == USD else f"{signe}{entier} FC"


def lit(a):
    return [lisse(t) for t in a.textes()]


def montre(a, *textes, delai=45):
    """Chaque texte finit par s'afficher ; espaces, apostrophes et casse à plat."""
    for t in textes:
        cherche = (lambda v, t=t: t.search(v)) if isinstance(t, re.Pattern) else (lambda v, t=lisse(t).casefold(): t in v.casefold())
        a.attendre(lambda: any(cherche(v) for v in lit(a)), f"« {getattr(t, 'pattern', t)} »", delai)


def cache(a, *textes):
    """Casse à plat : un texte affiché en capitales ne passe pas pour absent."""
    vus = [v.casefold() for v in lit(a)]
    for t in textes:
        a.verifie(not any(lisse(t).casefold() in v for v in vus), f"« {t} » ne devrait pas s'afficher.")


# ── Second poste ──
def poste(role="CAISSIERE"):
    return jeu().connexion(os.environ[f"TNRA_{role}_EMAIL"])


def api(methode, chemin, corps=None, role="CAISSIERE"):
    """(code, corps) : un refus se lit, il n'arrête rien."""
    r = urllib.request.Request(jeu().API + chemin, None if corps is None else json.dumps(corps).encode(),
                               method=methode, headers={"Content-Type": "application/json",
                                                        "Authorization": f"Bearer {poste(role)['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=90) as rep:
            brut = rep.read()
            return rep.status, (json.loads(brut) if brut[:1] in (b"{", b"[") else brut)
    except urllib.error.HTTPError as e:
        if e.code == 401:  # le jeton du second poste a expiré
            jeu().connexion.cache_clear()
            return api(methode, chemin, corps, role)
        brut = e.read()
        return e.code, (json.loads(brut) if brut[:1] == b"{" else {})


def journee(devise, jour=AUJOURDHUI, role="CAISSIERE"):
    fiche = api("GET", f"/treasury/days/{jour}", role=role)[1]
    return next(r for r in fiche["registers"] if r["register"]["currency"] == devise)


def caisse_id(devise, role="CAISSIERE"):
    return journee(devise, role=role)["register"]["id"]


def clore_ailleurs(devise, role="PROMOTEUR", jour=AUJOURDHUI, manque=0, pourquoi=None):
    j = journee(devise, jour)
    code, corps = api("POST", f"/treasury/days/{jour}/closures", {
        "id": str(uuid.uuid4()), "registerId": j["register"]["id"], "matches": not manque,
        "shownExpectedInCents": j["expectedInCents"],
        "declaredAmountInCents": j["expectedInCents"] - manque if manque else None, "justification": pourquoi}, role)
    assert code in (200, 201), f"{code} {corps}"
    return corps


def encaisser_ailleurs(devise, montant, cle, jour=AUJOURDHUI, heure="13:30", rang=11, **plus):
    """Un versement en espèces saisi sur un autre poste."""
    j = jeu()
    qui = {**poste(), "annee": j.base("select id from academic_years where is_current and school_id = "
                                      f"'{poste()['ecole']}'")}
    # L'élève du jeu, relu : ses créances sont dans la base.
    nom, post = j.ELEVES[rang][:2]
    eleve = j.ident(f"{qui['ecole']}/eleve/{rang}")
    libelle = j.FRAIS[jour.month][1]
    creance, code, tarif = j.base(
        "select id, fee_code, fee_tariff_id from student_charges where student_id = "
        f"'{eleve}' and currency = '{devise}' and label = '{libelle}'").split("|")
    classe = j.base(f"select classroom_id from classroom_members where student_id = '{eleve}' and status = 'ACTIVE'")

    class E:
        id, reste = eleve, {(devise, libelle): montant}
        creances = {(devise, libelle): (creance, code, tarif)}
    E.nom, E.classe = f"{nom} {post}", classe
    return j.encaisser(qui, E, devise, montant, j.a(jour, heure), cle, **plus)


# ── Base ──
def ecole():
    return f"(select school_id from app_user where email = '{os.environ['TNRA_CAISSIERE_EMAIL']}')"


def clotures(a, devise, jour=AUJOURDHUI, vivantes=True):
    lu = a.base("select row_to_json(c) from cash_closures c join cash_registers r on r.id = c.register_id "
                f"where c.school_id = {ecole()} and r.currency = '{devise}' and c.cash_day = '{jour}'"
                + (" and c.reopened_at is null" if vivantes else "") + " order by c.created_at")
    return [json.loads(l) for l in lu.splitlines()]


def nombre(a, table, ou):
    return int(a.base(f"select count(*) from {table} where school_id = {ecole()} and {ou}"))


# ── Écran ──
def ouvrir(a, page, attendu=None, **question):
    """La page relue depuis l'accueil, au format poste."""
    a.fermer()
    a.format("poste")
    a.aller("/home")
    a.aller(page, **question)
    a.charge()
    if attendu:
        montre(a, attendu)


def carte(a, devise):
    """Les textes de la carte d'une caisse, du titre à la carte suivante."""
    noms = {USD: "CAISSE USD", CDF: "CAISSE CDF"}
    lignes = a.lignes()
    titres = [l for l in lignes if lisse(l[4]) in noms.values() and l[1] > 260]
    ici = next((l for l in titres if lisse(l[4]) == noms[devise]), None)
    a.verifie(ici, f"La carte {noms[devise]} manque.")
    voisine = next((l for l in titres if l is not ici), None)
    droite = voisine[0] - 40 if voisine and voisine[0] > ici[0] + 100 else 10_000
    bas = voisine[1] - 20 if voisine and voisine[1] > ici[1] + 100 else 10_000
    return [lisse(t) for x, y, _, _, t in lignes if ici[0] - 80 <= x < droite and ici[1] - 20 <= y < bas]


def demander(a, devise, page=CLOTURE):
    """Ouvre la fenêtre de clôture de cette caisse."""
    ouvrir(a, page, "Clôture de caisse")
    n = 1 if devise == CDF and sum("Clôturer la caisse" == lisse(t) for t in a.textes()) > 1 else 0
    a.toucher("Clôturer la caisse", n)
    montre(a, "LE POINT DE LA JOURNÉE", "Avez-vous bien")


def a_la_date(a, jour, heure="14:00"):
    """Serveur, PostgreSQL et application passent ensemble à ce jour-là."""
    jeu().regler(jour, heure)
    jeu().connexion.cache_clear()
    time.sleep(1.5)


def texte_pdf(octets):
    import subprocess
    r = subprocess.run(["pdftotext", "-layout", "-", "-"], input=octets, capture_output=True, timeout=60)
    return lisse(r.stdout.decode())
