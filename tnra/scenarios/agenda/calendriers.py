"""Calendriers scolaires (CA1 à CA16). Les nombres attendus se recomptent dans
la base ; les écritures se suivent, chacune part de ce que la précédente laisse."""
import re
import time
from datetime import date, timedelta

from scenarios.agenda.gestes import (couper_reseau, rendre_reseau, AUJOURDHUI, CALENDRIERS, a_l_heure, api, attend_base, cache, calendrier, ecole, envoyer, exact,
                                     internes, jeu, lisse, lit, montre, ouvrir, place, refuse, scene, tout_parti, tuile)

PAGE, QUI = "agenda-calendriers", "direction"
TITRE, SUIVANT, ANNEE = "Calendriers scolaires", "2027-2028", "2026-2027"
MOIS = ("janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc.")


def _court(jour):
    return f"{'1er' if jour.day == 1 else jour.day} {MOIS[jour.month - 1]}"


def _avancement(a):
    """(semaine, semaines, pourcentage), recalculés depuis les bornes en base."""
    debut, fin = (date.fromisoformat(calendrier(a, ANNEE, c)) for c in ("start_date", "end_date"))
    lundi = debut - timedelta(debut.weekday())
    semaine = (AUJOURDHUI - lundi).days // 7 + 1
    total = ((fin - timedelta(fin.weekday())) - lundi).days // 7 + 1
    return semaine, total, round(100 * semaine / total)


def _menu(a, annee):
    """Ouvre le menu de la carte d'une année : le bouton suit son titre."""
    montre(a, annee)
    lignes = a.lignes()
    x, y, w, h, _ = [l for l in lignes if lisse(l[4]).strip() == annee][-1]
    # Le bouton est une icône, au bord droit de la carte, à hauteur du titre.
    icones = [l for l in lignes if len(l[4].strip()) == 1 and "\ue000" <= l[4].strip() <= "\uf8ff" and x + w < l[0] < x + 420 and abs(l[1] - y) < 40]
    for l in sorted(icones, key=lambda l: -l[0]):
        a.toucher_point(l[0] + l[2] // 2, l[1] + l[3] // 2)
        time.sleep(0.4)
        if any("Supprimer le brouillon" in t or "Dupliquer" in t for t in lit(a)[-4:]):
            return
    a.verifie(False, f"Le menu de la carte {annee} ne s'ouvre pas.")


@scene("A", "le bandeau dit où en est l'année, comme la base", PAGE, QUI, ordre=20)
def ca1(a):
    ouvrir(a, CALENDRIERS, TITRE)
    semaine, total, part = _avancement(a)
    a.verifie((semaine, total, part) == (16, 44, 36), f"La base donne {semaine}/{total}, {part} %")
    montre(a, f"{part}%", f"Semaine {semaine} sur {total} · 7 sept. 2026 → 9 juil. 2027 · publié le 24 août 2026", "En vigueur")


@scene("AB", "les tuiles de l'année", PAGE, QUI, ordre=21)
def ca2(a):
    ouvrir(a, CALENDRIERS, TITRE)
    if AUJOURDHUI == date(2026, 12, 27):
        prochain = date.fromisoformat(a.base(
            "select min(i.start_date) from national_calendar_items i join national_calendar_frameworks f on f.id = i.framework_id "
            f"where f.year_label = '{ANNEE}' and i.nature in ('EXAM', 'BREAK') and i.start_date > '{AUJOURDHUI}'"))
        maintenant, periode = tuile(a, "En ce moment"), tuile(a, "Période")
        a.verifie(any("Examens du 1er semestre" in t for t in maintenant), f"En ce moment : {maintenant}")
        a.verifie(any("Examens du 1er semestre" in t for t in periode), f"Période : {periode}")
        exact(a, f"J-{(prochain - AUJOURDHUI).days}")
        a.verifie(internes(a, SUIVANT, si="e.to_verify") in tuile(a, "À vérifier"), f"À vérifier : {tuile(a, 'À vérifier')}")
    else:
        montre(a, "Cours normaux")
        a.verifie(any("P3" in t for t in tuile(a, "Période")), f"Période : {tuile(a, 'Période')}")


@scene("A", "la frise dans l'ordre, et le détail en lecture seule", PAGE, QUI, ordre=22)
def ca3(a):
    ouvrir(a, CALENDRIERS, "Prochains rendez-vous")
    attendus = a.base(
        "select title from (select i.title, i.start_date, i.end_date from national_calendar_items i join national_calendar_frameworks f "
        f"on f.id = i.framework_id where f.year_label = '{ANNEE}' and i.nature <> 'PERIOD' union all select title, start_date, end_date from "
        f"school_calendar_events where calendar_id = '{calendrier(a, ANNEE)}' and deleted_at is null) x where end_date >= '{AUJOURDHUI}' "
        "order by start_date limit 4").splitlines()
    haut = place(a, "Prochains rendez-vous")[1]
    vus = [lisse(l[4]) for l in sorted(a.lignes()) if haut < l[1] < haut + 260]
    rangs = [next((n for n, v in enumerate(vus) if lisse(t) in v), -1) for t in attendus]
    a.verifie(-1 not in rangs and rangs == sorted(rangs), f"Frise : attendu {attendus}, vu {vus}")
    montre(a, "En cours")
    a.toucher("Vacances de Noël et Nouvel An", -1)
    montre(a, "Voir dans le calendrier", "Cadre national")
    cache(a, "Supprimer", "Remplacer…")


@scene("A", "« Voir dans le calendrier » arrive au bon mois", PAGE, QUI, ordre=23)
def ca4(a):
    ouvrir(a, CALENDRIERS, "Prochains rendez-vous")
    a.toucher("Vacances de Noël et Nouvel An", -1)
    a.toucher("Voir dans le calendrier")
    a.attendre(lambda: f"annee={ANNEE}" in a.adresse(), "le calendrier de l'année")
    montre(a, "Décembre 2026")


@scene("A", "« À venir » et « Archives », égales à la base", PAGE, QUI, ordre=24)
def ca5(a):
    ouvrir(a, CALENDRIERS, "Archives")
    passes = a.base("select count(*) from school_calendars c left join national_calendar_frameworks f on f.year_label = c.year_label "
                    f"where c.school_id = '{ecole()}' and coalesce(c.end_date, f.end_date) < '{AUJOURDHUI}'")
    a.verifie(passes == "3", f"{passes} archives en base")
    montre(a, "Brouillon", "Cadre national attendu", f"{internes(a, SUIVANT, si='e.to_verify')} à vérifier")
    a.toucher("Afficher")
    montre(a, "2025-2026", "2024-2025", "2023-2024", "Archivé")
    a.capture("agenda-calendriers-archives")


@scene("A", "« À vérifier » ouvre les sept éléments du brouillon", PAGE, QUI, ordre=25)
def ca6(a):
    ouvrir(a, CALENDRIERS, TITRE)
    a.toucher("À VÉRIFIER")
    a.attendre(lambda: f"annee={SUIVANT}" in a.adresse(), "le brouillon")
    titres = internes(a, SUIVANT, quoi="string_agg(e.title, '|')", si="e.to_verify").split("|")
    a.verifie(len(titres) == 7, f"{len(titres)} à vérifier en base")
    a.format((1440, 2600))
    montre(a, *titres)
    cache(a, *internes(a, SUIVANT, quoi="string_agg(e.title, '|')", si="not e.to_verify").split("|"))


@scene("A", "hors ligne : les mêmes chiffres, sans les gestes en ligne", PAGE, QUI, ordre=26)
def ca13(a):
    ouvrir(a, CALENDRIERS, TITRE)
    montre(a, "Nouveau calendrier")
    couper_reseau(a)
    try:
        montre(a, "Hors ligne.", "Dernière synchronisation", delai=60)
        montre(a, "36%", "Semaine 16 sur 44", "7 à vérifier")
        cache(a, "Nouveau calendrier", "Dupliquer pour")
    finally:
        rendre_reseau(a)


@scene("A", "une école sans calendrier est invitée à créer le sien", PAGE, "vide", ordre=27)
def ca14_vide(a):
    ouvrir(a, CALENDRIERS, "Aucun calendrier scolaire")
    montre(a, f"Créer le calendrier {ANNEE}")


# ── Écritures ──
@scene("A", "supprimer un brouillon, et ce qui ne se supprime pas", PAGE, QUI, ecrit=True, ordre=60)
def ca11(a):
    ici, publie = calendrier(a, SUIVANT), calendrier(a, ANNEE)
    refuse(a, api("DELETE", f"/calendar/calendars/{publie}?revision={calendrier(a, ANNEE, 'revision')}"), "CALENDAR_PUBLISHED")
    refuse(a, api("DELETE", f"/calendar/calendars/{ici}?revision=0"), "CALENDAR_CHANGED")
    # Le défaut de la revue : supprimer juste après avoir modifié.
    ouvrir(a, CALENDRIERS, f"Calendrier {SUIVANT}", annee=SUIVANT, vue="list")
    a.format((1440, 2600))
    a.toucher("Interrogations de la P1", -1)
    a.toucher("Date vérifiée", -1)
    attend_base(a, lambda: internes(a, SUIVANT, si="e.to_verify"), "6", "éléments à vérifier")
    tout_parti(a)
    a.toucher("Tous les calendriers")
    _menu(a, SUIVANT)
    a.toucher("Supprimer le brouillon", -1)
    montre(a, f"Supprimer le brouillon {SUIVANT} ?", "Garder le brouillon")
    a.toucher("Supprimer le brouillon", -1)
    attend_base(a, lambda: calendrier(a, SUIVANT, "count(*)"), "0", "suppression")
    a.attendre(lambda: SUIVANT not in [t.strip() for t in lit(a)], "la carte sortie")
    code, corps = api("GET", "/calendar/calendars")
    a.verifie(SUIVANT not in [c["yearLabel"] for c in corps["calendars"]], "Le second poste voit encore le brouillon.")


def _supprimer_ailleurs(a):
    ici = calendrier(a, SUIVANT)
    if ici:
        code, corps = api("DELETE", f"/calendar/calendars/{ici}?revision={calendrier(a, SUIVANT, 'revision')}")
        a.verifie(code in (200, 204), f"Suppression par l'autre poste : {code} {corps}")


@scene("A", "créer en deux étapes, réponse perdue : un seul brouillon", PAGE, QUI, ecrit=True, ordre=61)
def ca7_ca10(a):
    _supprimer_ailleurs(a)
    ouvrir(a, CALENDRIERS, TITRE)
    a.toucher("Nouveau calendrier")
    montre(a, "Choisir l'année scolaire", SUIVANT, "Cadre national pas encore publié")
    a.toucher("Continuer")
    montre(a, "Vérifier avant de créer", "0 pour l'instant")
    a.relais.perdre_reponse(r"POST .*/calendar/calendars$")
    a.toucher("Créer le brouillon")
    a.attendre(lambda: f"annee={SUIVANT}" in a.adresse(), "le brouillon ouvert", 60)
    a.verifie(calendrier(a, SUIVANT, "count(*)") == "1", "Plus d'un calendrier pour l'année.")
    a.verifie(calendrier(a, SUIVANT, "status") == "DRAFT", "Il n'est pas en brouillon.")


@scene("A", "un ajout hors ligne dans un brouillon supprimé ailleurs se dit", PAGE, QUI, ecrit=True, ordre=62)
def ca15(a):
    ouvrir(a, CALENDRIERS, SUIVANT, annee=SUIVANT)
    couper_reseau(a)
    try:
        a.toucher("Ajouter un événement")
        montre(a, "Intitulé")
        a.toucher("Vie de l'école", -1)
        a.taper("Ajout orphelin", champ=0)
        a.toucher("Ajouter", -1)
        a.attendre(lambda: a.session()["attente"] > 0, "l'ajout en attente")
        _supprimer_ailleurs(a)
    finally:
        rendre_reseau(a)
    a.aller(CALENDRIERS)
    montre(a, "son brouillon a été supprimé", "Ajout orphelin", delai=90)
    a.verifie(a.session()["attente"] == 0, "La file n'est pas vide.")
    a.toucher("Écarter")
    a.ne_voit_plus("Ajout orphelin")


def _source(a):
    return [l.split("|") for l in a.base(
        "select title, nature, start_date, end_date, scope from school_calendar_events where deleted_at is null and calendar_id = "
        f"'{calendrier(a, ANNEE)}' order by title, start_date").splitlines()]


@scene("A", "dupliquer : 364 jours, à vérifier, une seule fois", PAGE, QUI, ecrit=True, ordre=63)
def ca8(a):
    _supprimer_ailleurs(a)
    avant = _source(a)
    ouvrir(a, CALENDRIERS, "Astuce")
    a.toucher(f"Dupliquer pour {SUIVANT}")
    montre(a, "décalées de 52 semaines", "6 éléments", "4 fenêtres", f"{ANNEE} reste en vigueur")
    a.relais.perdre_reponse(r"POST .*/calendar/calendars/[^/]+/duplicate$")
    x, y = place(a, "Dupliquer", -1)
    a.toucher_point(x, y)
    a.toucher_point(x, y)
    a.attendre(lambda: f"annee={SUIVANT}" in a.adresse(), "la copie ouverte", 60)
    a.verifie(calendrier(a, SUIVANT, "count(*)") == "1", "Plus d'une copie.")
    copie = [l.split("|") for l in a.base(
        "select title, nature, start_date - 364, end_date - 364, scope, to_verify from school_calendar_events where deleted_at is null and "
        f"calendar_id = '{calendrier(a, SUIVANT)}' order by title, start_date").splitlines()]
    a.verifie([c[:5] for c in copie] == avant and all(c[5] == "t" for c in copie), f"Copie {copie} pour {avant}")
    a.verifie(_source(a) == avant, "La source a changé.")
    a.verifie(internes(a, SUIVANT, si="e.start_date between c.start_date and c.end_date") == "10", "Un élément sort de l'année.")


@scene("A", "dupliquer une seule case, jamais depuis un brouillon", PAGE, QUI, ecrit=True, ordre=64)
def ca9(a):
    refuse(a, api("POST", f"/calendar/calendars/{calendrier(a, SUIVANT)}/duplicate",
                  {"targetId": jeu().ident("ca9"), "natures": ["EXAM"]}), "CALENDAR_SOURCE_NOT_PUBLISHED")
    _supprimer_ailleurs(a)
    ouvrir(a, CALENDRIERS, "Astuce")
    a.toucher(f"Dupliquer pour {SUIVANT}")
    a.toucher("Événements de l'école")
    a.toucher("Dupliquer", -1)
    a.attendre(lambda: f"annee={SUIVANT}" in a.adresse(), "la copie ouverte", 60)
    a.verifie(internes(a, SUIVANT, quoi="string_agg(distinct e.nature, ',')") == "ASSESSMENT", "D'autres natures sont passées.")


@scene("A", "un événement du premier jour reste dans l'année copiée", PAGE, QUI, ecrit=True, ordre=65)
def ca16(a):
    _supprimer_ailleurs(a)
    rendu = envoyer(calendrier(a, ANNEE), "premier-jour", "SCHOOL_LIFE", "Accueil des nouveaux", "2026-09-07")
    a.verifie(rendu["outcome"] == "APPLIED", str(rendu))
    code, corps = api("POST", f"/calendar/calendars/{calendrier(a, ANNEE)}/duplicate",
                      {"targetId": jeu().ident("ca16"), "natures": ["SCHOOL_LIFE"]})
    a.verifie(code in (200, 201), f"{code} {corps}")
    a.verifie(internes(a, SUIVANT, quoi="e.start_date || ' ' || c.start_date", si="e.title = 'Accueil des nouveaux'") == "2027-09-06 2027-09-06",
              "Le premier jour n'a pas suivi.")
    ouvrir(a, CALENDRIERS, f"Calendrier {SUIVANT}", annee=SUIVANT, vue="list")
    a.format((1440, 2600))
    montre(a, "Accueil des nouveaux")


def _entrer(a):
    """Après un saut de date, la session a pu expirer : l'application est déjà à la connexion."""
    a.aller("/home")
    time.sleep(2)
    if a.adresse().split("?")[0] != "/login":
        a.deconnexion()
    a.ecole = None
    a.connexion(QUI)


@scene("A", "la relève : une seule année en vigueur", PAGE, QUI, ecrit=True, ordre=95)
def ca12(a):
    if not calendrier(a, SUIVANT):
        api("POST", "/calendar/calendars", {"id": jeu().ident("ca12"), "yearLabel": SUIVANT})
    if calendrier(a, SUIVANT, "status") == "DRAFT":
        jeu().en_plateforme(lambda p: jeu().poser_cadre(p, SUIVANT, -364))
        code, corps = api("POST", f"/calendar/calendars/{calendrier(a, SUIVANT)}/publish", {"revision": int(calendrier(a, SUIVANT, "revision"))})
        a.verifie(code == 200, f"{code} {corps}")
    try:
        a_l_heure(date(2027, 9, 6), "08:00")
        _entrer(a)
        ouvrir(a, CALENDRIERS, TITRE)
        montre(a, "En vigueur", re.compile(r"Semaine 1 sur 4\d"))
        a.toucher("Afficher")
        montre(a, ANNEE)
        a.verifie(sum(t == "En vigueur" for t in lit(a)) == 1, "Deux années en vigueur.")
    finally:
        a_l_heure(AUJOURDHUI, "09:30")
        _entrer(a)
