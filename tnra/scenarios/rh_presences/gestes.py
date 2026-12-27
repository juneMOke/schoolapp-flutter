"""Les gestes communs aux scénarios de RH · Présences : les pages, l'horloge,
le « second poste » (l'API) et la lecture de la base."""
import functools
import json
import http.client
import os
import re
import sys
import time
import urllib.error
import urllib.request
import uuid
from datetime import date, datetime
from pathlib import Path

from scenarios import scenario

TABLEAU, REGISTRE = "/home/rh-presences-tableau-de-bord", "/home/rh-presences-registre"
FICHE, RECAP = "/home/rh-presences-fiche", "/home/rh-presences-recap"
ETAT = os.environ.get("TNRA_ETAT", "a").upper()
DATES = {"A": date(2026, 9, 4), "B": date(2026, 9, 30), "C": date(2026, 10, 30)}
AUJOURDHUI = DATES[ETAT]


def scene(etats, *args, **options):
    """Un scénario ne se joue qu'aux dates qui lui donnent un sens (« A », « AC »)."""
    return scenario(*args, **options) if ETAT in etats else (lambda f: f)


@functools.cache
def jeu():
    sys.path.insert(0, str(Path(__file__).parents[2] / "jeux"))
    import rh_presences
    return rh_presences


# ── Écran ──
def lisse(texte):
    return re.sub(r"[\u00a0\u202f\u2009]", " ", texte).replace("\u2212", "-").replace("’", "'")


def lit(a):
    return [lisse(t) for t in a.textes()]


def montre(a, *textes, delai=45):
    """Chaque texte finit par s'afficher ; espaces, apostrophes et casse à plat."""
    for t in textes:
        def la(t=t):
            return any(t.search(v) if isinstance(t, re.Pattern) else lisse(t).casefold() in v.casefold() for v in lit(a))
        a.attendre(la, f"« {getattr(t, 'pattern', t)} »", delai)


def cache(a, *textes):
    vus = [v.casefold() for v in lit(a)]
    for t in textes:
        a.verifie(not any(lisse(t).casefold() in v for v in vus), f"« {t} » ne devrait pas s'afficher.")


def ouvrir(a, page, attendu=None, **question):
    """La page relue depuis l'accueil, au format poste."""
    a.fermer()
    a.format((1440, 2200) if page == REGISTRE else "poste")
    a.aller("/home")
    _quitter(a)
    a.aller(page, **question)
    a.charge()
    if attendu:
        montre(a, attendu)


def _quitter(a):
    """Un registre pointé mais pas validé demande avant de partir."""
    def dehors():
        if "Quitter sans valider" in lit(a):
            a.toucher("Quitter sans valider", -1)
        return a.adresse() == "/home"
    a.attendre(dehors, "l'accueil", 20)


def nom(cle):
    """« MBUYI KALOMBO Jean-Pierre », comme l'app l'écrit."""
    famille, post, prenom = next(x for x in jeu().AGENTS if x[1] == cle)[2]
    return f"{famille.upper()} {post.upper()} {prenom}"


def sur_la_ligne(a, texte, bouton):
    """Touche le bouton `bouton` de la ligne qui porte `texte`."""
    montre(a, texte)
    time.sleep(0.6)  # la ligne finit de bouger
    lignes = a.lignes()
    y, h = next((l[1], l[3]) for l in lignes if lisse(texte) in lisse(l[4]))
    memes = [l for l in lignes if (lisse(l[4]) == lisse(bouton) or bouton == "Arrivé" and l[4].startswith("Arrivé ·")) and abs(l[1] + l[3] / 2 - y - h / 2) < 34]
    a.verifie(memes, f"Pas de « {bouton} » sur la ligne de {texte}.")
    x, yy, w, hh, _ = memes[0]
    a.toucher_point(x + w // 2, yy + hh // 2)


# ── Second poste ──
@functools.cache
def poste(role="DIRECTION"):
    j = jeu()
    return j.rh.connexion(j.DIRECTION if role == "DIRECTION" else j.COMPTES[role])


def api(methode, chemin, corps=None, role="DIRECTION", brut=None):
    """(code, corps) : un refus se lit, il n'arrête rien."""
    donnees, genre = brut or (None if corps is None else json.dumps(corps).encode(), "application/json")
    r = urllib.request.Request(jeu().rh.API + chemin, donnees,
                               method=methode, headers={"Content-Type": genre,
                                                        "Authorization": f"Bearer {poste(role)['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=90) as rep:
            lu = rep.read()
            return rep.status, (json.loads(lu) if lu[:1] in (b"{", b"[") else lu)
    except urllib.error.HTTPError as e:
        if e.code == 401:
            poste.cache_clear()
            return api(methode, chemin, corps, role, brut)
        try:
            lu = e.read()
        except http.client.IncompleteRead as coupe:
            lu = coupe.partial
        return e.code, (json.loads(lu) if lu[:1] == b"{" else {})


def pointer_ailleurs(cle, ligne, jour=AUJOURDHUI, heure="07:20", role="DIRECTION"):
    """Le même agent, pointé sur un autre poste."""
    agent = jeu().rh.fixe(cle)
    return api("POST", "/sync/staff-attendance", {"authorId": poste(role)["id"], "staffAttendance": {
        "id": str(uuid.uuid5(uuid.UUID(agent), f"attendance:{jour}")), "staffMemberId": agent, "workDate": str(jour),
        "arrivalTime": None, "departureTime": None, "lateMinutes": 0, "workedMinutes": 0,
        "justificationReason": None, "justificationNote": None, "clientUpdatedAt": jeu().a(jour, heure), **ligne}}, role)


def verrou_ailleurs(geste, jour=AUJOURDHUI, motif=None):
    h = datetime.now(jeu().KIN).strftime("%H:%M")
    return api("POST", "/sync/staff-attendance-locks", {
        "gestureId": str(uuid.uuid4()), "gesture": geste, "date": str(jour), "clientRecordedAt": jeu().a(jour, h),
        "authorId": poste()["id"], "reason": motif})


def a_l_heure(jour, heure):
    """Serveur, PostgreSQL et application passent ensemble à cette heure-là."""
    jeu().regler(jour, heure)
    poste.cache_clear()
    time.sleep(1.5)


# ── Base ──
def pointage(a, cle, jour=AUJOURDHUI):
    """La ligne du serveur, ou None tant qu'elle n'y est pas."""
    lu = a.base(f"select row_to_json(r) from staff_attendance_records r where staff_member_id = '{jeu().rh.fixe(cle)}' "
                f"and work_date = '{jour}'")
    return json.loads(lu) if lu else None


def arrive(a, cle, jour=AUJOURDHUI, delai=45, **attendu):
    """Attend que le serveur porte ces valeurs pour cet agent, puis rend la ligne."""
    def vu():
        ligne = pointage(a, cle, jour)
        return ligne and all(str(ligne[k])[:len(str(v))] == str(v) if v is not None else ligne[k] is None
                             for k, v in attendu.items()) and ligne
    try:
        return a.attendre(vu, "", delai)
    except Exception:
        a.verifie(False, f"{cle} le {jour} : attendu {attendu}, au serveur {pointage(a, cle, jour)}")


def verrouille(a, debut=AUJOURDHUI, genre="DAY"):
    agent = jeu().rh.fixe("mbuyi")
    return a.base("select state from staff_attendance_locks where kind = "
                  f"'{genre}' and period_start = '{debut}' and school_id = "
                  f"(select school_id from staff_members where id = '{agent}')") == "LOCKED"


def texte_pdf(octets):
    import subprocess
    r = subprocess.run(["pdftotext", "-layout", "-", "-"], input=octets, capture_output=True, timeout=60)
    return lisse(r.stdout.decode())
