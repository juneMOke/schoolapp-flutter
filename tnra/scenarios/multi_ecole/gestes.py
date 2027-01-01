"""Les gestes communs aux scénarios Multi-école : entrer, changer d'école,
saisir, et lire ce que l'appareil, le réseau et la base en disent."""
import functools
import json
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

from scenarios.tresorerie.gestes import cache, lisse, lit, montre  # noqa: F401 (repris par les scénarios)

ECOLES = "/ecoles"
REGISTRE = "/home/depenses-frais-fonctionnement"
SITES = {"GO": "Gombe", "LI": "Limete", "NG": "Ngaliema", "KI": "Kintambo"}
BASCULE = r"POST /auth/switch-school|POST .*/auth/switch-school"
RENOUVELLEMENT = r"POST .*/auth/refresh"


@functools.cache
def jeu():
    sys.path.insert(0, str(Path(__file__).parents[2] / "jeux"))
    import multi_ecole
    return multi_ecole


@functools.cache
def ids():
    """{code: identifiant de l'école}"""
    return dict(jeu().lignes("select establishment_code, id from schools"))


def compte(nom):
    return jeu().base(f"select id from app_user where email = '{os.environ[f'TNRA_{nom.upper()}_EMAIL']}'")


def api(methode, chemin, corps=None, compte="promoteur", ecole=None):
    """(code, corps, en-têtes) : un refus se lit, il n'arrête rien."""
    j = jeu()
    qui = j.connexion(os.environ[f"TNRA_{compte.upper()}_EMAIL"], ecole and ids()[ecole])
    r = urllib.request.Request(j.API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json", "Authorization": f"Bearer {qui['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=90) as rep:
            return rep.status, json.loads(rep.read() or b"null"), rep.headers
    except urllib.error.HTTPError as e:
        brut = e.read()
        return e.code, (json.loads(brut) if brut[:1] == b"{" else {}), e.headers


def chiffres(compte="promoteur", periode="CURRENT_MONTH"):
    """Ce que le serveur sert à ce compte, photo recalculée."""
    recalculer()
    return api("GET", f"/my-schools/dashboard?period={periode}", compte=compte)[1]


def recalculer():
    assert api("POST", "/platform/school-figures/refresh", {}, compte="equipe")[0] == 200


# ── Mes écoles ──
def mes_ecoles(a, **question):
    """La liste des écoles, d'où que l'on soit."""
    a.fermer()
    a.format("poste")
    if not a.adresse().startswith(ECOLES):
        ouvrir_selecteur(a)
        # Sous le titre du menu : un message peut porter le même texte.
        gauche, haut = next(l[:2] for l in a.lignes() if lisse(l[4]) == "CHANGER D'ÉCOLE")
        toutes = "Toutes mes écoles" if a.ecole != "equipe" else "Toutes les écoles clientes"
        x, y, w, h, _ = next(l for l in a.lignes() if lisse(l[4]) == toutes and l[1] > haut and gauche <= l[0] < gauche + 300)
        a.toucher_point(x + w / 2, y + h / 2)
        quitter(a)
        a.attendre(lambda: a.adresse().startswith(ECOLES), "la liste des écoles")
    a.aller(ECOLES, **question)
    a.charge()


def carte(a, site):
    """(gauche, haut, droite, bas) de la carte de cette école."""
    noms = [l for l in a.lignes() if lisse(l[4]).endswith(f"· {site}")]
    a.verifie(noms, f"La carte de {site} manque.")
    x, y = noms[0][:2]
    voisines = [l for l in a.lignes() if any(lisse(l[4]).endswith(f"· {s}") for s in SITES.values())]
    droite = min((l[0] for l in voisines if l[0] > x + 100), default=x + 400) - 80
    bas = min((l[1] for l in voisines if l[1] > y + 100 and abs(l[0] - x) < 60), default=y + 460)
    return x - 90, y - 30, droite, bas


def textes_de(a, site):
    g, h, d, b = carte(a, site)
    return [lisse(l[4]) for l in a.lignes() if g <= l[0] < d and h <= l[1] < b]


def toucher_ligne(a, trouver):
    """Touche la ligne que rend `trouver`, amenée d'abord à l'écran : les textes
    se lisent aussi sous le pli, mais un appui n'y touche rien."""
    y = trouver()[1]
    if not 80 <= y <= 1040:
        a.ordre("scroll", dy=y - 500)
        time.sleep(0.6)
    x, y, w, h, texte = trouver()
    a.verifie(68 <= y <= 1090, f"« {texte} » reste hors de l'écran (y = {y}).")
    a.toucher_point(x + w / 2, y + h / 2)


def _bouton(a, site, texte):
    def la():
        g, h, d, b = carte(a, site)
        vus = [l for l in a.lignes() if g <= l[0] < d and h <= l[1] < b and lisse(l[4]) == texte]
        a.verifie(vus, f"Pas de « {texte} » sur la carte de {site}.")
        return vus[-1]
    toucher_ligne(a, la)


def fiche(a, site):
    _bouton(a, site, "Fiche")
    montre(a, "FICHE DE L'ÉCOLE")
    # Elle glisse depuis le bord : un appui parti trop tôt tombe à côté et la ferme.
    ou = lambda: next((l[0] for l in a.lignes() if lisse(l[4]) == "FICHE DE L'ÉCOLE"), None)
    x = None
    while x is None or x != ou():
        x = ou()
        time.sleep(0.3)


def entrer(a, code):
    """Ouvre l'école depuis Mes écoles et attend son accueil."""
    if not a.adresse().startswith(ECOLES):
        return basculer(a, code)
    _bouton(a, SITES[code], "Entrer")
    dedans(a, code)


def dedans(a, code, delai=60):
    a.attendre(lambda: a.session()["ecole"] == ids()[code] and not a.adresse().startswith((ECOLES, "/splash")),
               f"l'ouverture de {SITES[code]}", delai)
    s = a.session()
    a.verifie(s["jeton"] and s["jeton"]["ecole"] == ids()[code],
              f"À {SITES[code]}, le jeton est celui d'une autre école : {s['jeton']}.")


# ── Sélecteur ──
def ouvrir_selecteur(a):
    """Le bouton d'école de la barre : le nom du site, tout en haut."""
    def bouton():
        return next((l for l in a.lignes() if l[1] < 68 and lisse(l[4]) in SITES.values()), None)
    x, y, w, h, _ = a.attendre(bouton, "l'école ouverte, dans la barre")
    a.toucher_point(x + w / 2, y + h / 2)
    montre(a, "CHANGER D'ÉCOLE")


def choisir(a, code, quitte=True):
    gauche, haut = next(l[:2] for l in a.lignes() if lisse(l[4]) == "CHANGER D'ÉCOLE")
    la = [l for l in a.lignes() if l[1] > haut and gauche <= l[0] < gauche + 300 and lisse(l[4]) == SITES[code]]
    a.verifie(la, f"{SITES[code]} manque dans la liste.")
    x, y, w, h, _ = la[0]
    a.toucher_point(x + w / 2, y + h / 2)
    if quitte:
        quitter(a)


def quitter(a):
    """Des saisies attendent leur envoi : l'app essaie (6 s au plus), prévient,
    et on part quand même. Rien en attente : elle part tout de suite."""
    ecole, ici, fin = a.session()["ecole"], a.adresse(), time.time() + 8
    while time.time() < fin and a.session()["ecole"] == ecole and a.adresse() == ici:
        if "Quitter l'école" in [lisse(t) for t in a.textes()]:
            return a.toucher("Quitter l'école")
        time.sleep(0.3)


def basculer(a, code):
    ouvrir_selecteur(a)
    choisir(a, code)
    dedans(a, code)


# ── Une saisie : elle marche hors ligne et se relit en base ──
def demander(a, titre, montant="12"):
    """Une demande de dépense dans l'école ouverte."""
    a.fermer()
    a.aller(REGISTRE)
    a.charge()
    a.toucher("Nouvelle dépense")
    a.voit("Demander une dépense de fonctionnement")
    a.taper(titre, champ=1)
    a.taper(montant, champ=3)
    a.toucher("Déposer la demande")
    a.ne_voit_plus("Demander une dépense de fonctionnement")
    time.sleep(1)
    a.fermer()


def depenses(titre):
    """[(code de l'école, compte)] : où ce titre est arrivé, et par qui."""
    return [tuple(l) for l in jeu().lignes(
        "select s.establishment_code, e.created_by from expenses e join schools s on s.id = e.school_id "
        f"where e.title = '{titre}'")]


def arrive(a, titre, code, compte="promoteur", delai=60):
    """Une fois, dans cette école, à ce nom."""
    a.attendre(lambda: depenses(titre), f"« {titre} » en base", delai)
    time.sleep(2)  # un doublon arriverait maintenant
    vu = depenses(titre)
    a.verifie(vu == [(code, os.environ[f"TNRA_{compte.upper()}_EMAIL"])], f"« {titre} » : {vu}, attendu une fois à {code}.")


# ── Preuve par le réseau ──
def rien_de_travers(a, depuis):
    """Depuis ce rang, l'école annoncée est toujours celle du jeton."""
    faux = [p for p in a.relais.passages(depuis=depuis) if p[5] and p[4] and p[5].lower() != p[4].lower()]
    a.verifie(not faux, f"Requêtes parties avec le jeton d'une autre école : {faux[:4]}")
