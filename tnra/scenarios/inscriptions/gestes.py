"""Les gestes communs aux scénarios Inscriptions : ouvrir un écran, saisir dans
l'assistant, et lire ce que la base et le serveur en disent."""
import functools
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

from scenarios.tresorerie.gestes import cache, lisse, lit, montre  # noqa: F401 (repris par les scénarios)

TDB = "/home/inscriptions-dashboard"
LISTE = "/inscriptions/premiere-inscription"
ASSISTANT = LISTE + "/nouvelle"
DOSSIER = "/enrollments/detail/"


@functools.cache
def jeu():
    sys.path.insert(0, str(Path(__file__).parents[2] / "jeux"))
    import inscriptions
    return inscriptions


@functools.cache
def eleves(code="GO"):
    """Les 468 élèves du jeu, tels que la base les a reçus."""
    return jeu().liste(code)


def nomme(nom, prenom):
    return next(e for e in eleves() if e["nom"] == nom and e["prenom"] == prenom)


def matricule_annuel(a, eleve):
    """« GO-M1-000014 » : le matricule de l'année, tel que le serveur le compose (niveau au lieu de l'année)."""
    classique, code = a.base(f"""select s.matriculation_number, l.catalog_level_code from students s
        join enrollments e on e.student_id = s.id join academic_years y on y.id = e.academic_year_id and y.is_current
        join school_levels l on l.id = e.school_level_id where s.id = '{eleve}'""").split("|")
    debut, _, numero = classique.rsplit("-", 2)
    return f"{debut}-{code}-{numero}"


def api(methode, chemin, corps=None, role="DIRECTION"):
    """(code, corps) d'un second poste : un refus se lit, il n'arrête rien."""
    qui = jeu().connexion(os.environ[f"TNRA_{role}_EMAIL"])
    from multi_ecole import API
    r = urllib.request.Request(API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json", "Authorization": f"Bearer {qui['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=90) as rep:
            brut = rep.read()
            return rep.status, (json.loads(brut) if brut[:1] in (b"{", b"[") else brut)
    except urllib.error.HTTPError as e:
        brut = e.read()
        return e.code, (json.loads(brut) if brut[:1] == b"{" else brut)


def table(a, requete, *colonnes):
    """La première ligne d'une lecture, en dictionnaire ; {} si rien."""
    r = a.base(requete)
    return dict(zip(colonnes, r.splitlines()[0].split("|"))) if r else {}


# ── Écrans ──
def ouvrir(a, page, attendu, **question):
    a.fermer()
    a.format("poste")
    a.aller(page, **question)
    quitter(a)
    montre(a, attendu)
    a.charge()


def corbeille(a):
    """« Supprimer la saisie » : l'avant-dernière icône de la barre du haut."""
    icones = sorted(l[0] + l[2] / 2 for l in a.lignes() if l[1] < 60 and l[2] == l[3] and 16 <= l[2] <= 26 and l[0] > 700)
    a.toucher_point(icones[-2], 35)


def quitter(a):
    """Une saisie restée ouverte demande avant de se laisser quitter."""
    time.sleep(0.6)
    for sortie in ("Quitter et tout perdre", "Quitter, reprendre plus tard", "Quitter sans enregistrer"):
        if any(lisse(t) == sortie for t in lit(a)):
            return toucher(a, sortie, -1)


def tdb(a, **question):
    ouvrir(a, TDB, "élèves inscrits", **question)


def liste(a, **question):
    ouvrir(a, LISTE, "Rechercher un élève", **question)


def dossier(a, e, **question):
    ouvrir(a, DOSSIER + (e if isinstance(e, str) else e["ins"]), "Identité de l'élève", vue="dossier", **question)


def place(a, texte, n=0, exact=False):
    """(x, y, l, h) du énième texte, espaces, apostrophes et casse à plat."""
    voulu = lisse(texte).casefold()

    def vus():
        return [l for l in a.lignes() if (lisse(l[4]).casefold().strip(" *") == voulu if exact else voulu in lisse(l[4]).casefold())]
    trouve = a.attendre(vus, f"« {texte} »")
    return trouve[n][:4]


def toucher(a, texte, n=0, exact=False):
    x, y, w, h = place(a, texte, n, exact)
    if y + h > 1080:  # sous le bas du poste (1100) : on y descend d'abord
        a.ordre("scroll", dy=y - 500)
        x, y, w, h = place(a, texte, n, exact)
    a.toucher_point(x + w / 2, y + h / 2)


def nombre(texte):
    return int(re.sub(r"\D", "", texte) or 0)


# ── Synchronisation ──
def parti(a, delai=60):
    """Attend que l'appareil n'ait plus rien à envoyer."""
    a.attendre(lambda: a.session()["attente"] in (0, [], {}, None), "l'envoi de la file d'attente", delai)


# ── Assistant ──
def assistant(a):
    """L'assistant sur une saisie neuve, d'où que l'on soit."""
    liste(a)
    toucher(a, "Nouvelle inscription")
    montre(a, "Qui inscrivez-vous, et où habite-t-il ?")


def champ(a, exemple_ou_rang, texte):
    a.taper(texte, champ=exemple_ou_rang)


def identite(a, nom, post, prenom=None, genre="Garçon", ne=None):
    a.taper(nom, champ=0)
    a.taper(post, champ=1)
    if prenom:
        a.taper(prenom, champ=2)
    if ne:
        a.taper(ne, champ=3)
    toucher(a, {"Garçon": "Masculin", "Fille": "Féminin"}[genre], exact=True)


def continuer(a, attendu=None):
    toucher(a, "Continuer", -1, exact=True)
    if attendu:
        montre(a, attendu)


def action_de_ligne(a, e, rang):
    """Une action de la ligne d'un élève : 0 imprimer, 1 désactiver, 2 voir."""
    _, y, _, h = place(a, f"{e['nom']} {e['post']}")
    icones = sorted((x, iy, w, ih) for x, iy, w, ih, t in a.lignes()  # une icône : un carré, un seul glyphe
                    if w == ih and 16 <= w <= 24 and len(t.strip()) <= 1 and abs((iy + ih / 2) - (y + h / 2)) < 24)
    x, iy, w, ih = icones[-3:][rang]
    a.toucher_point(x + w / 2, iy + ih / 2)


def choisir(a, libelle, valeur, n=0):
    """Ouvre la liste déroulante sous son libellé et y prend une valeur (None : la première)."""
    x, y, w, h = place(a, libelle, n, exact=True)
    if y > 950:
        a.ordre("scroll", dy=y - 500)
        x, y, w, h = place(a, libelle, n, exact=True)
    avant = a.lignes()
    a.toucher_point(x + 60, y + h + 30)

    def ouverte():
        return [l for l in a.lignes() if l not in avant and len(l[4].strip()) > 1]
    options = a.attendre(ouverte, f"les choix de « {libelle} »")
    cible = options[0] if valeur is None else a.attendre(
        lambda: next((l for l in ouverte() if lisse(l[4]).strip() == valeur), None), f"« {valeur} » dans « {libelle} »")
    a.toucher_point(cible[0] + cible[2] / 2, cible[1] + cible[3] / 2)
    time.sleep(0.4)
