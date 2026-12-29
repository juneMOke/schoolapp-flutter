"""Droits et cohérence (DR1 à DR4) : ce que chaque compte voit, et ce que le
serveur lui accorde vraiment."""
import re
import time

from scenarios.agenda.gestes import (CALENDRIERS, HORAIRE, api, cache, calendrier, classe, ecole, jeu, montre, ouvrir, poste, scene)

PAGE, SUIVANT, ANNEE = "agenda-droits", "2027-2028", "2026-2027"


def _tentatives(a, role):
    """Le code rendu à chaque geste, avec un corps que seul un droit absent refuse en 403."""
    brouillon = calendrier(a, SUIVANT)
    ligne = {nature: jeu().evenement(brouillon, f"droit-{role}-{nature}", nature, "Essai", "2027-10-06") for nature in ("ASSESSMENT", "SCHOOL_LIFE", "BREAK")}
    codes = {"publier": api("POST", f"/calendar/calendars/{brouillon}/publish", {"revision": 0}, role)[0]}
    for nature, corps in ligne.items():
        code, rendu = api("POST", "/sync/calendar/events", {"events": [corps]}, role)
        codes[nature] = code if code != 200 else rendu["results"][0]["reason"] or rendu["results"][0]["outcome"]
    codes["horaire"] = api("POST", f"/schedule/classrooms/{classe('7e CTEB C')}/timetable/draft/{jeu().ident('rien')}/publish", {"revision": 0}, role)[0]
    return codes


# Ce qui doit être refusé à chacun (arbitrage 1) ; le reste doit passer le droit.
REFUS = {"cp": {"publier", "SCHOOL_LIFE", "BREAK"}, "enseignant": {"publier", "ASSESSMENT", "SCHOOL_LIFE", "BREAK", "horaire"},
         "secretariat": {"publier", "ASSESSMENT", "BREAK", "horaire"}}


def _droits(role):
    @scene("A", f"droits : {role}", PAGE, role, ecrit=True, ordre=55)
    def dr1(a):
        codes = _tentatives(a, role)
        refuses = {geste for geste, code in codes.items() if code == 403 or code == "CALENDAR_NATURE_FORBIDDEN"}
        a.verifie(refuses == REFUS[role], f"{role} : {codes}")
        ouvrir(a, CALENDRIERS, "Calendriers scolaires")
        cache(a, "Nouveau calendrier", "Dupliquer pour", "Supprimer le brouillon")
        if role == "secretariat":  # pas de droit de lecture : ni menu, ni page
            a.aller("/home")
            a.aller(HORAIRE)
            time.sleep(3)
            cache(a, "Chercher une classe", "Modifier")
            return
        ouvrir(a, HORAIRE, "Emploi du temps")
        if "horaire" in REFUS[role]:
            cache(a, "Modifier", "Copier")
        else:
            montre(a, "Modifier")
    dr1.__name__ = f"dr1_{role}"
    return dr1


for _role in REFUS:
    _droits(_role)


@scene("A", "l'enseignant ne reçoit aucun brouillon", PAGE, "enseignant", ordre=56)
def dr2(a):
    ouvrir(a, CALENDRIERS, "Calendriers scolaires")
    cache(a, SUIVANT, "Brouillon", "à vérifier")
    # Par son adresse directe, le brouillon n'existe pas pour lui.
    ouvrir(a, CALENDRIERS, "Calendriers scolaires", annee=SUIVANT)
    cache(a, "Brouillon", "Bulletins")
    for flux in ("calendars", "events"):
        code, corps = api("GET", f"/sync/calendar/{flux}?limit=500", role="enseignant")
        a.verifie(code == 200 and calendrier(a, SUIVANT) not in str(corps), f"Le flux {flux} porte le brouillon.")
    ouvrir(a, HORAIRE, "Emploi du temps", classe=classe("8e CTEB B"))
    cache(a, "Brouillon", "Modifier")


@scene("A", "rien de l'école témoin", PAGE, "direction", ordre=57)
def dr3(a):
    ici = ecole()
    a.verifie(poste("temoin")["ecole"] != ici, "Le témoin est dans la même école.")
    ouvrir(a, CALENDRIERS, f"Calendrier {ANNEE}", annee=ANNEE, vue="list")
    a.format((1440, 3200))
    montre(a, "Réunion des parents")
    a.ne_voit_pas(r"Événement invisible")
    for flux in ("calendars", "events"):
        code, corps = api("GET", f"/sync/calendar/{flux}?limit=500")
        a.verifie(code == 200 and "Événement invisible" not in str(corps), f"Le flux {flux} porte l'école témoin.")
    for nom, ident in jeu().classes(poste("temoin")).items():
        code, _ = api("GET", f"/schedule/classrooms/{ident}/timetable")
        a.verifie(code in (403, 404), f"L'emploi du temps du témoin se lit : {code}")


@scene("A", "un jour fermé l'est partout", PAGE, "direction", ordre=58)
def dr4(a):
    noel = "2026-12-25"
    ouvrir(a, HORAIRE, "7e CTEB A", classe=classe("7e CTEB A"), semaine="2026-12-21")
    montre(a, re.compile("Noël"), re.compile("Examens du 1er semestre"))
    code, corps = api("GET", f"/hr/attendance-stats?from={noel}&to={noel}")
    a.verifie(code == 200 and corps["kpis"]["scored"] == 0 and corps["kpis"]["unscored"] == 0, f"Noël compte des jours de travail : {code} {str(corps)[:200]}")
