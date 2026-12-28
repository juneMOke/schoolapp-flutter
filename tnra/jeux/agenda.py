"""Remplit la base du TNRA pour Agenda et Horaires v2, au dimanche 27 décembre 2026, 09:30.

À lancer par ./tnra/horloge/horloge.sh jeu agenda, contre un serveur et un PostgreSQL à date simulée.
TNRA_ETAT=m (défaut) : le cadre national de la maquette, commun à toutes les écoles de la base, et quatre
écoles (référence, cas limites, vide, témoin). TNRA_ETAT=n : le vrai cadre du ministère et une école à deux
rythmes. Tout passe par l'API, l'horloge avançant d'un geste au suivant. Seuls passent en base : le droit de
plateforme (rendu aussitôt), le code des écoles, et les « Vacances d'été », que l'API refuse parce qu'elles
commencent après la fin de l'année. Le script relit tout à la fin et s'arrête au premier écart."""
import functools
import json
import os
import subprocess
import time
import urllib.error
import urllib.request
import uuid
from datetime import date, datetime, timedelta, timezone

API = f"http://127.0.0.1:{os.environ['TNRA_PORT_SERVEUR']}/api/v1"
BASE = os.environ["TNRA_BASE_JEU"]
assert "tnra" in BASE
PASSE = os.environ["TNRA_MOT_DE_PASSE"]
ETAT = os.environ.get("TNRA_ETAT", "m").lower()
DECALAGE = os.path.join(os.environ["TNRA_HORLOGE"], "decalage")
CIBLE = datetime.strptime(os.environ["TNRA_DATE"], "%Y-%m-%d %H:%M")
KIN = timezone(timedelta(hours=1))
ANNEE = "2026-2027"
RENTREE, FIN = date(2026, 9, 7), date(2027, 7, 9)


def courriel(nom):
    return f"{nom}.age@tnra.eteelo.test"


# ── Base, API, horloge ──
def base(requete):
    return subprocess.run(
        ["docker", "exec", os.environ["TNRA_PG_CONTENEUR"], "psql", "-v", "ON_ERROR_STOP=1", "-U",
         os.environ["TNRA_PG_USER"], "-d", BASE, "-Atqc", requete],
        capture_output=True, text=True, check=True).stdout.strip()


def appel(methode, chemin, corps=None, qui=None):
    r = urllib.request.Request(API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json"})
    if qui:
        r.add_header("Authorization", f"Bearer {qui['jeton']}")
    for essai in range(8):
        try:
            with urllib.request.urlopen(r, timeout=120) as rep:
                return json.loads(rep.read() or b"null")
        except urllib.error.HTTPError as e:
            if e.code == 429 and essai < 7:  # quelques connexions par minute seulement
                time.sleep(15)
                continue
            raise SystemExit(f"{methode} {chemin} -> {e.code} {e.read().decode()[:700]}\n{json.dumps(corps)[:500]}")


def regler(jour, heure):
    """Met le serveur et PostgreSQL à cette heure de Kinshasa, et attend qu'ils y soient."""
    h, m = map(int, heure.split(":"))
    cible = datetime(jour.year, jour.month, jour.day, h, m, 2, tzinfo=KIN)
    with open(DECALAGE + ".neuf", "w") as f:
        f.write(str(int(cible.timestamp() - time.time())))
    os.chmod(DECALAGE + ".neuf", 0o644)
    os.replace(DECALAGE + ".neuf", DECALAGE)
    for _ in range(40):
        time.sleep(0.4)
        with urllib.request.urlopen(API.replace("/api/v1", "/actuator/health"), timeout=30) as rep:
            serveur = datetime.strptime(rep.headers["Date"], "%a, %d %b %Y %H:%M:%S %Z").replace(tzinfo=timezone.utc)
        if abs((serveur - cible).total_seconds()) < 20:
            if abs(float(base("select extract(epoch from clock_timestamp())")) - cible.timestamp()) < 25:
                return
    raise SystemExit("L'horloge ne suit pas : serveur ou PostgreSQL lancé sans horloge.so ?")


def maintenant():
    with open(DECALAGE) as f:
        t = datetime.fromtimestamp(time.time() + int(f.read()), timezone.utc)
    return t.isoformat(timespec="milliseconds").replace("+00:00", "Z")


def ident(cle):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"tnra-agenda/{cle}"))


@functools.cache
def session(email, annee):
    s = appel("POST", "/auth/login", {"email": email, "password": PASSE})
    ligne = base(f"select id, school_id from app_user where email = '{email}'").split("|")
    return {"jeton": s["accessToken"], "id": ligne[0], "ecole": ligne[1], "email": email}


def connexion(email):
    """Une session par année simulée : un jeton ne tient qu'un an."""
    return session(email, maintenant()[:4])


# ── Cadre national de la maquette ──
def element(cle, nature, titre, debut, fin=None, portee="SCHOOL", rythme=None, periode=None, sous=None):
    return {"id": ident(f"cadre/{cle}"), "nature": nature, "title": titre, "startDate": debut, "endDate": fin or debut,
            "scope": None if rythme else portee, "rhythm": rythme, "periodOrder": periode, "subPeriodOrder": sous}


FERIES = (("noel", "Noël", "12-25"), ("nouvel-an", "Nouvel An", "01-01"), ("martyrs", "Martyrs de l’indépendance", "01-04"),
          ("kabila", "Héros nationaux — L.-D. Kabila", "01-16"), ("lumumba", "Héros nationaux — P. Lumumba", "01-17"),
          ("kimbangu", "Journée Simon Kimbangu", "04-06"), ("travail", "Fête du Travail", "05-01"),
          ("liberation", "Libération", "05-17"), ("independance", "Indépendance", "06-30"))
SEMESTRES = (("S1", "1er semestre", "2026-09-07", "2026-12-30", 1, None), ("P1", "P1 · 1er semestre", "2026-09-07", "2026-11-06", 1, 1),
             ("P2", "P2 · 1er semestre", "2026-11-09", "2026-12-18", 1, 2), ("S2", "2e semestre", "2027-01-11", "2027-07-02", 2, None),
             ("P3", "P3 · 2e semestre", "2027-01-11", "2027-03-26", 2, 1), ("P4", "P4 · 2e semestre", "2027-04-05", "2027-06-18", 2, 2))
FINALISTES = "HG-COM-4,HG-LP-4,HG-PED-4,HG-SCI-4,HT-ELEC-4"
DATES = (("EXAM", "Examens du 1er semestre", "2026-12-21", "2026-12-30", "SCHOOL"),
         ("EXAM", "TENAFEP — fin d’études primaires", "2027-06-15", "2027-06-16", "CATALOG_LEVEL:P6"),
         ("EXAM", "Examens du 2e semestre", "2027-06-21", "2027-07-02", "SCHOOL"),
         ("EXAM", "Examen d’État — session ordinaire", "2027-06-28", "2027-07-02", f"CATALOG_LEVEL:{FINALISTES}"),
         ("BREAK", "Vacances de Noël et Nouvel An", "2026-12-31", "2027-01-10", "SCHOOL"),
         ("BREAK", "Congé de mi-semestre", "2027-03-29", "2027-04-04", "SCHOOL"),
         ("SCHOOL_LIFE", "Rentrée scolaire", "2026-09-07", "2026-09-07", "SCHOOL"))
VACANCES = ("Vacances d’été", date(2027, 7, 10), date(2027, 9, 5))
# Recul de chaque archive : 53 semaines, puis 52 et 52, pour tomber sur les bornes de la maquette.
ARCHIVES = {"2023-2024": (1099, date(2023, 8, 28)), "2024-2025": (735, date(2024, 8, 26)), "2025-2026": (371, date(2025, 8, 25))}


def poser_cadre(plateforme, annee, recul):
    def jour(texte):
        return str(date.fromisoformat(texte) - timedelta(recul))
    an = int(annee[:4])
    debut, fin = str(RENTREE - timedelta(recul)), str(FIN - timedelta(recul))
    lignes = [element(f"{annee}/{c}", "PERIOD", t, jour(d), jour(f), rythme="SEMESTER", periode=p, sous=s)
              for c, t, d, f, p, s in SEMESTRES]
    lignes += [element(f"{annee}/{t}", n, t, jour(d), jour(f), p) for n, t, d, f, p in DATES]
    lignes += [element(f"{annee}/{c}", "PUBLIC_HOLIDAY", t, f"{an if j > '08' else an + 1}-{j}") for c, t, j in FERIES]
    appel("PUT", f"/platform/calendar-frameworks/{annee}", {"startDate": debut, "endDate": fin, "items": lignes}, plateforme)
    appel("POST", f"/platform/calendar-frameworks/{annee}/publish", None, plateforme)
    titre, du, au = VACANCES
    base("insert into national_calendar_items (id, framework_id, nature, title, start_date, end_date, scope) "
         f"select '{ident(f'cadre/{annee}/ete')}', id, 'BREAK', '{titre}', '{du - timedelta(recul)}', '{au - timedelta(recul)}', "
         f"'SCHOOL' from national_calendar_frameworks where year_label = '{annee}'")


# ── Événements de l'école ──
FINALISTE = "LEVEL:HG-SCI/HG-SCI-4"
INTERNES = (("reunion", "SCHOOL_LIFE", "Réunion des parents", "2026-10-17", None), ("i1", "ASSESSMENT", "Interrogations de la P1", "2026-10-26", "2026-11-06"),
            ("bulletins", "SCHOOL_LIFE", "Remise des bulletins P1", "2026-11-13", None),
            ("pedago", "SCHOOL_LIFE", "Journée pédagogique — pas de cours", "2026-11-27", None),
            ("i2", "ASSESSMENT", "Interrogations de la P2", "2026-12-07", "2026-12-18"), ("fete", "SCHOOL_LIFE", "Fête de l’école", "2027-02-27", None),
            ("i3", "ASSESSMENT", "Interrogations de la P3", "2027-03-15", "2027-03-26"),
            ("blancs", "EXAM", "Examens blancs — Examen d’État", "2027-05-17", "2027-05-20"),
            ("i4", "ASSESSMENT", "Interrogations de la P4", "2027-06-07", "2027-06-18"),
            ("proclamation", "SCHOOL_LIFE", "Proclamation des résultats", "2027-07-08", None))
VERIFIES = ("Remise des bulletins P1", "Journée pédagogique — pas de cours", "Fête de l’école")


def evenement(calendrier, cle, nature, titre, debut, fin=None, portee="SCHOOL", **plus):
    return {"id": ident(f"{calendrier}/{cle}"), "calendarId": calendrier, "nature": nature, "title": titre,
            "startDate": str(debut), "endDate": str(fin or debut), "scope": portee, "note": None, "toVerify": False,
            "deleted": False, "clientUpdatedAt": maintenant(), "replacesItemId": None, **plus}


def envoyer(qui, lignes):
    rendu = appel("POST", "/sync/calendar/events", {"events": lignes}, qui)["results"]
    refus = [r for r in rendu if r["outcome"] != "APPLIED"]
    assert not refus, f"Événements refusés : {refus}"


def entete(qui, calendrier):
    return next(c for c in appel("GET", "/calendar/calendars", qui=qui)["calendars"] if c["id"] == calendrier)


def publier_calendrier(qui, annee, lignes):
    """Crée, remplit et publie. `lignes` reçoit l'id du calendrier et rend les événements."""
    ici = ident(f"{qui['ecole']}/calendrier/{annee}")
    appel("POST", "/calendar/calendars", {"id": ici, "yearLabel": annee}, qui)
    if lignes:
        envoyer(qui, [evenement(ici, *ligne) for ligne in lignes])
    appel("POST", f"/calendar/calendars/{ici}/publish", {"revision": entete(qui, ici)["revision"]}, qui)
    return ici


def internes(recul=0):
    def jour(texte):
        return texte and str(date.fromisoformat(texte) - timedelta(recul))
    return [(c, n, t, jour(d), jour(f), FINALISTE if c == "blancs" else "SCHOOL") for c, n, t, d, f in INTERNES]


# ── Programme et emplois du temps ──
# (code, nom, domaine, heures), dans l'ordre de la maquette.
COURS = (("MATH", "Mathématiques", "Sciences", 6), ("FR", "Français", "Langues", 5), ("ANG", "Anglais", "Langues", 3),
         ("SCI", "Sciences", "Sciences", 4), ("TECH", "Technologie", "Sciences", 2), ("INFO", "Informatique", "Sciences", 2),
         ("HIST", "Histoire", "Univers social & environnement", 2), ("GEO", "Géographie", "Univers social & environnement", 2),
         ("CIV", "Éducation civique et morale", "Univers social & environnement", 1),
         ("EPS", "Éducation physique", "Développement personnel", 2), ("REL", "Religion", "Développement personnel", 1))
DOMAINES = ("Langues", "Sciences", "Univers social & environnement", "Développement personnel")
# (nom, post-nom, prénom)
PROFS = {"kashala": ("Kashala", "Ngalula", "Béatrice"), "ilunga": ("Ilunga", "Mpiana", "Patrick"), "mbuyi": ("Mbuyi", "Kanku", "André"),
         "banza": ("Banza", "Mujinga", "Solange"), "kalala": ("Kalala", "Tshimanga", "Joël"), "lukusa": ("Lukusa", "Mbombo", "Thérèse"),
         "mukendi": ("Mukendi", "Ilunga", "Serge"), "ngoy": ("Ngoy", "Kasongo", "Abel"), "kabeya": ("Kabeya", "Mulumba", "Roger"),
         "mayala": ("Mayala", "Nzuzi", "Ruth"), "tshala": ("Tshala", "Mbiya", "Odette")}
TITULAIRES = {"MATH": "kashala", "FR": "ilunga", "ANG": "mbuyi", "SCI": "banza", "TECH": "kalala", "INFO": "kalala", "HIST": "lukusa",
              "GEO": "lukusa", "CIV": "lukusa", "EPS": "mukendi", "REL": "ngoy"}
AUTRES_LANGUES = {**TITULAIRES, "FR": "mayala", "ANG": "tshala"}
JOURS = ("MON", "TUE", "WED", "THU", "FRI", "SAT")
CRENEAUX = (("07:30", "08:20"), ("08:20", "09:10"), ("09:10", "10:00"), ("10:20", "11:10"), ("11:10", "12:00"), ("12:00", "12:50"))
# Une ligne par créneau, une colonne par jour. 7e A et 8e B sont lus sur la maquette ; 7e B et 8e A en gardent les couleurs.
GRILLES = {
    "7e CTEB A": ("MATH TECH - TECH FR MATH", "MATH GEO FR INFO ANG SCI", "FR FR MATH FR SCI GEO",
                  "- - SCI ANG MATH -", "ANG SCI HIST MATH HIST -", "EPS REL CIV EPS INFO -"),
    "7e CTEB B": ("HIST MATH SCI GEO SCI FR", "FR SCI FR EPS - MATH", "ANG EPS REL FR MATH TECH",
                  "HIST INFO MATH MATH - -", "SCI GEO TECH ANG FR -", "CIV - ANG INFO MATH -"),
    "8e CTEB A": ("- EPS HIST MATH FR -", "SCI FR EPS MATH MATH FR", "GEO HIST - MATH TECH ANG",
                  "MATH FR INFO SCI SCI -", "ANG MATH FR GEO SCI -", "REL TECH INFO ANG CIV -"),
    "8e CTEB B": ("MATH - FR - - TECH", "HIST EPS INFO ANG FR -", "- - - - MATH -", "ANG FR MATH FR - -", "FR - - - - -",
                  "SCI GEO - MATH SCI -")}
SALLES = {"7e CTEB A": "12", "7e CTEB B": "14", "7e CTEB C": "16", "8e CTEB A": "21", "8e CTEB B": "22"}
MATHS_KABEYA = {**TITULAIRES, "MATH": "kabeya"}
EQUIPES = {"7e CTEB A": TITULAIRES, "7e CTEB B": AUTRES_LANGUES, "7e CTEB C": MATHS_KABEYA, "8e CTEB A": AUTRES_LANGUES, "8e CTEB B": MATHS_KABEYA}


def ouvrir_ecole(plateforme, nom, code, commune, prefixe, prenom, nom_direction):
    email = courriel(prefixe)
    appel("POST", "/schools", {
        "school": {"name": nom, "country": "RDC", "city": "Kinshasa", "district": "Lukunga", "municipality": commune,
                   "address": "Avenue du TNRA 1", "phone": "+243810000001", "email": courriel(f"ecole-{prefixe}")},
        "administrator": {"email": email, "firstName": prenom, "lastName": nom_direction, "password": PASSE}}, plateforme)
    base(f"update schools s set establishment_code = '{code}' from app_user u where u.school_id = s.id and u.email = '{email}'")
    return email


def structurer(qui, cycles, debut=RENTREE, fin=FIN):
    """`cycles` : (code, nom, [(niveau, nom, classes)])."""
    appel("POST", "/provisioning/apply?dryRun=false", {
        "academicYear": {"name": ANNEE, "startDate": f"{debut}T00:00:00Z", "endDate": f"{fin}T23:59:59Z", "current": True},
        "defaultClassroomsPerLevel": 1, "grilleDifferee": True, "fees": [],
        "cycles": [{"catalogCode": c, "name": n, "levels": [{"catalogCode": k, "name": l, "classrooms": x} for k, l, x in niveaux]}
                   for c, n, niveaux in cycles]}, qui)


def classes(qui):
    return dict(ligne.split("|") for ligne in base(
        f"select name, id from classrooms where school_id = '{qui['ecole']}'").splitlines())


def compte(qui, prefixe, role, prenom, nom):
    appel("POST", "/users", {"email": courriel(prefixe), "firstName": prenom, "lastName": nom, "password": PASSE, "role": role}, qui)


def enseignants(qui, cles, emails=None):
    """Les enseignants de l'école ; `emails` rattache l'un d'eux à un compte."""
    return {cle: appel("POST", "/teachers", {
        "lastName": PROFS[cle][0], "middleName": PROFS[cle][1], "firstName": PROFS[cle][2],
        "email": (emails or {}).get(cle)}, qui)["id"] for cle in cles}


def bareme(qui, niveau, libelle):
    """Le barème maison du niveau : quatre domaines, onze cours. Il passe avant l'officiel."""
    branches = {b["nom"]: b["id"] for b in reversed(appel("GET", "/academics/referentiel/branches", qui=qui))}
    grille = appel("POST", "/academics/referentiel/grilles", {"catalogLevelCode": niveau, "libelle": libelle}, qui)["id"]
    rubriques = {d: appel("POST", f"/academics/referentiel/grilles/{grille}/rubriques",
                          {"label": d, "ordre": n, "produitSousTotal": True}, qui)["id"] for n, d in enumerate(DOMAINES, 1)}
    for n, (_, nom, domaine, heures) in enumerate(COURS, 1):
        if nom not in branches:
            branches[nom] = appel("POST", "/academics/referentiel/branches", {"nom": nom}, qui)["id"]
        appel("POST", f"/academics/referentiel/grilles/{grille}/lignes", {
            "rubriqueId": rubriques[domaine], "brancheId": branches[nom], "ordre": n, "maxJournalierParSousPeriode": 10 * heures,
            "maxExamenParPeriodeScolaire": 20 * heures}, qui)
    return grille


def programme(qui, classe, grille, equipe, profs, sans_volume=(), sans_prof=()):
    """Affecte le barème, puis pose les titulaires et les heures. Rend l'id de chaque cours par code."""
    appel("PUT", f"/provisioning/classrooms/{classe}/grille", {"grilleId": grille}, qui)
    ids = dict(ligne.split("|") for ligne in base(
        "select b.nom, c.id from cours c join ligne_bareme l on l.id = c.ligne_bareme_id join branche b on b.id = l.branche_id "
        f"where c.classroom_id = '{classe}'").splitlines())
    cours = {code: ids[nom] for code, nom, _, _ in COURS}
    for code, _, _, heures in COURS:
        if code not in sans_prof:
            appel("PUT", f"/academics/cours/{cours[code]}/teacher", {"teacherId": profs[equipe[code]]}, qui)
        if code not in sans_volume:
            appel("PUT", f"/academics/cours/{cours[code]}/weekly-hours", {"weeklyHours": heures}, qui)
    return cours


def creneaux(qui):
    """Six créneaux sur la grille par défaut de l'école, que le premier créneau crée."""
    ids = [appel("POST", "/schedule/time-slots", {"order": n, "startTime": d, "endTime": f}, qui)["id"]
           for n, (d, f) in enumerate(CRENEAUX, 1)]
    (grille,) = appel("GET", "/schedule/time-grids", qui=qui)
    appel("PUT", f"/schedule/time-grids/{grille['id']}", {"name": grille["name"], "breakStart": "10:00", "breakEnd": "10:20"}, qui)
    return ids


def construire(qui, classe, cours, bandes, grille):
    """Commence un brouillon et pose ses cases ; rend l'id du brouillon et le nombre de séances."""
    brouillon = ident(f"{classe}/brouillon")

    def geste(**plus):
        return {"kind": "CELL", "draftId": brouillon, "classroomId": classe, "clientUpdatedAt": maintenant(), **plus}
    gestes = [geste(kind="START")] + [
        geste(day=jour, slotId=creneau, coursId=cours[code]) for creneau, ligne in zip(bandes, grille)
        for jour, code in zip(JOURS, ligne.split()) if code != "-"]
    rendu = appel("POST", "/sync/schedule/draft-cells", {"gestures": gestes}, qui)["results"]
    refus = [r for r in rendu if r["outcome"] != "APPLIED"]
    assert not refus, f"Cases refusées : {refus[:3]}"
    return brouillon, len(gestes) - 1


def publier_horaire(qui, classe, brouillon):
    revision = base(f"select revision from class_timetables where classroom_id = '{classe}'")
    appel("POST", f"/schedule/classrooms/{classe}/timetable/draft/{brouillon}/publish", {"revision": int(revision)}, qui)


# ── Base M ──
def reference(email):
    """L'école des maquettes : cinq classes, dont trois publiées le 2 octobre 2026."""
    qui = connexion(email)
    structurer(qui, [("PRIM", "Primaire", [("P6", "6e primaire", 0)]),
                     ("CTEB", "Secondaire", [("CTEB7", "7e CTEB", 3), ("CTEB8", "8e CTEB", 2)])])
    for compte_ in (("cp", "ACADEMIC_ADMIN", "Julie", "Mavinga"), ("enseignant", "TEACHER", "Patrick", "Ilunga"),
                    ("secretariat", "SECRETARY", "Anne", "Bokele"), ("comptabilite", "ACCOUNTANT", "Céline", "Lokwa")):
        compte(qui, *compte_)
    profs = enseignants(qui, PROFS, {"ilunga": courriel("enseignant")})
    ici, bandes = classes(qui), creneaux(qui)
    grilles = {n: bareme(qui, f"CTEB{n}", f"{n}e CTEB — barème de l’école") for n in "78"}
    cours = {nom: programme(qui, ici[nom], grilles[nom[0]], equipe, profs) for nom, equipe in EQUIPES.items()}
    for nom, salle in SALLES.items():
        appel("PUT", f"/classrooms/{ici[nom]}/room", {"room": salle}, qui)
    return {"qui": qui, "classes": ici, "cours": cours, "creneaux": bandes}


def limites(email):
    """Deux cycles dont un seul en congé, un titre de 80 caractères, quatre éléments un même jour, un cours
    sans enseignant, un autre sans volume, un enseignant dans trois classes."""
    qui = connexion(email)
    structurer(qui, [("PRIM", "Primaire", [("P5", "5e primaire", 1)]), ("CTEB", "Secondaire", [("CTEB7", "7e CTEB", 2)])])
    profs, ici, bandes = enseignants(qui, PROFS), classes(qui), creneaux(qui)
    secondaire = bareme(qui, "CTEB7", "7e CTEB — barème de l’école")
    primaire = bareme(qui, "P5", "5e primaire — barème de l’école")
    # Le jour de Banza change d'une classe à l'autre : elle enseigne dans les trois sans conflit.
    noms = sorted(ici)
    for rang, nom in enumerate(noms):
        cours = programme(qui, ici[nom], primaire if "primaire" in nom else secondaire, TITULAIRES, profs,
                          sans_volume=("INFO",) if rang == 0 else (), sans_prof=("REL",) if rang == 0 else ())
        ligne = ["-"] * 6
        ligne[rang], ligne[5] = "SCI", "REL" if rang == 0 else "-"
        brouillon, _ = construire(qui, ici[nom], cours, bandes, (" ".join(ligne),))
        publier_horaire(qui, ici[nom], brouillon)
    long = ("Journée portes ouvertes des familles, des anciens élèves et des partenaires " + "de l’école")[:80].strip()
    long = long.ljust(80, ".")
    publier_calendrier(qui, ANNEE, [
        ("cycle", "BREAK", "Congé du primaire", "2027-01-13", None, "CYCLE:PRIM"), ("long", "SCHOOL_LIFE", long, "2027-01-20"),
        ("j1", "ASSESSMENT", "Interrogation de mathématiques", "2027-01-21"), ("j2", "SCHOOL_LIFE", "Visite médicale", "2027-01-21"),
        ("j3", "SCHOOL_LIFE", "Réunion des délégués", "2027-01-21"), ("j4", "SCHOOL_LIFE", "Sortie au musée", "2027-01-21", None, "CYCLE:CTEB")])
    return qui


def temoin(email):
    """Mêmes noms que l'école de référence : rien de ce qui est ici ne doit paraître là-bas."""
    qui = connexion(email)
    structurer(qui, [("CTEB", "Secondaire", [("CTEB7", "7e CTEB", 1)])])
    profs, bandes = enseignants(qui, PROFS), creneaux(qui)
    (classe,) = classes(qui).values()
    cours = programme(qui, classe, bareme(qui, "CTEB7", "Barème témoin"), TITULAIRES, profs)
    brouillon, _ = construire(qui, classe, cours, bandes, GRILLES["7e CTEB A"])
    publier_horaire(qui, classe, brouillon)
    publier_calendrier(qui, ANNEE, [("fuite", "SCHOOL_LIFE", "Événement invisible", "2027-01-12")])
    return qui


def en_plateforme(action):
    """Le compte prêté reçoit le droit de plateforme le temps de l'action."""
    prete = os.environ["TNRA_ETAPES_EMAIL"]
    avant = base(f"select platform_admin from app_user where email = '{prete}'")
    base(f"update app_user set platform_admin = true where email = '{prete}'")
    try:
        session.cache_clear()
        return action(connexion(prete))
    finally:
        base(f"update app_user set platform_admin = {avant == 't'} where email = '{prete}'")


def base_m():
    regler(date(2023, 8, 21), "08:00")
    ecoles = en_plateforme(lambda p: [
        ouvrir_ecole(p, "Complexe scolaire Eteelo", "ETL", "Gombe", "direction", "Josué", "Moke"),
        ouvrir_ecole(p, "École des cas limites", "LIM", "Limete", "limites", "Marie", "Kiala"),
        ouvrir_ecole(p, "École vide", "VID", "Ngaliema", "vide", "Paul", "Mbala"),
        ouvrir_ecole(p, "École témoin", "TEM", "Kintambo", "temoin", "Rose", "Lelo")])
    for annee, (recul, jour) in ARCHIVES.items():
        regler(jour, "08:00")
        en_plateforme(lambda p: poser_cadre(p, annee, recul))
        regler(jour, "10:00")
        publier_calendrier(connexion(ecoles[0]), annee, internes(recul))
    regler(date(2026, 8, 20), "08:00")
    en_plateforme(lambda p: poser_cadre(p, ANNEE, 0))
    r = reference(ecoles[0])
    regler(date(2026, 8, 24), "10:00")
    calendrier = publier_calendrier(r["qui"], ANNEE, internes())
    limites(ecoles[1])
    structurer(connexion(ecoles[2]), [("CTEB", "Secondaire", [("CTEB7", "7e CTEB", 1)])])
    temoin(ecoles[3])
    regler(date(2026, 10, 2), "09:14")
    cp = connexion(courriel("cp"))
    for nom in ("7e CTEB A", "7e CTEB B", "8e CTEB A"):
        brouillon, seances = construire(cp, r["classes"][nom], r["cours"][nom], r["creneaux"], GRILLES[nom])
        assert seances == 30, (nom, seances)
        publier_horaire(cp, r["classes"][nom], brouillon)
    regler(date(2026, 12, 24), "11:00")
    suivant = ident("calendrier/2027-2028")
    appel("POST", f"/calendar/calendars/{calendrier}/duplicate",
          {"targetId": suivant, "natures": ["ASSESSMENT", "EXAM", "SCHOOL_LIFE"]}, r["qui"])
    time.sleep(1.1)  # le geste doit être plus récent que la copie
    lignes = base("select id, nature, title, start_date, end_date, scope from school_calendar_events "
                  f"where calendar_id = '{suivant}'").splitlines()
    envoyer(r["qui"], [{**evenement(suivant, "", n, t, d, f, p), "id": i}
                       for i, n, t, d, f, p in (ligne.split("|") for ligne in lignes) if t in VERIFIES])
    regler(date(2026, 12, 26), "16:40")
    nom = "8e CTEB B"
    construire(connexion(courriel("cp")), r["classes"][nom], r["cours"][nom], r["creneaux"], GRILLES[nom])
    regler(CIBLE.date(), CIBLE.strftime("%H:%M"))
    verifier_m(r["qui"], calendrier, suivant)
    print("Agenda de test prêt, base M : quatre écoles, cinq calendriers, cinq classes de référence.")


# ── Base N ──
def base_n():
    """Le cadre du ministère n'est pas touché ; une école à trimestres et semestres."""
    assert int(base("select count(*) from national_calendar_items i join national_calendar_frameworks f on f.id = i.framework_id "
                    f"where f.year_label = '{ANNEE}' and i.nature = 'PERIOD'")) == 15, "Le cadre du ministère a changé."
    regler(date(2026, 8, 20), "08:00")
    qui = connexion(en_plateforme(lambda p: ouvrir_ecole(p, "École aux deux rythmes", "RYT", "Gombe", "rythmes", "Josué", "Moke")))
    structurer(qui, [("PRIM", "Primaire", [("P5", "5e primaire", 1)]), ("CTEB", "Secondaire", [("CTEB7", "7e CTEB", 1)])],
               date(2026, 9, 1), date(2027, 7, 2))
    profs, bandes, ici = enseignants(qui, PROFS), creneaux(qui), classes(qui)
    publier_calendrier(qui, ANNEE, [])
    decalee = tuple(" ".join(("- " + ligne).split()[:6]) for ligne in GRILLES["7e CTEB B"])
    for nom, classe in sorted(ici.items()):
        primaire = "primaire" in nom
        grille = bareme(qui, "P5" if primaire else "CTEB7", f"{nom} — barème de l’école")
        cours = programme(qui, classe, grille, {c: "kabeya" for c in TITULAIRES} if primaire else TITULAIRES, profs)
        brouillon, _ = construire(qui, classe, cours, bandes, decalee if primaire else GRILLES["7e CTEB A"])
        publier_horaire(qui, classe, brouillon)
    regler(CIBLE.date(), CIBLE.strftime("%H:%M"))
    rythmes = base(f"select string_agg(distinct g.period_type, ',' order by g.period_type) from school_level_groups g join academic_years a "
                   f"on a.id = g.academic_year_id where a.school_id = '{qui['ecole']}'")
    egal("rythmes", rythmes, "SEMESTER,TRIMESTER")
    integrite()
    print("Agenda de test prêt, base N : cadre du ministère, une école à deux rythmes.")


# ── Contrôles ──
def egal(quoi, vu, attendu):
    assert vu == attendu, f"{quoi} : {vu} au lieu de {attendu}"


def integrite():
    """Ce qui doit rester vrai après tout passage, dans les seules écoles de ce jeu : la base copiée en a d'autres."""
    ici = "in (select school_id from app_user where email like '%.age@tnra.eteelo.test')"
    for quoi, requete in {
        "enseignant en double": "select count(*) from timetable_cells a join timetable_cells b on a.id < b.id and a.teacher_id = b.teacher_id "
        "and a.day_of_week = b.day_of_week and a.start_minute < b.end_minute and b.start_minute < a.end_minute "
        f"where a.school_id {ici} and a.status = 'PUBLISHED' and b.status = 'PUBLISHED' and a.deleted_at is null and b.deleted_at is null",
        "à vérifier dans un publié": "select count(*) from school_calendar_events e join school_calendars c on c.id = e.calendar_id "
        f"where c.school_id {ici} and c.status = 'PUBLISHED' and e.to_verify and e.deleted_at is null",
        "case publiée sans séance": "select count(*) from timetable_cells t left join recurring_session s on s.id = t.id "
        f"where t.school_id {ici} and t.status = 'PUBLISHED' and t.deleted_at is null and s.id is null"}.items():
        egal(quoi, base(requete), "0")


def verifier_m(qui, calendrier, suivant):
    def natures(requete):
        return dict(ligne.split("|") for ligne in base(requete).splitlines())
    egal("cadre", natures("select i.nature, count(*) from national_calendar_items i join national_calendar_frameworks f on f.id = i.framework_id "
                          f"where f.year_label = '{ANNEE}' group by 1"),
         {"PERIOD": "6", "EXAM": "4", "BREAK": "3", "PUBLIC_HOLIDAY": "9", "SCHOOL_LIFE": "1"})
    egal("internes", natures(f"select nature, count(*) from school_calendar_events where calendar_id = '{calendrier}' group by 1"),
         {"ASSESSMENT": "4", "EXAM": "1", "SCHOOL_LIFE": "5"})
    egal("à vérifier", base(f"select count(*) filter (where to_verify), count(*) from school_calendar_events where calendar_id = '{suivant}'"), "7|10")
    listes = {c["yearLabel"]: c for c in appel("GET", "/calendar/calendars", qui=qui)["calendars"]}
    egal("calendriers", sorted(listes), sorted([*ARCHIVES, ANNEE, "2027-2028"]))
    for annee, debut, fin in ((ANNEE, "2026-09-07", "2027-07-09"), ("2027-2028", "2027-09-06", "2028-07-07"), ("2025-2026", "2025-09-01", "2026-07-03"),
                              ("2024-2025", "2024-09-02", "2025-07-04"), ("2023-2024", "2023-09-04", "2024-07-05")):
        egal(f"bornes {annee}", (listes[annee]["startDate"], listes[annee]["endDate"]), (debut, fin))
    egal("emplois du temps", base(
        "select string_agg(c.name || ' ' || n, ', ' order by c.name) from classrooms c join (select classroom_id, status, count(*) n from "
        f"timetable_cells where deleted_at is null group by 1, 2) t on t.classroom_id = c.id where c.school_id = '{qui['ecole']}'"),
         "7e CTEB A 30, 7e CTEB B 30, 8e CTEB A 30, 8e CTEB B 18")
    egal("volumes", base(f"select distinct sum(heures_hebdo) from cours c join classrooms k on k.id = c.classroom_id where k.school_id = '{qui['ecole']}' "
                         "group by c.classroom_id"), "30")
    integrite()


if __name__ == "__main__":
    {"m": base_m, "n": base_n}[ETAT]()
