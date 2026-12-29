"""Les gestes communs aux scénarios d'Agenda et Horaires : les pages, la date
simulée, le « second poste » (l'API) et la lecture de la base."""
import functools
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from datetime import date

from scenarios import scenario

CALENDRIERS = "/home/agenda-calendrier"
HORAIRE = "/home/agenda-emploi-du-temps"
ETAT = os.environ.get("TNRA_ETAT", "m").upper()
JOUR = os.environ.get("TNRA_JOUR", "a").upper()
DATES = {"A": date(2026, 12, 27), "B": date(2027, 1, 12), "C": date(2027, 9, 6)}
AUJOURDHUI = DATES[JOUR]
DEPART = {"A": "09:30", "B": "08:30", "C": "08:00"}[JOUR]


def scene(jours, *args, base="M", **options):
    """Un scénario ne se joue qu'aux dates (« A », « AB ») et sur la base (« M »
    ou « N ») qui lui donnent un sens."""
    return scenario(*args, **options) if JOUR in jours and ETAT == base else (lambda f: f)


@functools.cache
def jeu():
    sys.path.insert(0, str(os.path.join(os.path.dirname(__file__), "..", "..", "jeux")))
    import agenda
    return agenda


# ── Écran ──
def lisse(texte):
    return re.sub(r"[\u00a0\u202f\u2009]", " ", texte).replace("\u2212", "-").replace("’", "'")


def lit(a):
    return [lisse(t) for t in a.textes()]


def _la(cherche, vus):
    if isinstance(cherche, re.Pattern):
        return any(cherche.search(v) for v in vus)
    return any(lisse(cherche).casefold() in v.casefold() for v in vus)


def montre(a, *textes, delai=45):
    """Chaque texte finit par s'afficher ; espaces, apostrophes et casse à plat."""
    for t in textes:
        a.attendre(lambda t=t: _la(t, lit(a)), f"« {getattr(t, 'pattern', t)} »", delai)


def cache(a, *textes):
    vus = lit(a)
    for t in textes:
        a.verifie(not _la(t, vus), f"« {t} » ne devrait pas s'afficher.")


def exact(a, texte, delai=45):
    """Un texte entier, pas un morceau : « 7 » n'est pas dans « 27 »."""
    a.attendre(lambda: lisse(texte) in [v.strip() for v in lit(a)], f"« {texte} » exactement", delai)


def ouvrir(a, page, attendu=None, format="poste", **question):
    """La page relue depuis l'accueil, réseau rétabli sauf coupure demandée (`couper_reseau`)."""
    a.fermer()
    if a.relais and not getattr(a, "coupe", False):
        a.relais.retablir()
    a.format(format)
    a.aller("/home")
    a.aller(page, **question)
    a.charge()
    if attendu:
        montre(a, attendu)


def place(a, texte, n=0):
    """Le centre du n-ième texte (contenu, puis exact d'abord) : un point à glisser."""
    montre(a, texte)
    lignes = a.lignes()
    vus = [l for l in lignes if lisse(l[4]).strip() == lisse(texte)] or [l for l in lignes if lisse(texte) in lisse(l[4])]
    x, y, w, h, _ = vus[n]
    return x + w // 2, y + h // 2


def tuile(a, titre):
    """Les textes de la tuile du bandeau qui porte ce titre."""
    montre(a, titre)
    lignes = a.lignes()
    x, y = next((l[0], l[1]) for l in lignes if lisse(l[4]).casefold() == lisse(titre).casefold())
    return [lisse(l[4]) for l in lignes if x - 40 <= l[0] <= x + 160 and y - 6 <= l[1] <= y + 90]


# ── Second poste ──
@functools.cache
def poste(role=None):
    # Chaque base a son école : R sur la base M, l'école aux deux rythmes sur la base N.
    role = role or {"M": "direction", "N": "rythmes"}[ETAT]
    return jeu().connexion(os.environ[f"TNRA_{role.upper()}_EMAIL"])


def api(methode, chemin, corps=None, role=None):
    """(code, corps) : un refus se lit, il n'arrête rien."""
    r = urllib.request.Request(jeu().API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json", "Authorization": f"Bearer {poste(role)['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=90) as rep:
            lu = rep.read()
            return rep.status, (json.loads(lu) if lu[:1] in (b"{", b"[") else lu)
    except urllib.error.HTTPError as e:
        lu = e.read()
        if e.code == 401:
            poste.cache_clear()
            jeu().session.cache_clear()
            return api(methode, chemin, corps, role)
        return e.code, (json.loads(lu) if lu[:1] == b"{" else {})


def refuse(a, reponse, code):
    a.verifie(reponse[1].get("detailCode") == code, f"Refus attendu {code}, reçu {reponse[0]} {str(reponse[1])[:300]}")


def envoyer(calendrier, cle, nature, titre, debut, fin=None, role=None, **plus):
    """Un événement posé depuis un autre poste ; rend le résultat de sa ligne."""
    ligne = {**jeu().evenement(calendrier, cle, nature, titre, debut, fin), **plus}
    code, corps = api("POST", "/sync/calendar/events", {"events": [ligne]}, role)
    assert code == 200, (code, corps)
    return corps["results"][0]


def a_l_heure(jour, heure):
    """Serveur, PostgreSQL et application passent ensemble à cette heure-là."""
    jeu().regler(jour, heure)
    poste.cache_clear()
    time.sleep(1.5)


# ── Base ──
def ecole():
    return poste()["ecole"]


def calendrier(a, annee, champ="id"):
    """Un champ du calendrier de l'école de référence, « » s'il n'existe pas. Les bornes sont celles du cadre."""
    if champ in ("start_date", "end_date"):
        champ = (f"coalesce(school_calendars.{champ}, (select f.{champ} from national_calendar_frameworks f "
                 "where f.year_label = school_calendars.year_label))")
    return a.base(f"select {champ} from school_calendars where school_id = '{ecole()}' and year_label = '{annee}'")


def internes(a, annee, quoi="count(*)", si="true"):
    return a.base(f"select {quoi} from school_calendar_events e join school_calendars c on c.id = e.calendar_id "
                  f"where c.school_id = '{ecole()}' and c.year_label = '{annee}' and e.deleted_at is null and {si}")


def classe(nom):
    return jeu().classes(poste())[nom]


def attend_base(a, lire, attendu, quoi, delai=45):
    """La base finit par dire cela (l'envoi part en arrière-plan)."""
    vu = [None]

    def pareil():
        vu[0] = lire()
        return vu[0] == attendu
    try:
        a.attendre(pareil, quoi, delai)
    except Exception:
        a.verifie(False, f"{quoi} : {vu[0]!r} au lieu de {attendu!r}")


def tout_parti(a, delai=60):
    """La file de l'appareil est vide, sans rien en erreur."""
    a.attendre(lambda: (lambda s: s["attente"] == 0 and s["erreurs"] == 0)(a.session()), "la file vide", delai)


# ── Maquettes ──
def prendre(a, dossier, page, image, *gestes, texte=1, fige=True, defile=0, telephone=False, **question):
    """Ouvre la page, joue les gestes, prend l'image au format de sa maquette.
    `telephone` : les gestes aussi se jouent au téléphone (une fenêtre y monte du bas)."""
    a.fermer()
    a.format("poste")
    a.aller("/home")
    a.toucher_point(600, 34)
    a.format((1280, 1600))
    if any(x < 200 and "CONNECT" in t for x, _, _, _, t in a.lignes()):
        a.toucher_point(231, 41)  # les maquettes d'ordinateur ont le menu replié
        time.sleep(0.6)
    if telephone:
        a.format((360, 740))
    a.aller(page, **question)
    if fige:
        a.charge()
    for geste in gestes:
        geste() if callable(geste) else a.toucher(geste)
    a.survoler(700, 5)
    a.maquette(f"{dossier}-{image}", f"{dossier}/{image}", texte=texte, fige=fige, defile=defile)


def couper_reseau(a):
    """Hors ligne pour l'application aussi : le relais refuse, et le poste se dit sans réseau."""
    a.coupe = True
    a.relais.debrancher()
    a.ordre("reseau", on=0)


def rendre_reseau(a):
    a.coupe = False
    a.relais.retablir()
    a.ordre("reseau", on=1)


def etats(a, dossier, page, motif, chargement=(), erreurs=(), **question):
    """Les états d'une première ouverture, qui n'a encore rien sur l'appareil."""
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    try:
        for image in chargement:
            a.relais.retenir(motif)
            prendre(a, dossier, page, image, fige=False, **question)
            a.relais.retablir()
        for code, image in erreurs:
            a.relais.repondre(code, motif, fois=30)
            prendre(a, dossier, page, image, **question)
            a.relais.retablir()
    finally:
        a.relais.retablir()


def texte_pdf(octets):
    r = subprocess.run(["pdftotext", "-layout", "-", "-"], input=octets, capture_output=True, timeout=60)
    return lisse(r.stdout.decode())
