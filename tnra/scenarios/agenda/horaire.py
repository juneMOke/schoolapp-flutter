"""Emploi du temps (ET1 à ET30). Chaque attendu se recompte dans la base, se
relit par l'API ou dans le PDF ; les écritures se suivent (70 à 89) : chacune
part d'une classe remise en état par l'API, ou de ce que la précédente laisse."""
import contextlib
import functools
import json
import os
import re
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import date, timedelta
from pathlib import Path

from scenarios.agenda.gestes import (couper_reseau, rendre_reseau, AUJOURDHUI, DEPART, HORAIRE, a_l_heure, api, attend_base, cache, classe, ecole, jeu, lisse,
                                     lit, montre, ouvrir, place, poste, refuse, scene, texte_pdf, tout_parti, tuile)

PAGE, QUI, TITRE = "agenda-emploi-du-temps", "direction", "Emploi du temps"
A7, B7, C7, A8, B8 = "7e CTEB A", "7e CTEB B", "7e CTEB C", "8e CTEB A", "8e CTEB B"
JOURS = {"MON": "Lundi", "TUE": "Mardi", "WED": "Mercredi", "THU": "Jeudi", "FRI": "Vendredi", "SAT": "Samedi"}
HEURES = ("07:30", "08:20", "09:10", "10:20", "11:10", "12:00")
MOIS = ("janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre")
HAUT = (1440, 2300)  # la page entière : rien à faire défiler avant de glisser
LOT = "/sync/schedule/draft-cells"
ENVOI, PUBLIER = r"POST .*/sync/schedule/draft-cells", r"POST .*/publish$"


# ── La base ──
def _en_heure(minutes):
    return f"{int(minutes) // 60:02d}:{int(minutes) % 60:02d}"


def cases(a, nom, statut="PUBLISHED"):
    """{(jour, heure): (cours, enseignant)} de la version publiée, ou du brouillon ouvert."""
    ouvert = "and t.draft_id = h.draft_id" if statut == "DRAFT" else ""
    lues = a.base("select t.day_of_week, t.start_minute, t.subject_label, coalesce(t.teacher_id::text, '') from timetable_cells t join "
                  f"class_timetables h on h.id = t.timetable_id where t.classroom_id = '{classe(nom)}' and t.status = '{statut}' "
                  f"and t.deleted_at is null and t.cours_id is not null {ouvert}")
    return {(j, _en_heure(m)): (c, p) for j, m, c, p in (l.split("|") for l in lues.splitlines())}


def tete(a, nom, champ):
    """Un champ de l'en-tête de la classe, « » s'il n'y en a pas."""
    return a.base(f"select {champ} from class_timetables where classroom_id = '{classe(nom)}'")


def seances(a, nom):
    """Les séances que lisent Mon journal et le portail parent."""
    return sorted(a.base("select day_of_week, start_minute, subject_label, coalesce(teacher_id::text, '') from recurring_session "
                         f"where classroom_id = '{classe(nom)}'").splitlines())


def cours(a, nom):
    """{cours: (id, enseignant, heures)} du programme de la classe."""
    lus = a.base("select b.nom, c.id, coalesce(c.teacher_id::text, ''), coalesce(c.heures_hebdo::text, '') from cours c join ligne_bareme l "
                 f"on l.id = c.ligne_bareme_id join branche b on b.id = l.branche_id where c.classroom_id = '{classe(nom)}'")
    return {n: (i, p, h) for n, i, p, h in (l.split("|") for l in lus.splitlines())}


def pris(a, nom):
    """{(enseignant, jour, heure): (classe, statut)} : où sont les enseignants dans les autres classes."""
    lus = a.base("select t.teacher_id, t.day_of_week, t.start_minute, c.name, t.status from timetable_cells t join class_timetables h on "
                 f"h.id = t.timetable_id join classrooms c on c.id = t.classroom_id where t.school_id = '{ecole()}' and t.deleted_at is null "
                 f"and t.teacher_id is not null and t.classroom_id <> '{classe(nom)}' and (t.status = 'PUBLISHED' or t.draft_id = h.draft_id)")
    return {(p, j, _en_heure(m)): (c, s) for p, j, m, c, s in (l.split("|") for l in lus.splitlines())}


def libres(a, nom, statut="DRAFT"):
    vus = cases(a, nom, statut)
    return [(j, h) for h in HEURES for j in JOURS if (j, h) not in vus]


def possible(a, nom, matiere, voulus):
    """Les créneaux de `voulus` où l'enseignant du cours n'est pas ailleurs."""
    prof, ailleurs = cours(a, nom)[matiere][1], pris(a, nom)
    return [c for c in voulus if (prof, *c) not in ailleurs]


# ── Le second poste ──
@functools.cache
def _creneaux(ici):
    lus = jeu().base(f"select to_char(start_time, 'HH24:MI'), id from time_slot where school_id = '{ici}'")
    return dict(l.split("|") for l in lus.splitlines())


def gestes(a, nom, brouillon, *poses, commence=False, role=QUI):
    """Pose des cours, (jour, heure, cours ou None), depuis un autre poste ; rend chaque résultat."""
    programme = cours(a, nom)

    def geste(**plus):
        return {"draftId": brouillon, "classroomId": classe(nom), "clientUpdatedAt": jeu().maintenant(), **plus}
    lignes = [geste(kind="START")] if commence else []
    lignes += [geste(kind="CELL", day=j, slotId=_creneaux(ecole())[h], coursId=programme[c][0] if c else None) for j, h, c in poses]
    code, corps = api("POST", LOT, {"gestures": lignes}, role)
    a.verifie(code == 200, f"Gestes du second poste : {code} {corps}")
    return corps["results"]


def abandonner(a, nom):
    """Remet la classe à sa version publiée, depuis l'autre poste."""
    brouillon = tete(a, nom, "draft_id")
    if brouillon:
        api("POST", LOT, {"gestures": [{"kind": "ABANDON", "draftId": brouillon, "classroomId": classe(nom),
                                        "clientUpdatedAt": jeu().maintenant()}]})
    a.verifie(not tete(a, nom, "draft_id"), f"Le brouillon de {nom} est resté.")


def brouillon(a, nom, *poses):
    """Un brouillon neuf qui ne porte que `poses` ; rend son id."""
    abandonner(a, nom)
    ici = jeu().ident(f"tnra/{nom}/{time.time()}")
    gestes(a, nom, ici, commence=True)
    vides = [(j, h, None) for j, h in cases(a, nom, "DRAFT") if (j, h) not in {p[:2] for p in poses}]
    rendus = gestes(a, nom, ici, *vides, *poses) if vides or poses else []
    a.verifie(all(r["outcome"] == "APPLIED" for r in rendus), f"Cases refusées : {rendus}")
    return ici


def publier(a, nom, ici):
    return api("POST", f"/schedule/classrooms/{classe(nom)}/timetable/draft/{ici}/publish", {"revision": int(tete(a, nom, "revision"))})


# ── L'écran ──
def _reperes(a):
    """Le centre de chaque jour et le haut de chaque heure, dans la grille."""
    lignes = [(x, y, w, h, lisse(t).strip()) for x, y, w, h, t in a.lignes()]
    jours = {j: next((x + w // 2 for x, y, w, h, t in lignes if t == nom), None) for j, nom in JOURS.items()}
    gauche = (jours["MON"] or 0) - 60
    heures = {heure: max((y for x, y, w, h, t in lignes if x < gauche and t.startswith(heure) and "–" not in t), default=None) for heure in HEURES}
    return lignes, jours, heures


def point(a, jour, heure):
    """Le milieu d'un créneau de la grille."""
    a.attendre(lambda: None not in (_reperes(a)[1][jour], _reperes(a)[2][heure]), f"la case {jour} {heure}")
    _, jours, heures = _reperes(a)
    return jours[jour], heures[heure] + 18


def grille(a):
    """{(jour, heure): cours} tels que l'écran les montre."""
    lignes, jours, heures = _reperes(a)
    vues = {}
    for j, cx in jours.items():
        for heure, y0 in heures.items():
            dedans = sorted((y, t) for x, y, w, h, t in lignes if cx and y0 is not None and abs(x + w // 2 - cx) < 95
                            and y0 - 14 <= y < y0 + 42 and re.search(r"\w{3}", t))
            if dedans:
                vues[(j, heure)] = dedans[0][1]
    return vues


def meme(vue, attendue):
    """Un nom trop long finit en points de suspension."""
    return vue.keys() == attendue.keys() and all(lisse(attendue[k]).startswith(vue[k].rstrip("…. ")) for k in vue)


def montre_grille(a, attendue, quoi):
    vu = [None]

    def pareille():
        vu[0] = grille(a)
        return meme(vu[0], attendue)
    try:
        a.attendre(pareille, quoi)
    except Exception:
        a.verifie(False, f"{quoi} : écran {vu[0]}, attendu {attendue}")


def noms(vues):
    return {k: c for k, (c, _) in vues.items()}


def dans_reserve(a, matiere):
    """Le point où saisir un cours dans la réserve, à gauche de la grille."""
    bord = point(a, "MON", HEURES[0])[0] - 150
    return next((x + w // 2, y + h // 2) for x, y, w, h, t in _reperes(a)[0] if t == lisse(matiere) and x < bord)


def en_classe(a, nom, **question):
    ouvrir(a, HORAIRE, nom, classe=classe(nom), **question)
    a.format(HAUT)
    a.charge()


def choisir(a, jour, heure, matiere=None):
    """Sans glisser : toucher le créneau, puis un cours, ou le libérer."""
    a.toucher_point(*point(a, jour, heure))
    montre(a, f"Créneau {heure}")
    a.toucher(matiere or "Libérer le créneau", -1)
    a.ne_voit_plus("Choisissez le cours à placer")


def attend_cases(a, nom, attendues, quoi):
    attend_base(a, lambda: noms(cases(a, nom, "DRAFT")), attendues, quoi)


def _date(jour):
    return f"{jour.day} {MOIS[jour.month - 1]}"


# ── Consulter ──
@scene("A", "la 7e CTEB A : 30 h sur 30, comme la base", PAGE, QUI, ordre=30)
def et1(a):
    en_classe(a, A7)
    vues, programme = cases(a, A7), cours(a, A7)
    prevues, profs = sum(int(h) for _, _, h in programme.values()), {p for _, p in vues.values()}
    a.verifie((len(vues), prevues, len(profs)) == (30, 30, 8), f"La base donne {len(vues)} séances, {prevues} h, {len(profs)} enseignants")
    montre(a, "30 h placées sur 30 h", "100%", "volume hebdomadaire complet", "aucun enseignant en double", re.compile("Publié le 2 octobre 2026"))
    for titre, attendu in (("Séances", "30"), ("Enseignants", "8"), ("Conflits", "0")):
        a.verifie(attendu in tuile(a, titre), f"{titre} : {tuile(a, titre)}")
    # La semaine de la reprise porte un férié : la suivante montre la semaine type entière.
    a.aller(HORAIRE, classe=classe(A7), semaine="2027-01-18")
    montre_grille(a, noms(vues), "la grille publiée")


@scene("A", "choisir une classe : nombres, états, recherche, mémoire", PAGE, QUI, ordre=31)
def et2(a):
    ouvrir(a, HORAIRE, TITRE)
    a.toucher("Secondaire", 0)
    par_cycle = a.base(f"select count(*) from classrooms where school_id = '{ecole()}'")
    a.verifie(par_cycle == "5", f"{par_cycle} classes en base")
    x, y = place(a, "Secondaire")
    a.verifie("5" in [t for lx, ly, *_, t in a.lignes() if 0 < lx - x < 90 and abs(ly - y) < 16], "Le cycle ne dit pas ses 5 classes.")
    for saisie in ("8", "8E CTEB", "8è"):
        a.taper(saisie, champ=0)
        montre(a, "8e CTEB · Publié", "8e CTEB · Brouillon")
        cache(a, "7e CTEB · ")
    a.toucher(A8, -1)
    a.attendre(lambda: f"classe={classe(A8)}" in a.adresse(), "la 8e CTEB A dans l'adresse")
    ouvrir(a, HORAIRE, "Salle 21")
    a.verifie(f"classe={classe(A8)}" in a.adresse(), f"La dernière classe n'est pas reprise : {a.adresse()}")


@scene("A", "la semaine de la reprise s'ouvre d'elle-même", PAGE, QUI, ordre=32)
def et3(a):
    fermes = [l.split("|") for l in a.base(
        "select i.start_date, i.end_date from national_calendar_items i join national_calendar_frameworks f on f.id = i.framework_id where "
        "f.year_label = '2026-2027' and i.scope = 'SCHOOL' and i.nature in ('EXAM', 'BREAK', 'PUBLIC_HOLIDAY')").splitlines()]
    jour = AUJOURDHUI
    while jour.weekday() == 6 or any(d <= str(jour) <= f for d, f in fermes):
        jour += timedelta(1)
    a.verifie(jour == date(2027, 1, 11), f"La base fait reprendre le {jour}")
    en_classe(a, A7)
    montre(a, "Semaine du 11 au 16 janvier", "Reprise des cours", "Pas de cours aujourd'hui", "Dimanche · reprise lundi 11 janvier")
    a.toucher("Cette semaine", -1)
    montre(a, "Semaine du 21 au 26 décembre")
    a.toucher("Reprise", -1)
    montre(a, "Semaine du 11 au 16 janvier")


@scene("A", "examens, Noël et férié : les cours se barrent", PAGE, QUI, ordre=33)
def et4(a):
    titre = lisse(a.base("select i.title from national_calendar_items i join "
                         "national_calendar_frameworks f on f.id = i.framework_id where f.year_label = '2026-2027' and i.start_date = '2027-01-16'"))
    en_classe(a, A7, semaine="2026-12-21")
    montre(a, "Examens · Examens du 1er semestre", "Jour férié · Noël")
    # Tous les cours restent lisibles, barrés ; le lecteur garde la place de chacun.
    vues = grille(a)
    a.verifie(len(vues) >= 25, f"Les cours suspendus ont disparu : {vues}")
    en_classe(a, A7, semaine="2027-01-11")
    montre(a, f"Jour férié · {titre}", "1 jour cette semaine")
    # Une séance barrée s'ouvre en lecture.
    a.toucher_point(*point(a, "SAT", "08:20"))
    montre(a, f"{A7} · Samedi", "08:20 – 09:10", "Fermer")
    cache(a, "Libérer le créneau")


@scene("A", "un congé d'un seul cycle ne ferme que ses classes", PAGE, "limites", ordre=34)
def et5(a):
    ici = poste("limites")
    a.verifie(a.base(f"select scope from school_calendar_events where school_id = '{ici['ecole']}' and title = 'Congé du primaire'") == "CYCLE:PRIM",
              "Le congé n'est pas celui du seul primaire.")
    for nom, ident in jeu().classes(ici).items():
        ouvrir(a, HORAIRE, nom, classe=ident, semaine="2027-01-11")
        if "primaire" in nom:
            montre(a, "Vacances · Congé du primaire")
        else:
            montre(a, "Semaine du 11 au 16 janvier")
            cache(a, "Congé du primaire")


@scene("B", "un jour de cours : la séance en cours, la suivante, puis plus rien", PAGE, QUI, ordre=30)
def et6(a):
    jour = [k for k in JOURS][AUJOURDHUI.weekday()]
    vues = {h: c for (j, h), (c, _) in cases(a, A7).items() if j == jour}
    fin = {h: _en_heure(int(h[:2]) * 60 + int(h[3:]) + 50) for h in HEURES}
    demain = AUJOURDHUI + timedelta(1)
    try:
        for heure in (DEPART, "10:05", "10:30", "12:55"):
            if heure != DEPART:
                a_l_heure(AUJOURDHUI, heure)
            en_classe(a, A7)
            courant = next((h for h in vues if h <= heure < fin[h]), None)
            suivant = min((h for h in vues if h > heure), default=None)
            if courant:
                montre(a, f"En cours · {courant}")
                a.verifie(lisse(vues[courant]) in tuile(a, f"En cours · {courant}"), f"{heure} : {tuile(a, f'En cours · {courant}')}")
            else:
                montre(a, "Pas de cours en ce moment" if suivant else "Plus de cours aujourd'hui")
                cache(a, "En cours ·")
            montre(a, f"Ensuite : {vues[suivant]} à {suivant}" if suivant else
                   "Dernier cours de la journée" if courant else f"reprise {list(JOURS.values())[demain.weekday()].lower()} {_date(demain)}")
    finally:
        a_l_heure(AUJOURDHUI, DEPART)


@scene("AB", "la vue Jour : six onglets et leurs heures", PAGE, QUI, ordre=35)
def et7(a):
    vues = cases(a, A7)
    en_classe(a, A7, vue="day", jour="TUE", semaine="2027-01-18")
    for court, jour in zip(("Lun.", "Mar.", "Mer.", "Jeu.", "Ven.", "Sam."), JOURS):
        a.toucher(court)
        a.attendre(lambda: f"jour={jour}" in a.adresse(), f"le {JOURS[jour]} dans l'adresse")
        du_jour = {h: c for (j, h), (c, _) in vues.items() if j == jour}
        montre(a, f"{len(du_jour)} h", *du_jour.values())
        if len(du_jour) < len(HEURES):
            montre(a, "Pas de cours")


@scene("A", "la fiche d'une séance, égale aux autres classes en base", PAGE, QUI, ordre=36)
def et8(a):
    vues = cases(a, A7)
    (jour, heure), (matiere, prof) = min(((k, v) for k, v in vues.items() if v[0] == "Mathématiques"), key=lambda kv: (kv[0][1], kv[0][0]))
    en_classe(a, A7, semaine="2027-01-18")
    a.toucher_point(*point(a, jour, heure))
    combien = sum(c == matiere for c, _ in vues.values())
    montre(a, f"{A7} · {JOURS[jour]}", f"{heure} – 08:20", f"{combien} / {cours(a, A7)[matiere][2]} h", "Salle 12", "Kashala enseigne aussi en")
    courts = dict(zip(JOURS, ("Lun.", "Mar.", "Mer.", "Jeu.", "Ven.", "Sam.")))
    montre(a, *[f"{courts[j]} {h}" for (j, h), (c, _) in vues.items() if c == matiere])
    ailleurs = {}
    for (p, *_), (nom, _) in pris(a, A7).items():
        if p == prof:
            ailleurs[nom] = ailleurs.get(nom, 0) + 1
    a.verifie(ailleurs, "La base ne donne aucune autre classe.")
    dits = " ".join(lit(a))
    for nom, heures in ailleurs.items():
        a.verifie(re.search(rf"{nom} · ?{heures} h", dits) or re.search(rf"{nom} +· +{heures} h", dits), f"{nom} · {heures} h absent")


@scene("A", "la répartition : un cours par carte, le filtre et le repérage", PAGE, QUI, ordre=37)
def et9(a):
    en_classe(a, A7, semaine="2027-01-18")
    montre(a, "Répartition hebdomadaire")
    programme, vues = cours(a, A7), [c for c, _ in cases(a, A7).values()]
    bas = place(a, "Répartition hebdomadaire")[1]
    cartes = [lisse(t).strip() for _, y, _, _, t in a.lignes() if y > bas]
    a.verifie(all(lisse(m) in cartes for m in programme), f"Cartes {cartes}")
    for matiere, (_, _, heures) in programme.items():
        a.verifie(f"{vues.count(matiere)}/{heures} h" in cartes, f"{matiere} : {vues.count(matiere)}/{heures} h absent")
    a.capture("agenda-horaire-repartition")
    a.toucher("Langues", -1)
    montre(a, "Tous les domaines")
    a.capture("agenda-horaire-langues")
    a.toucher("Tous les domaines")
    a.toucher("4/4 h", -1)  # à l'appui, la carte de Sciences repère ses séances
    a.capture("agenda-horaire-repere")
    x, y = place(a, "Joël Tshimanga Kalala", -1)
    a.survoler(x, y)
    a.capture("agenda-horaire-enseignant")


@scene("A", "la pièce imprimée porte les mêmes séances", PAGE, QUI, ordre=38)
def et23(a):
    en_classe(a, A7)
    avant = len(a.relais.pdf)
    a.toucher("Imprimer", 0)
    a.attendre(lambda: len(a.relais.pdf) > avant, "le PDF", 90)
    octets = a.relais.pdf[-1][1]
    texte = texte_pdf(octets)
    a.verifie(len(re.findall(rb"/Type\s*/Page\b(?!s)", octets)) in (0, 1), "Plus d'une page.")
    boite = re.search(rb"/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)", octets)
    a.verifie(boite is None or float(boite[1]) > float(boite[2]), "La page n'est pas en paysage.")
    a.verifie(texte.count("\f") <= 1, "Plus d'une page de texte.")
    for attendu in (A7, "Salle 12", "2026-2027", "publiée le 2 octobre 2026", f"{AUJOURDHUI.day} décembre 2026", "Récréation"):
        a.verifie(attendu.casefold() in texte.casefold(), f"« {attendu} » absent de la pièce")
    vues = [c for c, _ in cases(a, A7).values()]
    for matiere in ("Français", "Anglais", "Histoire", "Religion"):  # des noms qui tiennent sur une ligne
        a.verifie(texte.count(matiere) == vues.count(matiere), f"{matiere} : {texte.count(matiere)} pour {vues.count(matiere)} séances")


@scene("A", "sans emploi du temps, et un cycle sans classe", PAGE, QUI, ordre=39)
def et24(a):
    a.verifie(not tete(a, C7, "id") or not (cases(a, C7) or cases(a, C7, "DRAFT")), "La 7e CTEB C a déjà un emploi du temps.")
    en_classe(a, C7)
    programme = cours(a, C7)
    montre(a, f"Pas encore d'emploi du temps pour {C7}", "Créer l'emploi du temps", "Copier d'une autre classe",
           f"{len(programme)} cours au programme · {sum(int(h) for *_, h in programme.values())} h par semaine à placer.")
    cache(a, "Imprimer")
    a.toucher("Primaire")
    montre(a, "Aucune classe")
    # Revenir sans classe dans l'adresse rouvre la dernière vue.
    a.aller("/home")
    a.aller(HORAIRE)
    a.charge()
    montre(a, f"Pas encore d'emploi du temps pour {C7}")


@scene("A", "une école sans créneaux le dit", PAGE, "vide", ordre=40)
def et30(a):
    ici = poste("vide")
    a.verifie(a.base(f"select count(*) from time_slot where school_id = '{ici['ecole']}'") == "0", "L'école a des créneaux.")
    ((nom, ident),) = jeu().classes(ici).items()
    ouvrir(a, HORAIRE, "Aucun créneau défini", classe=ident)
    montre(a, f"Les heures de cours de {nom} ne sont pas encore réglées.")
    cache(a, "Créer l'emploi du temps", "Aucun cours au programme")


@scene("A", "un volume inconnu : ni anneau, ni total", PAGE, "limites", ordre=41)
def et29(a):
    ici = poste("limites")
    sans = a.base("select k.name, k.id from cours c join classrooms k on k.id = c.classroom_id join ligne_bareme l on l.id = c.ligne_bareme_id "
                  f"join branche b on b.id = l.branche_id where k.school_id = '{ici['ecole']}' and b.nom = 'Informatique' and c.heures_hebdo is null")
    nom, ident = sans.splitlines()[0].split("|")
    code, corps = api("GET", "/sync/schedule/programmes", role="limites")
    a.verifie(code == 200 and "\"weeklyHours\": null" in json.dumps(corps), "Le programme du serveur porte tous les volumes.")
    ouvrir(a, HORAIRE, nom, classe=ident)
    montre(a, "Séances")
    cache(a, "placées sur", "%", "non conforme", "volume hebdomadaire complet")


@scene("A", "l'adresse rouvre la même vue, Précédent revient", PAGE, QUI, ordre=42)
def et26(a):
    en_classe(a, B7, vue="day", jour="THU", semaine="2027-01-18")
    montre(a, B7, "Semaine du 18 au 23 janvier")
    jeudi = [c for (j, _), (c, _) in cases(a, B7).items() if j == "THU"]
    montre(a, *jeudi)
    a.toucher("Semaine", 0)
    a.attendre(lambda: "vue=day" not in a.adresse(), "la vue Semaine dans l'adresse")
    ici = a.adresse()
    a.verifie(f"classe={classe(B7)}" in ici and "semaine=2027-01-18" in ici, f"L'adresse a perdu sa classe ou sa semaine : {ici}")
    a.toucher(A7)
    a.attendre(lambda: f"classe={classe(A7)}" in a.adresse(), "la 7e CTEB A dans l'adresse")
    a.verifie("semaine=2027-01-18" in a.adresse(), "Changer de classe a perdu la semaine.")


MOTIF = r"GET .*/sync/schedule/timetable"


@contextlib.contextmanager
def premiere_fois(a, panne, role=QUI):
    """Un appareil neuf où l'emploi du temps n'est jamais arrivé : la panne est
    posée avant la connexion, car le premier tirage part avec elle."""
    choix = Path(os.environ["TNRA_TEMP"]) / "installation"
    avant = choix.read_text() if choix.exists() else None
    try:
        a.installer(f"neuf-{time.time_ns()}")
        a.ecole = None
        panne()
        a.connexion(role)
        yield
    finally:
        a.relais.retablir()
        choix.unlink() if avant is None else choix.write_text(avant)
        a.redemarrer()
        a.ecole = None
        a.connexion(role)


@scene("A", "première ouverture : chargement, réseau, refus, panne, réessai", PAGE, QUI, ordre=49)
def et25(a):
    etats = ((lambda: a.relais.perdre_reponse(MOTIF, fois=500), "Pas de connexion", True),
             (lambda: a.relais.repondre(403, MOTIF, fois=500), "Accès refusé", False),
             (lambda: a.relais.repondre(500, MOTIF, fois=500), "Erreur du serveur", True))
    for panne, titre, reessai in etats:
        with premiere_fois(a, panne):
            a.aller(HORAIRE)
            montre(a, titre, delai=90)
            a.verifie(a.relais.passages(MOTIF), "Le tirage n'est jamais parti.")
            if reessai:
                a.relais.retablir()
                a.toucher("Réessayer")
                montre(a, "Chercher une classe", delai=90)
            else:
                cache(a, "Réessayer", "Créer l'emploi du temps")
    with premiere_fois(a, lambda: a.relais.retenir(MOTIF)):
        a.aller(HORAIRE)
        a.attendre(lambda: a.ordre("skeletons") != "0", "le squelette")
        cache(a, "Aucune classe", "Pas encore d'emploi du temps")
        a.relais.retablir()
        montre(a, "Chercher une classe", delai=90)


# ── Construire ──
@scene("A", "« Modifier » : le brouillon part du publié, qui reste en vigueur", PAGE, QUI, ecrit=True, ordre=70)
def et10(a):
    abandonner(a, A7)
    publiees, version, vues = cases(a, A7), tete(a, A7, "published_version"), seances(a, A7)
    en_cours = a.base(f"select id from academic_years where school_id = '{ecole()}' and is_current")
    sien = f"/schedule/my-timetable?academicYearId={en_cours}"
    code, chez_lui = api("GET", sien, role="enseignant")
    a.verifie(code == 200, f"L'horaire de l'enseignant ne se lit pas : {code}")
    en_classe(a, A7)
    a.toucher("Modifier")
    montre(a, "Brouillon en cours · la version publiée reste en vigueur", "Cours à placer", "30/30 h")
    attend_base(a, lambda: cases(a, A7, "DRAFT"), publiees, "le brouillon, copie du publié")
    tout_parti(a)
    a.verifie((cases(a, A7), tete(a, A7, "published_version"), seances(a, A7)) == (publiees, version, vues), "La version publiée a bougé.")
    a.verifie(api("GET", sien, role="enseignant") == (200, chez_lui), "L'enseignant voit déjà le brouillon.")


@scene("A", "glisser : déplacer, échanger, retirer, reposer", PAGE, QUI, ecrit=True, ordre=71)
def et11(a):
    brouillon(a, A7, *[(j, h, c) for (j, h), (c, _) in cases(a, A7).items()])
    en_classe(a, A7)
    vues = noms(cases(a, A7, "DRAFT"))
    # Déplacer.
    depart, arrivee = next((k, l) for k, c in vues.items() for l in possible(a, A7, c, libres(a, A7)))
    a.glisser(point(a, *depart), point(a, *arrivee))
    vues[arrivee] = vues.pop(depart)
    attend_cases(a, A7, vues, "la séance déplacée")
    # Échanger : d'un seul geste, dans les deux sens sans conflit.
    un, deux = next((k, l) for k in vues for l in vues if vues[k] != vues[l] and possible(a, A7, vues[k], [l]) and possible(a, A7, vues[l], [k]))
    a.glisser(point(a, *un), point(a, *deux))
    vues[un], vues[deux] = vues[deux], vues[un]
    attend_cases(a, A7, vues, "les séances échangées")
    # Vers la réserve, puis de la réserve à la grille.
    a.glisser(point(a, *un), place(a, "Cours à placer"))
    matiere = vues.pop(un)
    attend_cases(a, A7, vues, "la séance retirée")
    montre(a, "29/30 h", "reste 1 h")
    a.glisser(dans_reserve(a, matiere), point(a, *un))
    vues[un] = matiere
    attend_cases(a, A7, vues, "le cours reposé")
    montre_grille(a, vues, "la grille du brouillon")
    tout_parti(a)


@scene("A", "« Annuler » : trente pas, un échange d'un coup", PAGE, QUI, ecrit=True, ordre=72)
def et14(a):
    brouillon(a, A7, *[(j, h, c) for (j, h), (c, _) in cases(a, A7).items()])
    en_classe(a, A7)
    vues = noms(cases(a, A7, "DRAFT"))
    etats = [dict(vues)]

    def faire(depart, arrivee):
        a.glisser(point(a, *depart), point(a, *arrivee))
        pris_ici = vues.pop(arrivee, None)
        vues[arrivee] = vues.pop(depart)
        if pris_ici:
            vues[depart] = pris_ici
        montre_grille(a, vues, f"le geste {len(etats)}")
        etats.append(dict(vues))
    # Le 1er geste sortira de la pile ; le 2e est un échange.
    seance, cibles = next((k, l) for k, c in vues.items() if len(l := possible(a, A7, c, libres(a, A7))) >= 2)
    ronde = [seance, *cibles[:2]]
    faire(ronde[0], ronde[1])
    faire(*next((k, l) for k in vues for l in vues if ronde[1] not in (k, l) and vues[k] != vues[l]
                and possible(a, A7, vues[k], [l]) and possible(a, A7, vues[l], [k])))
    for n in range(1, 30):
        faire(ronde[n % 3], ronde[(n + 1) % 3])
    for pas in range(30):
        a.toucher("Annuler", 0)
        montre_grille(a, etats[-2 - pas], f"le retour {pas + 1}")
    a.toucher("Annuler", 0)  # le 31e ne fait rien : le bouton est éteint
    time.sleep(1)
    montre_grille(a, etats[1], "après le 31e")
    attend_cases(a, A7, etats[1], "la base après trente retours")
    tout_parti(a)


@scene("A", "abandonner : le publié reste, et le brouillon ne revient pas", PAGE, QUI, ecrit=True, ordre=73)
def et15(a):
    publiees, vues = cases(a, A7), seances(a, A7)
    brouillon(a, A7)
    en_classe(a, A7)
    a.toucher("Abandonner")
    montre(a, "Abandonner le brouillon ?", f"Les modifications de {A7} seront perdues. La version publiée reste en vigueur.")
    a.toucher("Abandonner", -1)
    montre(a, "Modifier")
    attend_base(a, lambda: tete(a, A7, "draft_id"), "", "le brouillon fermé")
    a.verifie((cases(a, A7), seances(a, A7)) == (publiees, vues), "La version publiée a bougé.")

    # Jamais publié, et la réponse du « commencer » perdue : l'abandon part quand même, une fois.
    abandonner(a, C7)
    en_classe(a, C7)
    rang = a.relais.rang()
    a.relais.perdre_reponse(ENVOI)
    a.toucher("Créer l'emploi du temps")
    a.attendre(lambda: any("perdu" in str(p[2]) for p in a.relais.passages(ENVOI, rang)), "la réponse perdue")
    a.toucher("Abandonner")
    montre(a, f"L'emploi du temps de {C7} sera supprimé.")
    a.toucher("Abandonner", -1)
    montre(a, "Créer l'emploi du temps")
    attend_base(a, lambda: tete(a, C7, "draft_id"), "", "le brouillon fermé malgré la réponse perdue", 120)
    tout_parti(a, 120)
    en_classe(a, C7)
    montre(a, "Créer l'emploi du temps")
    cache(a, "Cours à placer")
    ouverts = a.base(f"select count(*) from timetable_drafts d join class_timetables h on h.id = d.timetable_id where h.classroom_id = '{classe(C7)}' "
                     "and d.status = 'OPEN'")
    a.verifie(ouverts == "0", f"{ouverts} brouillon ouvert en base")


@scene("A", "sans glisser : toucher, choisir, libérer", PAGE, QUI, ecrit=True, ordre=74)
def et12(a):
    abandonner(a, C7)
    en_classe(a, C7)
    a.toucher("Créer l'emploi du temps")
    montre(a, "Cours à placer")
    tous = [(j, h) for h in HEURES for j in JOURS]
    premier = possible(a, C7, "Français", tous)[0]
    choisir(a, *premier, "Français")
    attend_cases(a, C7, {premier: "Français"}, "le cours posé")
    autre = next(m for m in ("Anglais", "Histoire", "Sciences", "Religion") if possible(a, C7, m, [premier]))
    choisir(a, *premier, autre)
    attend_cases(a, C7, {premier: autre}, "le cours changé")
    choisir(a, *premier)
    attend_cases(a, C7, {}, "le créneau libéré")
    # Un brouillon vide ne se publie pas, et ne se dit pas « sans conflit ».
    tout_parti(a)
    a.toucher("Publier", -1)
    montre(a, "Placez au moins une séance avant de publier.")
    cache(a, "Aucun conflit professeur")
    refuse(a, publier(a, C7, tete(a, C7, "draft_id")), "TIMETABLE_EMPTY")


@scene("A", "un enseignant déjà pris : dépôt refusé, publication refusée", PAGE, QUI, ecrit=True, ordre=75)
def et13(a):
    prof = cours(a, C7)["Technologie"][1]
    jour, heure, ou = next((j, h, c) for (p, j, h), (c, s) in pris(a, C7).items() if p == prof and s == "PUBLISHED")
    ici, version = brouillon(a, C7), tete(a, C7, "published_version")
    en_classe(a, C7)
    a.glisser(dans_reserve(a, "Technologie"), point(a, jour, heure))
    montre(a, f"Kalala a déjà cours en {ou} à ce créneau")
    a.verifie(cases(a, C7, "DRAFT") == {}, "Le dépôt refusé s'est écrit.")
    a.toucher_point(*point(a, jour, heure))
    montre(a, f"Créneau {heure}", f"Kalala a déjà cours en {ou}", "Conflit")
    a.toucher("Technologie", -1)
    time.sleep(1)
    a.verifie(cases(a, C7, "DRAFT") == {}, "Le cours barré s'est posé.")
    # Le brouillon accepte la case venue d'ailleurs ; c'est la publication qui refuse.
    (rendu,) = gestes(a, C7, ici, (jour, heure, "Technologie"))
    a.verifie(rendu["outcome"] == "APPLIED", str(rendu))
    refuse(a, publier(a, C7, ici), "TIMETABLE_CONFLICT")
    a.verifie(tete(a, C7, "published_version") == version, "La version publiée a changé.")
    en_classe(a, C7)
    _raison(a, jour, heure, f"Conflit avec {ou}")
    montre(a, "à résoudre avant de publier")
    a.toucher("Publier", -1)
    montre(a, "1 conflit professeur à résoudre avant de publier")


def _raison(a, jour, heure, texte):
    """La raison d'une case rouge du brouillon se lit en la touchant."""
    a.toucher_point(*point(a, jour, heure))
    montre(a, f"Créneau {heure}", texte)
    a.fermer()
    a.ne_voit_plus("Choisissez le cours à placer")


def _nombre(a, sous):
    """Le nombre écrit au-dessus de ce libellé, dans l'aperçu de la copie."""
    x, y = place(a, sous, -1)
    return int(min((y - ly, t) for lx, ly, w, _, t in a.lignes() if re.fullmatch(r"\d+", t.strip()) and abs(lx + w // 2 - x) < 60 and 0 < y - ly < 60)[1])


@scene("A", "copier : l'aperçu dit exactement ce qui est copié", PAGE, QUI, ecrit=True, ordre=76)
def et16(a):
    matiere = "Français"
    pose = possible(a, C7, matiere, [(j, h) for h in HEURES for j in JOURS])[0]
    brouillon(a, C7, (*pose, matiere))
    ailleurs, programme = pris(a, C7), cours(a, C7)
    source = noms(cases(a, A7))
    attendues = {k: c for k, c in source.items() if c in programme and (programme[c][1], *k) not in ailleurs}
    en_classe(a, C7)
    a.toucher("Copier…")
    montre(a, f"Vers {C7}", "Copier un emploi du temps")
    a.toucher(A7, -1)
    vus = (_nombre(a, "séances reprises"), _nombre(a, "conflits professeur"), _nombre(a, "sans cours équivalent"))
    a.verifie(vus == (len(attendues), len(source) - len(attendues), 0), f"Aperçu {vus}, base {len(attendues)} sur {len(source)}")
    a.toucher("Copier en brouillon")
    montre(a, "Remplacer le brouillon ?", f"Le brouillon de {C7} (1 séances) sera remplacé par la copie.")
    a.verifie(noms(cases(a, C7, "DRAFT")) == {pose: matiere}, "La copie n'a pas attendu la confirmation.")
    a.toucher("Remplacer", -1)
    attend_cases(a, C7, attendues, "la copie")
    a.verifie(noms(cases(a, A7)) == source, "La source a changé.")

    # Le défaut de la revue : changer de classe aussitôt n'écrit rien dans l'autre.
    abandonner(a, A7)
    abandonner(a, B7)
    en_classe(a, A7)
    a.toucher("Copier…")
    a.toucher("Copier en brouillon")
    a.toucher(B7, 0)
    montre(a, "Salle 14")
    tout_parti(a)
    a.verifie(not tete(a, B7, "draft_id"), f"La copie de {A7} a ouvert un brouillon en {B7}.")
    abandonner(a, A7)


@scene("A", "un conflit avec le brouillon d'une autre classe se dit", PAGE, QUI, ecrit=True, ordre=77)
def et28(a):
    prof = cours(a, C7)["Mathématiques"][1]
    jour, heure = next((j, h) for (p, j, h), (c, s) in pris(a, C7).items() if p == prof and c == B8 and s == "DRAFT")
    ici = brouillon(a, C7, (jour, heure, "Mathématiques"))
    en_classe(a, C7)
    _raison(a, jour, heure, f"Conflit avec le brouillon de {B8}")
    reponse = publier(a, C7, ici)
    refuse(a, reponse, "TIMETABLE_CONFLICT")
    conflits = reponse[1]["details"]["conflicts"]
    a.verifie([(c["otherStatus"], c["otherClassroomLabel"]) for c in conflits] == [("DRAFT", B8)], str(conflits))


@scene("A", "hors ligne : placer, échanger, libérer ; au retour tout part, puis publier", PAGE, QUI, ecrit=True, ordre=78)
def et19(a):
    tous = [(j, h) for h in HEURES for j in JOURS]
    ici = brouillon(a, C7)
    version = int(tete(a, C7, "published_version") or 0)
    # Deux cours qui s'échangent sans conflit, et un troisième : au choix de ce que les autres classes laissent libre.
    libre = {m: possible(a, C7, m, tous) for m in cours(a, C7)}
    x, y, un, deux = next((x, y, k, l) for x in libre for y in libre if x < y for k in libre[x] for l in libre[y]
                          if k != l and l in libre[x] and k in libre[y])
    z, trois = next((m, k) for m in libre for k in libre[m] if m not in (x, y) and k not in (un, deux))
    en_classe(a, C7)
    couper_reseau(a)
    try:
        montre(a, "Hors ligne. Vos modifications restent sur cet appareil", delai=90)
        choisir(a, *un, x)
        choisir(a, *deux, y)
        choisir(a, *trois, z)
        a.glisser(point(a, *un), point(a, *deux))
        choisir(a, *trois)
        montre_grille(a, {un: y, deux: x}, "la grille hors ligne")
        a.toucher("Publier", -1)
        montre(a, "Hors ligne : la publication attend le retour du réseau.")
        a.verifie(cases(a, C7, "DRAFT") == {}, "Quelque chose est parti hors ligne.")
        a.toucher("Annuler", -1)
        a.verifie(a.session()["attente"] > 0, "Rien n'attend de partir.")
        deja = len(a.relais.appels(ENVOI))
    finally:
        rendre_reseau(a)
    attend_base(a, lambda: noms(cases(a, C7, "DRAFT")), {un: y, deux: x}, "les gestes arrivés", 120)
    tout_parti(a, 90)
    partis = [(g.get("day"), g.get("slotId"), g["clientUpdatedAt"]) for *_, corps, issue in a.relais.appels(ENVOI, deja) if issue == 200
              for g in json.loads(corps)["gestures"]]
    a.verifie(partis and len(partis) == len(set(partis)), f"Un geste est parti deux fois : {partis}")
    # Le défaut de la revue : « Publier » se débloque dès que l'envoi est fini, sans autre geste.
    a.toucher("Publier", -1)
    montre(a, "Aucun conflit professeur")
    a.attendre(lambda: not any("attendent d'être envoyées" in t for t in lit(a)), "« Publier » libéré")
    a.toucher("Publier", -1)
    attend_base(a, lambda: tete(a, C7, "published_version"), str(version + 1), "la publication")
    a.verifie(noms(cases(a, C7)) == {un: y, deux: x} and tete(a, C7, "draft_id") == "", f"Publié : {cases(a, C7)}, {ici}")
    a.verifie(len(seances(a, C7)) == 2, "Mon journal n'a pas les deux séances.")
    montre(a, "Modifier")
    a.attendre(lambda: not any("Brouillon" in t for t in lit(a)), "le bandeau passé à « Publié »")


@scene("A", "publié par un autre poste : on l'apprend, on reprend ses gestes", PAGE, QUI, ecrit=True, ordre=79)
def et20(a):
    publiees = noms(cases(a, C7))
    a.verifie(publiees, "La 7e CTEB C devrait être publiée par le scénario précédent.")
    ici = brouillon(a, C7, *[(*k, c) for k, c in publiees.items()])
    en_classe(a, C7)
    pose = next(k for k in possible(a, C7, "Religion", [(j, h) for h in HEURES for j in JOURS]) if k not in publiees)
    couper_reseau(a)
    try:
        montre(a, "Hors ligne. Vos modifications restent sur cet appareil", delai=90)
        choisir(a, *pose, "Religion")
        code, corps = publier(a, C7, ici)
        a.verifie(code == 200, f"{code} {corps}")
    finally:
        rendre_reseau(a)
    montre(a, "1 modification faite hors ligne n'a pas été reprise", delai=120)
    a.verifie(noms(cases(a, C7)) == publiees and not tete(a, C7, "draft_id"), "Le geste s'est rattaché tout seul.")
    a.toucher("Reprendre dans un nouveau brouillon")
    attend_cases(a, C7, {**publiees, pose: "Religion"}, "le geste repris")
    a.ne_voit_plus("n'a pas été reprise")
    a.verifie(tete(a, C7, "draft_id") != ici, "L'ancien brouillon a été rouvert.")
    tout_parti(a)
    abandonner(a, C7)


@scene("A", "publier la 8e CTEB B : 18 séances, sans rien annoncer d'envoyé", PAGE, QUI, ecrit=True, ordre=80)
def et17_et18(a):
    vues, programme = cases(a, B8, "DRAFT"), cours(a, B8)
    profs = {p for _, p in vues.values()}
    ecarts = {m: (sum(c == m for c, _ in vues.values()), int(h)) for m, (_, _, h) in programme.items()}
    ecarts = {m: v for m, v in ecarts.items() if v[0] != v[1]}
    a.verifie((len(vues), len(profs), len(ecarts)) == (18, 7, 10), f"La base donne {len(vues)}, {len(profs)}, {len(ecarts)}")
    messages = a.base(f"select count(*) from announcement where school_id = '{ecole()}'")
    version = int(tete(a, B8, "published_version"))
    en_classe(a, B8)
    a.toucher("Publier", -1)
    montre(a, "18 séances par semaine", "7 professeurs verront", "10 cours aux volumes non conformes", "publication possible",
           *[f"{m} : {p} h placées / {h} h prévues" for m, (p, h) in ecarts.items()])
    a.toucher("Publier", -1)
    attend_base(a, lambda: tete(a, B8, "published_version"), str(version + 1), "la publication")
    montre(a, "Emploi du temps publié", re.compile("Publié aujourd'hui à"))
    cache(a, "notifié", "envoyé aux")
    a.verifie(cases(a, B8) == vues, "Le publié n'est pas le brouillon.")
    lues = {(j, _en_heure(m)): (c, p) for j, m, c, p in (l.split("|") for l in seances(a, B8))}
    a.verifie(lues == vues, "Les séances de Mon journal ne sont pas celles publiées.")
    a.verifie(tete(a, B8, "published_at::date") == str(AUJOURDHUI) and "Moke" in tete(a, B8, "published_by_name"), "Date ou auteur faux.")
    a.verifie(a.base(f"select count(*) from announcement where school_id = '{ecole()}'") == messages, "Un message est parti.")


@scene("A", "deux classes publient le même enseignant au même instant", PAGE, QUI, ecrit=True, ordre=81)
def et21(a):
    prof = cours(a, C7)["Mathématiques"][1]
    a.verifie(cours(a, B8)["Mathématiques"][1] == prof, "Les deux classes n'ont pas le même enseignant.")
    b8, c7 = noms(cases(a, B8)), noms(cases(a, C7))
    ailleurs = {k[1:] for k in pris(a, C7) if k[0] == prof} | {k[1:] for k in pris(a, B8) if k[0] == prof}
    commun = next((j, h) for h in HEURES for j in JOURS if (j, h) not in b8 and (j, h) not in c7 and (j, h) not in ailleurs)
    # Chaque brouillon gêne déjà l'autre : au plus une publication passe, jamais deux.
    ids = {nom: brouillon(a, nom, *[(*k, c) for k, c in deja.items()], (*commun, "Mathématiques")) for nom, deja in ((B8, b8), (C7, c7))}
    avant = {nom: int(tete(a, nom, "published_version")) for nom in ids}
    corps = {nom: {"revision": int(tete(a, nom, "revision"))} for nom in ids}
    with ThreadPoolExecutor(2) as deux:
        rendus = dict(zip(ids, deux.map(lambda nom: api(
            "POST", f"/schedule/classrooms/{classe(nom)}/timetable/draft/{ids[nom]}/publish", corps[nom]), ids)))
    passees = [nom for nom, (code, _) in rendus.items() if code == 200]
    a.verifie(len(passees) <= 1, f"Les deux ont publié : {rendus}")
    for nom, reponse in rendus.items():
        a.verifie(int(tete(a, nom, "published_version")) == avant[nom] + (nom in passees), f"{nom} : version inattendue")
        if nom not in passees:
            refuse(a, reponse, "TIMETABLE_CONFLICT")
            abandonner(a, nom)
    if not passees:  # les deux brouillons se bloquaient : l'un parti, l'autre passe
        ici = brouillon(a, C7, *[(*k, c) for k, c in c7.items()], (*commun, "Mathématiques"))
        a.verifie(publier(a, C7, ici)[0] == 200, "Resté seul, il devait passer.")
    double = a.base(f"select count(*) from timetable_cells where school_id = '{ecole()}' and status = 'PUBLISHED' and deleted_at is null and "
                    f"teacher_id = '{prof}' and day_of_week = '{commun[0]}' and start_minute = {int(commun[1][:2]) * 60 + int(commun[1][3:])}")
    a.verifie(double == "1", f"{double} séances publiées au même instant")
    en_classe(a, passees[0] if passees else C7, semaine="2027-01-18")
    a.verifie("0" in tuile(a, "Conflits"), f"Conflits : {tuile(a, 'Conflits')}")


@scene("A", "des créneaux mais aucun cours au programme", PAGE, "vide", ecrit=True, ordre=82)
def et24_sans_programme(a):
    """Dans l'école vide : ses créneaux d'abord, puis son programme."""
    qui = poste("vide")
    ((nom, ident),) = jeu().classes(qui).items()
    if a.base(f"select count(*) from time_slot where school_id = '{qui['ecole']}'") == "0":
        jeu().creneaux(qui)
    ouvrir(a, HORAIRE, "Aucun cours au programme", classe=ident)
    montre(a, f"Ajoutez des cours à {nom} avant de construire son emploi du temps.", "Ouvrir le programme")
    cache(a, "Créer l'emploi du temps", "Aucun créneau défini")


@scene("A", "un cours retiré du programme se signale et bloque", PAGE, "temoin", ecrit=True, ordre=83)
def et22(a):
    """Dans l'école témoin : retirer un barème emporte tous les cours de la classe,
    et ne se peut que sans séance publiée ; une classe neuve ne gêne personne."""
    qui = poste("temoin")
    (nom, ident), *_ = jeu().classes(qui).items()
    a.verifie(qui["ecole"] != ecole(), "Le témoin est dans l'école de référence.")
    mat = a.base("select c.id from cours c join ligne_bareme l on l.id = c.ligne_bareme_id join branche b on b.id = l.branche_id "
                 f"where c.classroom_id = '{ident}' and b.nom = 'Religion'")
    ici = jeu().ident(f"et22/{time.time()}")
    creneau, tete_de = _creneaux(qui["ecole"]), f"from class_timetables where classroom_id = '{ident}'"
    libre = a.base(f"select string_agg(day_of_week || start_minute, ',') from timetable_cells where classroom_id = '{ident}' and status = 'PUBLISHED' "
                   "and deleted_at is null and cours_id is not null").split(",")
    jour, heure = next((j, h) for h in HEURES for j in JOURS if f"{j}{int(h[:2]) * 60 + int(h[3:])}" not in libre)

    def geste(**plus):
        return {"draftId": ici, "classroomId": ident, "clientUpdatedAt": jeu().maintenant(), **plus}
    code, corps = api("POST", LOT, {"gestures": [geste(kind="START"), geste(kind="CELL", day=jour, slotId=creneau[heure], coursId=mat)]}, "temoin")
    a.verifie(code == 200 and all(r["outcome"] == "APPLIED" for r in corps["results"]), f"{code} {corps}")
    # Aucun geste de l'application ne retire un cours seul d'une classe déjà publiée : le retrait se joue
    # à la réponse du programme, et le serveur est interrogé sur un cours qu'il ne connaît pas.
    etranger = cours(a, A7)["Religion"][0]
    code, corps = api("POST", LOT, {"gestures": [geste(kind="CELL", day=jour, slotId=creneau[heure], coursId=etranger)]}, "temoin")
    a.verifie(corps["results"][0]["reason"] == "TIMETABLE_OUT_OF_PROGRAMME", f"{code} {corps}")
    code, programme = api("GET", "/sync/schedule/programmes", role="temoin")
    reduit = _sans(programme, mat)
    a.verifie(code == 200 and reduit != programme, "Le programme ne porte pas ce cours.")
    a.relais.repondre(200, r"GET .*/sync/schedule/programmes", fois=50, corps=reduit)
    try:
        a.aller("/home")
        a.aller(HORAIRE, classe=ident)
        montre(a, "Cours à placer", "29/29 h", delai=90)
        _raison(a, jour, heure, "Hors programme")
        a.toucher("Publier", -1)
        montre(a, re.compile(r"séances? hors programme à libérer avant de publier"))
        a.verifie(a.base(f"select published_version {tete_de}") == "1", "Une publication est passée.")
    finally:
        a.relais.retablir()
        api("POST", LOT, {"gestures": [geste(kind="ABANDON")]}, "temoin")


def _sans(noeud, ident):
    """Le même JSON, sans l'objet qui porte ce cours."""
    if isinstance(noeud, list):
        return [_sans(n, ident) for n in noeud if not (isinstance(n, dict) and n.get("coursId") == ident)]
    if isinstance(noeud, dict):
        return {k: _sans(v, ident) for k, v in noeud.items()}
    return noeud


@scene("A", "changer le titulaire d'un cours publié peut créer un conflit", PAGE, QUI, ecrit=True, ordre=84)
def et27(a):
    vues, ailleurs, programme = cases(a, A7), pris(a, A7), cours(a, A7)
    ici = {p for _, p in vues.values()}

    def heurts(matiere, prof):
        return [ailleurs[(prof, *k)][0] for k, (c, _) in vues.items() if c == matiere and (prof, *k) in ailleurs]
    profs = {p for p, *_ in ailleurs}
    matiere, prof = next((m, p) for m in programme for p in sorted(profs - ici) if len(heurts(m, p)) == 1)
    (ou,), ancien = heurts(matiere, prof), programme[matiere][1]
    try:
        code, corps = api("PUT", f"/academics/cours/{programme[matiere][0]}/teacher", {"teacherId": prof})
        a.verifie(code == 200, f"{code} {corps}")
        attend_base(a, lambda: {p for c, p in cases(a, A7).values() if c == matiere}, {prof}, "les cases au nouvel enseignant")
        a.verifie(all(l.endswith(prof) for l in seances(a, A7) if f"|{matiere}|" in l), "Les séances gardent l'ancien enseignant.")
        en_classe(a, A7, semaine="2027-01-18")
        a.attendre(lambda: "1" in tuile(a, "Conflits"), "un conflit au bandeau")
        jour, heure = next(k for k, (c, _) in vues.items() if c == matiere and (prof, *k) in ailleurs)
        # En vue Jour, la raison est écrite : le défaut de la revue.
        a.aller(HORAIRE, classe=classe(A7), semaine="2027-01-18", vue="day", jour=jour)
        montre(a, f"Conflit avec {ou}")
    finally:
        api("PUT", f"/academics/cours/{programme[matiere][0]}/teacher", {"teacherId": ancien})
    a.verifie(cases(a, A7) == vues, "Le titulaire d'avant n'est pas revenu.")
