"""Le calendrier d'une année (AN1 à AN23). Les nombres attendus se recomptent
dans la base ; les écritures se suivent et rendent à la fin les dix événements
de 2026-2027 et le brouillon 2027-2028, à vérifier sept fois, sans cadre."""
import re
import time
from datetime import date, timedelta

from scenarios.agenda.gestes import (couper_reseau, rendre_reseau, AUJOURDHUI, CALENDRIERS, api, attend_base, cache, calendrier, envoyer, exact, internes, jeu,
                                     lisse, lit, montre, ouvrir, place, refuse, scene, tout_parti, tuile)

PAGE, QUI = "agenda-annee", "direction"
ANNEE, SUIVANT, ARCHIVE = "2026-2027", "2027-2028", "2025-2026"
HAUT = (1440, 3600)  # une liste entière tient à l'écran
NATIONAUX = ("national_calendar_items i join national_calendar_frameworks f on f.id = i.framework_id where f.year_label = '{}' "
             "and not (i.nature = 'PERIOD' and i.sub_period_order is null)")
MOIS = ("Janvier", "Février", "Mars", "Avril", "Mai", "Juin", "Juillet", "Août", "Septembre", "Octobre", "Novembre", "Décembre")


# ── Écran ──
def _ouvrir(a, annee=ANNEE, format="poste", **question):
    ouvrir(a, CALENDRIERS, f"Calendrier {annee}", format=format, annee=annee, **question)


def _touche(a, texte, n=0):
    """Touche un texte à plat : « l'école » vaut « l’école »."""
    a.toucher_point(*place(a, texte, n))
    time.sleep(0.4)


def _parametre(a, *morceaux):
    a.attendre(lambda: all(m in a.adresse() for m in morceaux), f"l'adresse avec {morceaux}")


def _compte(a, puce):
    """Le nombre qui suit une puce de la légende, sur sa ligne."""
    montre(a, puce)
    lignes = a.lignes()
    for x, y, w, h, t in lignes:
        if lisse(t).strip() == puce:
            droite = sorted((l[0], lisse(l[4]).strip()) for l in lignes if l[0] >= x + w and abs(l[1] + l[3] / 2 - y - h / 2) < 10)
            if droite and droite[0][1].isdigit():
                return droite[0][1]
    a.verifie(False, f"La puce « {puce} » n'a pas de nombre.")


def _dater(a, champ, jour):
    """« Du » ou « Au (inclus) » : la date se tape dans le sélecteur."""
    motif = re.compile(rf"^{re.escape(champ)}( ?\*)?$")
    montre(a, motif)
    x, y, w, h, _ = [l for l in a.lignes() if motif.match(lisse(l[4]).strip())][-1]
    a.toucher_point(x + 30, y + h // 2 + 36)
    a.voit("OK")
    a.taper(jour.strftime("%d/%m/%Y"))
    a.toucher("OK", -1)
    a.ne_voit_plus("OK")


def _saisir(a, jour, nature, titre, fin=None, cible=None, note=None):
    """La fenêtre d'ajout ouverte depuis un jour choisi, puis remplie."""
    _ouvrir(a, mois=f"{jour:%Y-%m}", jour=str(jour))
    _touche(a, f"Ajouter le {jour.day}")
    montre(a, "Ajouter un événement", "Intitulé")
    _touche(a, nature, -1)
    a.taper(titre, champ=0)
    if fin:
        _dater(a, "Au (inclus)", fin)
    if cible:
        _touche(a, "Toute l'école", -1)
        _touche(a, cible, -1)
    if note:
        a.taper(note, champ=1)


def _detail(a, titre, **question):
    """Le détail d'un élément, ouvert depuis la liste."""
    _ouvrir(a, vue="list", **question)
    a.format(HAUT)
    _touche(a, titre)
    montre(a, "Concerne", "Source")


# ── Base ──
def _nationaux(a, annee=ANNEE, quoi="count(*)", si="true"):
    return a.base(f"select {quoi} from {NATIONAUX.format(annee)} and {si}")


def _evenement(a, annee, titre, quoi="count(*)"):
    return internes(a, annee, quoi=quoi, si="e.title = '" + titre.replace("'", "''") + "'")


def _modifier_ailleurs(a, annee, titre, **change):
    """Le second poste réécrit un événement ; rend le résultat de sa ligne."""
    ident, nature, debut, fin, portee = _evenement(
        a, annee, titre, "e.id || '|' || e.nature || '|' || e.start_date || '|' || e.end_date || '|' || e.scope").split("|")
    plus = {"id": ident, "scope": portee, **change}
    return envoyer(calendrier(a, annee), "", nature, titre, debut, fin, **plus)


def _effacer_ailleurs(a, annee, *titres):
    for titre in titres:
        if _evenement(a, annee, titre) != "0":
            _modifier_ailleurs(a, annee, titre, deleted=True)


def _refaire_brouillon(a):
    """Rend le brouillon du jeu : dix événements repris, dont sept à vérifier."""
    ici = calendrier(a, SUIVANT)
    if ici:
        api("DELETE", f"/calendar/calendars/{ici}?revision={calendrier(a, SUIVANT, 'revision')}")
    code, corps = api("POST", f"/calendar/calendars/{calendrier(a, ANNEE)}/duplicate",
                      {"targetId": jeu().ident(f"annee/{time.time()}"), "natures": ["ASSESSMENT", "EXAM", "SCHOOL_LIFE"]})
    a.verifie(code in (200, 201), f"Copie du brouillon : {code} {corps}")
    time.sleep(1.1)  # le geste doit être plus récent que la copie
    for titre in jeu().VERIFIES:
        _modifier_ailleurs(a, SUIVANT, titre)
    vu = internes(a, SUIVANT, "count(*) filter (where e.to_verify) || '|' || count(*)")
    a.verifie(vu == "7|10", f"Brouillon refait : {vu}")


# ── Lectures ──
@scene("A", "bandeau et tuiles, égaux à la base", PAGE, QUI, ordre=40)
def an1(a):
    _ouvrir(a)
    debut, fin = (date.fromisoformat(calendrier(a, ANNEE, c)) if calendrier(a, ANNEE, c) else d
                  for c, d in (("start_date", jeu().RENTREE), ("end_date", jeu().FIN)))
    lundi = debut - timedelta(debut.weekday())
    semaine, total = (AUJOURDHUI - lundi).days // 7 + 1, ((fin - timedelta(fin.weekday())) - lundi).days // 7 + 1
    montre(a, f"Semaine {semaine} / {total}", f"{round(100 * semaine / total)} %", f"{total} semaines", "En vigueur",
           "Cadre national intégré", "Publié le 24 août 2026 par")
    for titre, attendu in (("Cadre national", _nationaux(a)), ("Internes", internes(a, ANNEE))):
        a.verifie(attendu in tuile(a, titre), f"{titre} : {tuile(a, titre)} au lieu de {attendu}")
    a.verifie((_nationaux(a), internes(a, ANNEE)) == ("21", "10"), "Le jeu n'a plus 21 et 10 éléments.")
    a.verifie(any("Examens du 1er semestre" in t for t in tuile(a, "Période")), f"Période : {tuile(a, 'Période')}")


PUCES = {"PERIOD": "Périodes", "ASSESSMENT": "Interrogations", "EXAM": "Examens", "BREAK": "Congés", "PUBLIC_HOLIDAY": "Fériés",
         "SCHOOL_LIFE": "Vie de l'école"}


@scene("A", "la légende compte et filtre les trois vues", PAGE, QUI, ordre=41)
def an2(a):
    _ouvrir(a)
    for nature, puce in PUCES.items():
        attendu = int(_nationaux(a, si=f"i.nature = '{nature}'")) + int(internes(a, ANNEE, si=f"e.nature = '{nature}'"))
        a.verifie(_compte(a, puce) == str(attendu), f"{puce} : {_compte(a, puce)} au lieu de {attendu}")
    montre(a, "Noël")
    _touche(a, "Fériés")
    _parametre(a, "masquees=PUBLIC_HOLIDAY")
    a.attendre(lambda: "Noël" not in lit(a), "Noël éteint dans le mois et sa colonne")
    a.toucher("Liste")
    a.format(HAUT)
    montre(a, "Réunion des parents")
    a.verifie(not any(lisse(t) in lit(a) for t in _nationaux(a, quoi="string_agg(i.title, '|')", si="i.nature = 'PUBLIC_HOLIDAY'").split("|")),
              "Un férié reste dans la liste.")
    a.format("poste")
    a.toucher("Mois")  # dans la liste, chaque ligne redit sa nature : la légende ne s'y vise pas
    for puce in PUCES.values():
        if puce != "Fériés":
            _touche(a, puce)
    a.toucher("Liste")
    montre(a, "Aucun élément ne correspond", "Réactivez des catégories dans la légende.")


@scene("A", "source et tuiles-filtres", PAGE, QUI, ordre=42)
def an3(a):
    _ouvrir(a, vue="list")
    a.format(HAUT)
    national = lisse(_nationaux(a, quoi="min(i.title)", si="i.nature = 'BREAK'"))
    _touche(a, "INTERNES")
    _parametre(a, "source=school")
    a.attendre(lambda: national not in lit(a), "les éléments nationaux masqués")
    montre(a, *internes(a, ANNEE, quoi="string_agg(e.title, '|')").split("|"))
    _touche(a, "CADRE NATIONAL")
    _parametre(a, "source=national")
    montre(a, *_nationaux(a, quoi="string_agg(i.title, '|')", si="i.nature <> 'PERIOD'").split("|"))
    cache(a, "Réunion des parents", "Remise des bulletins P1")
    _touche(a, "Tout")
    a.attendre(lambda: "source=" not in a.adresse(), "le retour à Tout")
    montre(a, "Réunion des parents", national)


@scene("A", "un mois chargé : aucune bande n'en couvre une autre", PAGE, "limites", ordre=43)
def an4(a):
    _ouvrir(a, mois="2027-01", source="school")
    a.format((1440, 1500))
    titres = [lisse(t) for t in a.base(
        "select e.title from school_calendar_events e join school_calendars c on c.id = e.calendar_id join schools s on s.id = c.school_id "
        "join app_user u on u.school_id = s.id where u.email like 'limites.%' and e.deleted_at is null and e.start_date = '2027-01-21'").splitlines()]
    a.verifie(len(titres) == 4, f"{len(titres)} éléments le 21 janvier en base")
    montre(a, "Congé du primaire")
    # Le 21 de la grille, pas celui du bandeau ni de la colonne du mois.
    x21, y21 = next((l[0], l[1]) for l in a.lignes() if l[4].strip() == "21" and l[1] > 450 and l[0] < 1130)
    colonne = [l for l in a.lignes() if abs(l[0] - x21) < 170 and y21 < l[1] < y21 + 160]
    vus = [l for l in colonne if any(lisse(l[4])[:12] == t[:12] for t in titres)]
    bas = sorted((l[1], l[1] + l[3]) for l in vus)
    a.verifie(vus and all(haut[1] <= suivant[0] for haut, suivant in zip(bas, bas[1:])), f"Bandes superposées : {vus}")
    reste = len(titres) - len(vus)
    a.verifie(reste == 0 or any(str(reste) in lisse(l[4]) for l in colonne), f"{reste} éléments ne sont pas annoncés : {colonne}")
    # À cheval sur deux mois, puis les bornes de l'année.
    for mois in ("2026-12", "2027-01"):
        _ouvrir(a, mois=mois)
        montre(a, "Vacances de Noël et Nouvel An")
    for mois, nom, cote in (("2026-09", "Septembre 2026", -83), ("2027-07", "Juillet 2027", 83)):
        _ouvrir(a, mois=mois)
        x, y = place(a, nom)
        a.toucher_point(x + cote, y)
        time.sleep(1)
        montre(a, nom)


@scene("A", "un jour libre, un jour à un élément, un jour à plusieurs", PAGE, QUI, ordre=44)
def an5(a):
    avant = internes(a, ANNEE)
    _ouvrir(a, mois="2026-12")
    _touche(a, "20")
    montre(a, "Ajouter un événement", "Intitulé", re.compile(r"1 jour · .*20 déc"))
    a.fermer()
    _touche(a, "30", -1)
    montre(a, "Concerne", "21 → 30 déc. 2026")
    a.fermer()
    _touche(a, "25")
    _parametre(a, "jour=2026-12-25")
    montre(a, "Tout le mois", "Noël")
    a.verifie(not any("Interrogations de la P2" in lisse(l[4]) for l in a.lignes() if l[0] > 1130), "La colonne montre encore tout le mois.")
    a.verifie(internes(a, ANNEE) == avant, "Un geste de lecture a écrit.")


@scene("A", "l'année en onze mois", PAGE, QUI, ordre=45)
def an6(a):
    _ouvrir(a, vue="year")
    a.format((1440, 1600))
    debut, fin = jeu().RENTREE, jeu().FIN
    suite = [divmod(debut.year * 12 + debut.month - 1 + n, 12) for n in range((fin.year - debut.year) * 12 + fin.month - debut.month + 1)]
    a.verifie(len(suite) == 11, f"{len(suite)} mois en base")
    montre(a, *(re.compile(rf"^{MOIS[m]}\s+{an}$") for an, m in suite))
    vues = [t for t in lit(a) if re.fullmatch(r"P\d", t)]
    a.verifie(sorted(set(vues)) == [f"P{n}" for n in range(1, int(_nationaux(a, si="i.nature = 'PERIOD'")) + 1)], f"Pastilles : {vues}")
    x, y = next((l[0], l[1]) for l in a.lignes() if re.fullmatch(r"Mars\s+2027", lisse(l[4])))
    a.toucher_point(x + 12, y + 8)
    _parametre(a, "mois=2027-03")
    a.format("poste")
    montre(a, "Mars 2027", "Congé de mi-semestre")


@scene("A", "la liste : ordre, durée, cible, source", PAGE, QUI, ordre=46)
def an7(a):
    _ouvrir(a, vue="list")
    a.format(HAUT)
    lignes = [l.split("|") for l in a.base(
        "select title, start_date, end_date from (select i.title, i.start_date, i.end_date, i.nature from " + NATIONAUX.format(ANNEE)
        + f" union all select title, start_date, end_date, nature from school_calendar_events where calendar_id = '{calendrier(a, ANNEE)}' "
        "and deleted_at is null) x order by start_date").splitlines()]
    a.verifie(len(lignes) == 31, f"{len(lignes)} lignes en base")
    montre(a, *(t for t, *_ in lignes))
    haut = {lisse(l[4]).strip(): l[1] for l in reversed(a.lignes()) if l[1] > 480}  # sous le bandeau et la barre
    rangs = [(debut, haut.get(lisse(t))) for t, debut, _ in lignes]
    a.verifie(all(y for _, y in rangs), f"Absents de la liste : {[t for t, y in rangs if not y]}")
    for (d1, y1), (d2, y2) in zip(rangs, rangs[1:]):
        a.verifie(d1 == d2 or y1 < y2, f"{d2} passe avant {d1}")
    durees = {(date.fromisoformat(f) - date.fromisoformat(d)).days + 1 for _, d, f in lignes}
    montre(a, *(f"{n} jours" for n in durees if n > 1), "1 jour", "En cours", "Toute l'école", "Cadre national", "Interne")
    a.verifie(sum(t == "En cours" for t in lit(a)) == sum(d <= str(AUJOURDHUI) <= f for _, d, f in lignes), "« En cours » mal posé.")


@scene("A", "au téléphone, l'agenda du jour", PAGE, QUI, ordre=47)
def an8(a):
    _ouvrir(a, format=(360, 1700))
    montre(a, "Agenda", "Dimanche 27 décembre · Aujourd'hui", "Examens du 1er semestre", "Ajouter le 27 décembre")
    x, y = place(a, "Dimanche 27 décembre")
    suivant, precedent = (320, y), (272, y)
    for jour, attendus in (("2026-12-28", ("Lundi 28 décembre",)), ("2026-12-29", ("Mardi 29 décembre",))):
        a.toucher_point(*suivant)
        _parametre(a, f"jour={jour}")
        montre(a, *attendus)
        y = place(a, attendus[0])[1]
        suivant, precedent = (320, y), (272, y)
    a.toucher_point(*precedent)
    _parametre(a, "jour=2026-12-28")
    _ouvrir(a, format=(360, 1700), jour="2027-01-01", mois="2027-01")
    montre(a, *a.base(f"select i.title from {NATIONAUX.format(ANNEE)} and '2027-01-01' between i.start_date and i.end_date").splitlines())
    _ouvrir(a, format=(360, 1700), jour="2027-01-12", mois="2027-01")
    _touche(a, "Ajouter le 12 janvier")
    montre(a, "Ajouter un événement", re.compile(r"1 jour · .*12 janv"))


@scene("A", "un calendrier archivé se consulte seulement", PAGE, QUI, ordre=48)
def an18(a):
    _ouvrir(a, ARCHIVE, vue="list")
    a.format(HAUT)
    montre(a, "Archivé", "Calendrier archivé : consultation seule.", "Imprimer", "Réunion des parents")
    cache(a, "Ajouter", "Publier", "Dupliquer")
    _touche(a, "Réunion des parents")
    montre(a, "Fermer")
    cache(a, "Modifier", "Supprimer")
    avant = internes(a, ARCHIVE)
    rendu = envoyer(calendrier(a, ARCHIVE), "an18", "SCHOOL_LIFE", "Trop tard", calendrier(a, ARCHIVE, "published_at::date + 60"))
    a.verifie(rendu.get("reason") == "CALENDAR_ARCHIVED", f"Refus attendu : {rendu}")
    a.verifie(internes(a, ARCHIVE) == avant, "L'archive a changé.")


@scene("A", "l'aperçu avant impression, brouillon compris", PAGE, QUI, ordre=49)
def an19(a):
    """Le PDF est composé sur l'appareil et ne passe pas par le relais : son texte
    et son format sont tenus par school_calendar_pdf_test.dart."""
    _ouvrir(a)
    a.toucher("Imprimer")
    montre(a, "Imprimer le calendrier", f"Calendrier {ANNEE} · version publiée", "Une page A4 paysage : les onze mois de l'année")
    a.capture("agenda-annee-impression")
    a.verifie(calendrier(a, SUIVANT, "status") == "DRAFT", "2027-2028 n'est plus un brouillon.")
    _ouvrir(a, SUIVANT)
    a.toucher("Imprimer")
    montre(a, "Imprimer le calendrier", f"Calendrier {SUIVANT} · brouillon")
    a.capture("agenda-annee-impression-brouillon")


@scene("A", "une adresse rouvre l'écran, le retour revient à la liste", PAGE, QUI, ordre=50)
def an21(a):
    _ouvrir(a, vue="list", mois="2027-03", masquees="EXAM", source="national")
    a.format(HAUT)
    montre(a, "Congé de mi-semestre")
    examens = _nationaux(a, quoi="string_agg(i.title, '|')", si="i.nature = 'EXAM'").split("|")
    vus = [lisse(l[4]) for l in a.lignes() if l[1] > 480]
    a.verifie(not any(lisse(t) in vus for t in examens), "Un examen masqué par l'adresse s'affiche.")
    a.verifie("Réunion des parents" not in vus, "La source de l'adresse n'est pas reprise.")
    a.format("poste")
    a.toucher("Mois", 0)
    montre(a, "Mars 2027")
    a.ordre("pop")
    a.attendre(lambda: "annee=" not in a.adresse(), "le retour à la liste")
    montre(a, "Calendriers scolaires")


@scene("A", "deux rythmes : un choix, rien n'est compté deux fois", PAGE, "rythmes", base="N", ordre=51)
def an23(a):
    lus = dict(l.split("|") for l in a.base(
        "select i.rhythm, count(*) || ' ' || count(i.sub_period_order) from national_calendar_items i join national_calendar_frameworks f "
        f"on f.id = i.framework_id where f.year_label = '{ANNEE}' and i.nature = 'PERIOD' group by 1").splitlines())
    a.verifie(lus == {"SEMESTER": "6 4", "TRIMESTER": "9 6"}, f"Périodes en base : {lus}")
    _ouvrir(a)
    for choix, rythme, autre in (("Semestres", "SEMESTER", "TRIMESTER"), ("Trimestres", "TRIMESTER", "SEMESTER")):
        _touche(a, choix)
        a.verifie(_compte(a, "Périodes") == lus[rythme].split()[1], f"{choix} : {_compte(a, 'Périodes')} périodes")
        for nature in ("EXAM", "BREAK", "PUBLIC_HOLIDAY", "SCHOOL_LIFE"):
            attendu = int(_nationaux(a, si=f"i.nature = '{nature}' and i.scope <> 'RHYTHM:{autre}'"))
            attendu += int(a.base(f"select count(*) from school_calendar_events where calendar_id = '{calendrier(a, ANNEE)}' "
                                  f"and nature = '{nature}' and deleted_at is null"))
            if attendu:
                a.verifie(_compte(a, PUCES[nature]) == str(attendu), f"{choix}, {PUCES[nature]} : {_compte(a, PUCES[nature])} au lieu de {attendu}")
    _parametre(a, "rythme=TRIMESTER")
    a.toucher("Année")
    a.format((1440, 1600))
    a.attendre(lambda: {t for t in lit(a) if re.fullmatch(r"P\d", t)} == {f"P{n}" for n in range(1, 7)}, "les pastilles P1 à P6")


# ── Écritures ──
AJOUTS = (("Interrogations", "ASSESSMENT", "TNRA interrogation", date(2027, 2, 9), None, "SCHOOL"),
          ("Examens", "EXAM", "TNRA examen", date(2027, 2, 10), "Cycle · Secondaire", "CYCLE:CTEB"),
          ("Congés & vacances", "BREAK", "TNRA congé", date(2027, 2, 11), "Niveau · 7e CTEB", "LEVEL:CTEB/CTEB7"),
          ("Vie de l'école", "SCHOOL_LIFE", "TNRA sortie", date(2027, 2, 12), None, "SCHOOL"))


@scene("A", "ajouter les quatre natures, à chaque cible", PAGE, QUI, ecrit=True, ordre=40)
def an9(a):
    try:
        for puce, nature, titre, jour, cible, portee in AJOUTS:
            fin = jour + timedelta(1) if nature == "SCHOOL_LIFE" else jour
            note = "Apporter un goûter" if nature == "SCHOOL_LIFE" else None
            _saisir(a, jour, puce, titre, fin=fin if fin != jour else None, cible=cible, note=note)
            a.toucher("Ajouter", -1)
            montre(a, "Événement ajouté")
            attend_base(a, lambda: _evenement(a, ANNEE, titre, "e.nature || '|' || e.start_date || '|' || e.end_date || '|' || e.scope || '|' "
                                              "|| coalesce(e.note, '') || '|' || e.author_role"),
                        f"{nature}|{jour}|{fin}|{portee}|{note or ''}|DIRECTOR", titre)
        montre(a, "TNRA sortie")
    finally:
        _effacer_ailleurs(a, ANNEE, *(t for _, _, t, *_ in AJOUTS))


@scene("A", "ce que la saisie refuse, l'API le refuse aussi", PAGE, QUI, ecrit=True, ordre=41)
def an10(a):
    avant, ici = internes(a, ANNEE), calendrier(a, ANNEE)
    _saisir(a, date(2027, 2, 10), "Vie de l'école", "TNRA refus")
    _dater(a, "Au (inclus)", date(2027, 2, 8))
    montre(a, "La date de fin est avant la date de début.")
    a.toucher("Ajouter", -1)
    montre(a, "La date de fin est avant la date de début.")
    _saisir(a, date(2027, 2, 10), "Vie de l'école", " ")
    a.toucher("Ajouter", -1)
    montre(a, "Intitulé")
    for cle, titre, debut, fin, code in (("fin", "Fin avant début", "2027-02-10", "2027-02-08", "CALENDAR_DATES_INVALID"),
                                         ("hors", "Hors de l'année", "2027-08-10", "2027-08-12", "CALENDAR_OUT_OF_YEAR"),
                                         ("vide", " ", "2027-02-10", "2027-02-10", "CALENDAR_EVENT_INVALID")):
        rendu = envoyer(ici, f"an10-{cle}", "SCHOOL_LIFE", titre, debut, fin)
        a.verifie(rendu.get("reason") == code, f"{cle} : {rendu} au lieu de {code}")
    a.verifie(internes(a, ANNEE) == avant, "Un refus a écrit.")


@scene("A", "avertir d'un chevauchement, refuser un examen le jour de Noël", PAGE, QUI, ecrit=True, ordre=42)
def an11(a):
    refus = "Un examen ne peut pas tomber uniquement sur un jour férié national."
    rendu = envoyer(calendrier(a, ANNEE), "an11", "EXAM", "TNRA Noël", "2026-12-25")
    a.verifie(rendu.get("reason") == "CALENDAR_EXAM_ON_HOLIDAY", str(rendu))
    try:
        _ouvrir(a, mois="2026-12", jour="2026-12-25")
        _touche(a, "Ajouter le 25")
        a.taper("TNRA Noël", champ=0)
        _touche(a, "Examens", -1)
        montre(a, refus)
        a.toucher("Ajouter", -1)
        montre(a, refus)
        _dater(a, "Au (inclus)", date(2026, 12, 26))
        a.attendre(lambda: refus not in lit(a), "le refus levé dès qu'un autre jour est pris")
        montre(a, "Pendant « Examens du 1er semestre »", "Chevauche « Noël »")
        a.toucher("Ajouter", -1)
        attend_base(a, lambda: _evenement(a, ANNEE, "TNRA Noël", "e.start_date || ' ' || e.end_date"), "2026-12-25 2026-12-26", "l'examen à cheval")
        _saisir(a, date(2027, 3, 30), "Vie de l'école", "TNRA congé")
        montre(a, "Chevauche « Congé de mi-semestre »")
    finally:
        _effacer_ailleurs(a, ANNEE, "TNRA Noël", "TNRA congé")


@scene("A", "modifier puis supprimer ; un élément national, ni l'un ni l'autre", PAGE, QUI, ecrit=True, ordre=43)
def an12(a):
    rendu = envoyer(calendrier(a, ANNEE), f"an12-{time.time()}", "SCHOOL_LIFE", "TNRA kermesse", "2027-02-20")
    a.verifie(rendu["outcome"] == "APPLIED", str(rendu))
    _detail(a, "TNRA kermesse")
    a.format("poste")
    a.toucher("Modifier", -1)
    montre(a, "Modifier l'événement")
    a.taper("TNRA grande kermesse", champ=0)
    a.toucher("Enregistrer", -1)
    attend_base(a, lambda: _evenement(a, ANNEE, "TNRA grande kermesse"), "1", "la modification")
    a.verifie(_evenement(a, ANNEE, "TNRA kermesse") == "0", "L'ancien intitulé est resté.")
    _detail(a, "TNRA grande kermesse")
    a.toucher("Supprimer", -1)
    montre(a, "Supprimer cet événement ?", f"disparaît du calendrier {ANNEE}")
    a.ne_voit_pas(r"élèves|parents verront")
    a.toucher("Supprimer", -1)
    attend_base(a, lambda: _evenement(a, ANNEE, "TNRA grande kermesse"), "0", "la suppression")
    montre(a, "Événement supprimé")
    _detail(a, "Noël")
    montre(a, "Élément du cadre national : il s'impose à toutes les écoles")
    cache(a, "Modifier", "Supprimer", "Remplacer…")


@scene("A", "« Date vérifiée » : de sept à six partout", PAGE, QUI, ecrit=True, ordre=44)
def an13(a):
    try:
        _ouvrir(a, SUIVANT)
        a.verifie(internes(a, SUIVANT, si="e.to_verify") == "7" and "7" in tuile(a, "À vérifier"), f"Départ : {tuile(a, 'À vérifier')}")
        montre(a, "7 éléments repris de l'année précédente")
        a.toucher("Les passer en revue")
        _parametre(a, "verifier=1")
        a.format(HAUT)
        cache(a, *jeu().VERIFIES)
        _touche(a, "Interrogations de la P2")
        montre(a, "Repris de l'année précédente et décalé de 52 semaines.")
        a.toucher("Date vérifiée", -1)
        attend_base(a, lambda: internes(a, SUIVANT, si="e.to_verify"), "6", "éléments à vérifier")
        a.format("poste")
        a.attendre(lambda: "6" in tuile(a, "À vérifier"), "la tuile à 6")
        montre(a, "6 éléments repris de l'année précédente")
        ouvrir(a, CALENDRIERS, "6 à vérifier")
    finally:
        _refaire_brouillon(a)


@scene("A", "publier attend le cadre et le réseau", PAGE, QUI, ecrit=True, ordre=45)
def an14_attend(a):
    refuse(a, api("POST", f"/calendar/calendars/{calendrier(a, SUIVANT)}/publish", {"revision": int(calendrier(a, SUIVANT, "revision"))}),
           "CALENDAR_FRAMEWORK_MISSING")
    _ouvrir(a, SUIVANT)
    a.toucher("Publier")
    montre(a, f"Publier le calendrier {SUIVANT} ?", f"Le cadre national {SUIVANT} n'est pas encore publié", "7 éléments encore à vérifier")
    a.toucher("Publier", -1)
    time.sleep(1)
    a.fermer()
    couper_reseau(a)
    try:
        montre(a, "Hors ligne.", "La publication attend le réseau.", delai=60)
        a.toucher("Publier")
        time.sleep(1)
        cache(a, f"Publier le calendrier {SUIVANT} ?")
    finally:
        rendre_reseau(a)
    a.verifie(calendrier(a, SUIVANT, "status") == "DRAFT", "Le brouillon est parti.")


@scene("A", "ajouter, modifier, supprimer hors ligne : tout part une fois", PAGE, QUI, ecrit=True, ordre=46)
def an16(a):
    ici = calendrier(a, ANNEE)
    for cle in ("modifié", "supprimé"):
        envoyer(ici, f"an16-{cle}-{time.time()}", "SCHOOL_LIFE", f"TNRA à {cle[:-1]}er", "2027-02-23")
    try:
        _ouvrir(a, mois="2027-02")
        montre(a, "TNRA à modifier", "TNRA à supprimer")
        couper_reseau(a)
        a.toucher("Ajouter un événement")
        _touche(a, "Vie de l'école", -1)
        a.taper("TNRA hors ligne", champ=0)
        a.toucher("Ajouter", -1)
        montre(a, "Événement ajouté")
        a.toucher("TNRA à modifier", -1)
        a.toucher("Modifier", -1)
        a.taper("TNRA modifié", champ=0)
        a.toucher("Enregistrer", -1)
        montre(a, "Événement modifié")
        a.toucher("TNRA à supprimer", -1)
        a.toucher("Supprimer", -1)
        montre(a, "Supprimer cet événement ?")
        a.toucher("Supprimer", -1)
        montre(a, "Événement supprimé")
        a.verifie(a.session()["attente"] > 0, "Rien n'attend de partir.")
        a.verifie(_evenement(a, ANNEE, "TNRA hors ligne") == "0", "L'ajout est parti sans réseau.")
        rendre_reseau(a)
        tout_parti(a)
        vus = {t: _evenement(a, ANNEE, t) for t in ("TNRA hors ligne", "TNRA modifié", "TNRA à modifier", "TNRA à supprimer")}
        a.verifie(vus == {"TNRA hors ligne": "1", "TNRA modifié": "1", "TNRA à modifier": "0", "TNRA à supprimer": "0"}, f"En base : {vus}")
        envois = [corps for methode, chemin, corps, _ in a.relais.vus if methode == "POST" and "sync/calendar/events" in chemin and "TNRA hors ligne" in str(corps)]
        a.verifie(len(envois) <= 1, f"L'ajout est parti {len(envois)} fois.")
    finally:
        rendre_reseau(a)
        _effacer_ailleurs(a, ANNEE, "TNRA hors ligne", "TNRA modifié", "TNRA à modifier", "TNRA à supprimer")


@scene("A", "deux postes, le même événement : la plus récente gagne", PAGE, QUI, ecrit=True, ordre=47)
def an17(a):
    envoyer(calendrier(a, ANNEE), f"an17-{time.time()}", "SCHOOL_LIFE", "TNRA dispute", "2027-02-24")
    ident = _evenement(a, ANNEE, "TNRA dispute", "e.id")

    def titre():
        return a.base(f"select title from school_calendar_events where id = '{ident}'")
    try:
        _ouvrir(a, mois="2027-02")
        montre(a, "TNRA dispute")
        couper_reseau(a)
        a.toucher("TNRA dispute", -1)
        a.toucher("Modifier", -1)
        a.taper("TNRA dispute, ici", champ=0)
        a.toucher("Enregistrer", -1)
        montre(a, "TNRA dispute, ici")
        time.sleep(1.5)
        rendu = envoyer(calendrier(a, ANNEE), "", "SCHOOL_LIFE", "TNRA dispute, ailleurs", "2027-02-24", id=ident)
        a.verifie(rendu["outcome"] == "APPLIED", str(rendu))
        rendre_reseau(a)
        montre(a, "a été modifié sur un autre appareil", delai=90)
        montre(a, "TNRA dispute, ailleurs", delai=90)
        a.verifie(titre() == "TNRA dispute, ailleurs", f"En base : {titre()}")
        a.verifie(a.session()["attente"] == 0, "La file n'est pas vide.")
    finally:
        rendre_reseau(a)
        _effacer_ailleurs(a, ANNEE, "TNRA dispute", "TNRA dispute, ici", "TNRA dispute, ailleurs")


@scene("A", "remplacer un élément national, puis le rétablir", PAGE, QUI, ecrit=True, ordre=48)
def an20(a):
    titre = "Congé de mi-semestre"
    national = _nationaux(a, quoi="i.id", si=f"i.title = '{titre}'")

    def remplacants():
        return internes(a, ANNEE, quoi="coalesce(string_agg(e.title || '|' || e.start_date || '|' || e.nature, ','), '')", si=f"e.replaces_item_id = '{national}'")
    _detail(a, titre)
    montre(a, "Élément du cadre national : il ne se modifie pas, mais votre école peut le remplacer")
    a.format("poste")
    a.toucher("Remplacer…", -1)
    montre(a, "Remplacer un élément national", "Ce remplacement vaut pour votre école seulement.")
    a.taper("Congé déplacé", champ=0)
    a.toucher("Remplacer", -1)
    attend_base(a, remplacants, "Congé déplacé|2027-03-29|BREAK", "le remplacement")
    _ouvrir(a, vue="list")
    a.format(HAUT)
    montre(a, "Congé déplacé")
    cache(a, titre)
    a.verifie(_nationaux(a, si=f"i.title = '{titre}'") == "1", "Le cadre national a changé.")
    _touche(a, "Congé déplacé")
    montre(a, "Remplace l'élément national", titre)
    a.toucher("Rétablir la date nationale", -1)
    montre(a, "Rétablir l'élément national ?")
    a.toucher("Rétablir la date nationale", -1)
    attend_base(a, remplacants, "", "le rétablissement")
    montre(a, titre)


# L'école vide sert aux publications : celles de l'école de référence restent celles du jeu.
@scene("A", "publier pendant qu'un autre poste modifie, puis publier", PAGE, "vide", ecrit=True, ordre=49)
def an15_an14(a):
    def ici(champ="id"):
        return a.base(f"select {champ} from school_calendars where school_id = '{ecole_vide}' and year_label = '{ANNEE}'")
    ecole_vide = a.session()["ecole"]
    code, corps = api("POST", "/calendar/calendars", {"id": jeu().ident("vide/an15"), "yearLabel": ANNEE}, role="vide")
    a.verifie(code in (200, 201), f"Brouillon : {code} {corps}")
    _ouvrir(a)
    a.toucher("Publier")
    montre(a, f"Publier le calendrier {ANNEE} ?", "Les enseignants, les élèves et les parents verront ce calendrier.")
    rendu = envoyer(ici(), "vide/an15", "SCHOOL_LIFE", "TNRA entre-temps", "2027-02-10", role="vide")
    a.verifie(rendu["outcome"] == "APPLIED", str(rendu))
    a.toucher("Publier", -1)
    montre(a, "Le calendrier vient de changer sur un autre poste")
    a.verifie(ici("status") == "DRAFT", "Publié malgré le changement.")
    _touche(a, "Publier")
    a.toucher("Publier", -1)
    montre(a, f"Calendrier {ANNEE} publié", "Prévenir les familles")
    a.verifie(ici("status") == "PUBLISHED", "Rien n'est publié.")
    datees = a.base("select string_agg(p.ordre || '.' || s.ordre || ' ' || s.start_date || ' ' || s.end_date, ',' order by p.ordre, s.ordre) "
                    "from sous_periode s join periode_scolaire p on p.id = s.periode_scolaire_id join academic_years y on y.id = p.academic_year_id "
                    f"where y.school_id = '{ecole_vide}'")
    cadre = _nationaux(a, quoi="string_agg(i.period_order || '.' || i.sub_period_order || ' ' || i.start_date || ' ' || i.end_date, ',' "
                       "order by i.period_order, i.sub_period_order)", si="i.nature = 'PERIOD' and i.rhythm = 'SEMESTER'")
    a.verifie(datees == cadre, f"Périodes de l'année : {datees} au lieu de {cadre}")


@scene("A", "le cadre paraît avec d'autres bornes : signalé, refusé, corrigé, publié", PAGE, "vide", ecrit=True, ordre=50)
def an22(a):
    ecole_vide, fin = a.session()["ecole"], jeu().FIN

    def lire(champ="id", annee=SUIVANT):
        return a.base(f"select {champ} from school_calendars where school_id = '{ecole_vide}' and year_label = '{annee}'")

    def evenements(quoi="count(*)", si="true"):
        return a.base(f"select {quoi} from school_calendar_events where calendar_id = '{lire()}' and deleted_at is null and {si}")

    def publier():
        return api("POST", f"/calendar/calendars/{lire()}/publish", {"revision": int(lire("revision"))}, role="vide")
    code, corps = api("POST", f"/calendar/calendars/{lire(annee=ANNEE)}/duplicate",
                      {"targetId": jeu().ident("vide/an22"), "natures": ["SCHOOL_LIFE"]}, role="vide")
    a.verifie(code in (200, 201), f"Copie : {code} {corps}")
    try:
        rendu = envoyer(lire(), "vide/tardif", "SCHOOL_LIFE", "TNRA tardif", "2028-07-05", role="vide")
        a.verifie(rendu["outcome"] == "APPLIED" and evenements(si="to_verify") == "1", str(rendu))
        # Sans cadre, aucun férié n'est connu : l'examen de Noël passe la saisie.
        rendu = envoyer(lire(), "vide/noel", "EXAM", "TNRA Noël", "2027-12-25", role="vide")
        a.verifie(rendu["outcome"] == "APPLIED", str(rendu))
        jeu().FIN = date(2027, 7, 2)  # le cadre s'arrête une semaine plus tôt : le 30 juin 2028
        jeu().en_plateforme(lambda p: jeu().poser_cadre(p, SUIVANT, -364))
        reponse = publier()
        refuse(a, reponse, "CALENDAR_EVENTS_OUT_OF_YEAR")
        a.verifie(reponse[1]["details"]["eventIds"] == [evenements("id", "title = 'TNRA tardif'")], f"Le refus nomme {reponse[1].get('details')}")
        _ouvrir(a, SUIVANT)
        montre(a, "Cadre national intégré", delai=90)
        a.toucher("Publier")
        montre(a, "1 événement sort de l'année du cadre national", "« TNRA tardif »")
        a.toucher("Publier", -1)
        time.sleep(1)
        a.verifie(lire("status") == "DRAFT", "Publié avec un événement hors de l'année.")
        a.fermer()
        _ouvrir(a, SUIVANT, vue="list")
        a.format(HAUT)
        _touche(a, "TNRA tardif")
        a.format("poste")
        a.toucher("Modifier", -1)
        montre(a, "Hors de l'année scolaire")
        _dater(a, "Du", date(2028, 6, 28))
        _dater(a, "Au (inclus)", date(2028, 6, 28))
        a.toucher("Enregistrer", -1)
        attend_base(a, lambda: evenements("start_date", "title = 'TNRA tardif'"), "2028-06-28", "la correction")
        tout_parti(a)
        reponse = publier()
        refuse(a, reponse, "CALENDAR_EXAM_ON_HOLIDAY")
        a.verifie(reponse[1]["details"]["eventIds"] == [evenements("id", "title = 'TNRA Noël'")], f"Le refus nomme {reponse[1].get('details')}")
        a.toucher("Publier")
        montre(a, "1 examen tombe seulement sur des jours fériés", "« TNRA Noël »")
        a.toucher("Publier", -1)
        time.sleep(1)
        a.verifie(lire("status") == "DRAFT", "Publié avec un examen sur un férié.")
        a.fermer()
        envoyer(lire(), "vide/noel", "EXAM", "TNRA Noël", "2027-12-25", "2027-12-27", role="vide")
        attend_base(a, lambda: evenements("end_date", "title = 'TNRA Noël'"), "2027-12-27", "l'examen déplacé")
        _ouvrir(a, SUIVANT)
        a.toucher("Publier")
        montre(a, f"Publier le calendrier {SUIVANT} ?")
        a.toucher("Publier", -1)
        montre(a, f"Calendrier {SUIVANT} publié")
        a.verifie(lire("status") == "PUBLISHED" and evenements(si="to_verify") == "0", "Publié, mais encore à vérifier.")
    finally:
        # Le cadre est commun à toutes les écoles : les scénarios suivants l'attendent encore.
        jeu().FIN = fin
        jeu().base(f"delete from school_calendars where school_id = '{ecole_vide}' and year_label = '{SUIVANT}'")
        jeu().base(f"delete from national_calendar_frameworks where year_label = '{SUIVANT}'")


@scene("A", "ajouter comme conseiller : ni congé, ni vie de l'école", PAGE, "cp", ecrit=True, ordre=51)
def an9_cp(a):
    try:
        _ouvrir(a, mois="2027-02", jour="2027-02-09")
        cache(a, "Publier", "Dupliquer")
        _touche(a, "Ajouter le 9")
        montre(a, "Intitulé")
        cache(a, "Congés & vacances")
        a.taper("TNRA du conseiller", champ=0)
        a.toucher("Ajouter", -1)
        montre(a, "Événement ajouté")
        cache(a, "Prévenir les familles")  # une interrogation reste interne
        attend_base(a, lambda: _evenement(a, ANNEE, "TNRA du conseiller", "e.nature || ' ' || e.author_role"), "ASSESSMENT ACADEMIC_ADMIN", "l'ajout")
    finally:
        _effacer_ailleurs(a, ANNEE, "TNRA du conseiller")
