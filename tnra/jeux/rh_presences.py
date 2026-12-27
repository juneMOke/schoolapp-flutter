"""Remplit la base du TNRA pour RH · Présences v2, à l'une des trois dates du catalogue.

  TNRA_DATE="2026-09-04 07:16"   A : la date des maquettes, 43 jours-agent pointés, 7 non pointés
  TNRA_DATE="2026-09-30 15:00"   B : dernier jour de classe de septembre, encore ouvert
  TNRA_DATE="2026-10-30 15:00"   C : septembre clos, un congé publié, huit semaines, tous les profils

À lancer par `./tnra/horloge/horloge.sh jeu rh_presences`, une base de référence par date. Tout passe
par l'API ; seuls le droit de plateforme (rendu aussitôt), le code des écoles et le compteur des
matricules passent en base. Personnes et numéros sont ceux des maquettes, fictifs. Le script vérifie à la
fin les chiffres que les scénarios attendent."""
import json
import os
import time
import urllib.error
import urllib.request
import uuid
from datetime import date, datetime, timedelta, timezone

import rh_personnel as rh

DECALAGE = os.path.join(os.environ["TNRA_HORLOGE"], "decalage")
KIN = timezone(timedelta(hours=1))
CIBLE = datetime.strptime(os.environ["TNRA_DATE"], "%Y-%m-%d %H:%M")
SEPT, OCT = date(2026, 9, 1), date(2026, 10, 1)
JOURS = {"2026-09-04": "A", "2026-09-30": "B", "2026-10-30": "C"}
assert str(CIBLE.date()) in JOURS, f"TNRA_DATE : une des dates {', '.join(JOURS)}"
ETAT = JOURS[str(CIBLE.date())]
CONGE = date(2026, 10, 14)

DIRECTION = "direction.pres@tnra.eteelo.test"
COMPTES = {"ACADEMIC_ADMIN": "prefet.pres@tnra.eteelo.test", "ACCOUNTANT": "comptabilite.pres@tnra.eteelo.test",
           "SECRETARY": "secretariat.pres@tnra.eteelo.test",
           "DISCIPLINE_SUPERVISOR": "discipline.pres@tnra.eteelo.test"}
TEMOIN, VIDE = "direction.pres-temoin@tnra.eteelo.test", "direction.pres-vide@tnra.eteelo.test"


# ── API et horloge ──
def appel(methode, chemin, corps=None, jeton=None, brut=None):
    """Comme rh_personnel.appel, mais patiente quand le serveur limite les connexions (429)."""
    donnees, genre = brut or (None if corps is None else json.dumps(corps).encode(), "application/json")
    r = urllib.request.Request(rh.API + chemin, donnees, method=methode, headers={"Content-Type": genre})
    if jeton:
        r.add_header("Authorization", f"Bearer {jeton}")
    for essai in range(8):
        try:
            with urllib.request.urlopen(r, timeout=120) as rep:
                return json.loads(rep.read() or b"null")
        except urllib.error.HTTPError as e:
            if e.code == 429 and essai < 7:
                time.sleep(15)
                continue
            raise SystemExit(f"{methode} {chemin} -> {e.code} {e.read().decode()[:700]}\n{json.dumps(corps)[:500]}")


rh.appel, rh.RENTREE = appel, 2026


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
        with urllib.request.urlopen(rh.API.replace("/api/v1", "/actuator/health"), timeout=30) as rep:
            serveur = datetime.strptime(rep.headers["Date"], "%a, %d %b %Y %H:%M:%S %Z").replace(tzinfo=timezone.utc)
        if abs((serveur - cible).total_seconds()) < 20:
            if abs(float(rh.base("select extract(epoch from clock_timestamp())")) - cible.timestamp()) < 25:
                return
    raise SystemExit(f"L'horloge ne suit pas : {cible} demandé, serveur à {serveur}, "
                     f"PostgreSQL à {rh.base('select clock_timestamp()')}.")


def a(jour, heure):
    h, m = map(int, heure.split(":"))
    t = datetime(jour.year, jour.month, jour.day, h, m, tzinfo=KIN).astimezone(timezone.utc)
    return t.strftime("%Y-%m-%dT%H:%M:%S.000Z")


# ── Agents : ceux de R.H. · Personnel, aux salaires de la maquette du récapitulatif ──
SALAIRES = {"mbuyi": rh.convention("1 204 551", 250), "nsimba": rh.permanent(480), "kalala": rh.heures(6),
            "mayala": rh.permanent(350), "lokwa": rh.heures(5), "ngoyi": rh.permanent(420),
            "tshibangu": rh.convention("0 987 214", 150), "mwamba": rh.permanent(300), "kiala": rh.heures(6),
            "bokele": rh.permanent(320), "kanku": rh.forfait(140), "mputu": rh.convention("1 033 870", 150),
            "kasongo": rh.permanent(400), "mbala": rh.forfait(110)}
KIALA = (21, "kiala", ("Kiala", "Mvuemba", "Hervé"), "M", rh.ENS, rh.COURS, (2022, 9, 5), ("Anglais",), None, (),
         "+243811230021", rh.LEMBA, None)
AGENTS = sorted([*rh.AGENTS, KIALA])
CLES = [agent[1] for agent in AGENTS]
A_L_HEURE = ("kalala", "lokwa", "kiala")
NOUVELLE, EMBAUCHE = "makiese", date(2026, 10, 19)


# ── Pointages ──
# Le 3 septembre, heure par heure, tel que la maquette du registre le montre.
JEUDI = {"lokwa": ("07:17", "12:38"), "mbuyi": ("07:18", "12:38"), "nsimba": ("07:18", "12:39"),
         "kalala": ("07:18", "12:38"), "mayala": ("07:18", "12:38"), "ngoyi": ("07:18", "12:38"),
         "tshibangu": ("07:18", "12:38"), "mwamba": ("07:19", "12:39"), "kiala": ("07:19", "12:39"),
         "mbala": ("07:29", "12:48"), "bokele": ("07:30", "12:48"), "kanku": ("07:30", "12:48"),
         "mputu": ("07:30", "12:48"), "kasongo": ("07:30", "12:48")}
VENDREDI = {"mbuyi": "07:14", "nsimba": "07:14", "mayala": "07:15", "ngoyi": "07:15"}
MINUTES = {"kalala": 180, "lokwa": 180, "kiala": 240}
# (agent, jour) : minutes de retard.
RETARDS = {("bokele", 902): 37, ("kanku", 902): 35, ("kasongo", 902): 39, ("mbala", 902): 29, ("mputu", 902): 41,
           ("kanku", 909): 22, ("kanku", 916): 18, ("kanku", 923): 25, ("nsimba", 910): 14, ("kasongo", 918): 27,
           ("kanku", 1002): 25, ("kanku", 1007): 31, ("kanku", 1016): 19, ("kanku", 1026): 44,
           ("mputu", 1006): 17, ("mputu", 1012): 23, ("mputu", 1019): 35, ("mputu", 1028): 21,
           ("nsimba", 1009): 12, ("nsimba", 1022): 16, ("bokele", 1013): 20}
# (agent, jour) : motif, ou None pour une absence non justifiée.
ABSENCES = {("mwamba", 911): None, ("bokele", 917): None, ("mbala", 915): "MALADIE", ("mbala", 916): "MALADIE",
            ("mbala", 924): None,
            ("mbala", 1008): "MALADIE", ("mbala", 1009): "MALADIE", ("mbala", 1020): None, ("mwamba", 1009): None,
            ("mwamba", 1024): None}  # le samedi 24 : hors des taux, retenu par la paie
OUBLIS = {("tshibangu", 922), ("kasongo", 922), (NOUVELLE, 1021)}
SAMEDI_PRESTE = ("kalala", date(2026, 10, 24), 120)


def rang(jour):
    return jour.month * 100 + jour.day


def ajouter(heure, minutes):
    h, m = map(int, heure.split(":"))
    return "%02d:%02d" % divmod(h * 60 + m + minutes, 60)


def fiche(cle, jour):
    """Le pointage de cet agent ce jour-là, ou None."""
    r = rang(jour)
    if (cle, r) in OUBLIS or (cle == NOUVELLE and jour < EMBAUCHE):
        return None
    if (cle, r) in ABSENCES:
        return {"status": "ABSENT", "justificationReason": ABSENCES[cle, r]}
    if (cle, jour) == SAMEDI_PRESTE[:2]:
        return {"status": "PRESENT", "arrivalTime": "08:00", "workedMinutes": SAMEDI_PRESTE[2]}
    if jour.weekday() > 4 or (jour == CONGE):
        return None
    if cle in A_L_HEURE and jour.weekday() not in (1, 3) and (cle, r) != ("kiala", 1030):
        return None  # deux jours de cours par semaine : 9 en octobre, le 10e de Kiala est le 30
    minutes = {"workedMinutes": MINUTES[cle]} if cle in A_L_HEURE else {}
    if (cle, r) in RETARDS:
        retard = RETARDS[cle, r]
        return {"status": "RETARD", "arrivalTime": ajouter("07:30", retard), "lateMinutes": retard, **minutes}
    if r == 903:
        return {"status": "PRESENT", "arrivalTime": JEUDI[cle][0], "departureTime": JEUDI[cle][1], **minutes}
    if r == 904 and cle in VENDREDI:
        return {"status": "PRESENT", "arrivalTime": VENDREDI[cle], **minutes}
    n = (CLES.index(cle) if cle in CLES else 14) * 7 + jour.toordinal() * 5
    arrivee = "07:14" if (cle, r) == ("bokele", 901) else ajouter("07:10", n % 20)
    return {"status": "PRESENT", "arrivalTime": arrivee, "departureTime": ajouter("12:35", n % 15), **minutes}


def pointer(qui, cle, jour, ligne, heure):
    agent = rh.fixe(cle)
    appel("POST", "/sync/staff-attendance", {"authorId": qui["id"], "staffAttendance": {
        "id": str(uuid.uuid5(uuid.UUID(agent), f"attendance:{jour}")), "staffMemberId": agent, "workDate": str(jour),
        "arrivalTime": None, "departureTime": None, "lateMinutes": 0, "workedMinutes": 0,
        "justificationReason": None, "justificationNote": None, "clientUpdatedAt": a(jour, heure), **ligne}},
        qui["jeton"])


def geste(qui, nom, jour, heure):
    appel("POST", "/sync/staff-attendance-locks", {"gestureId": rh.fixe(f"{nom}/{jour}"), "gesture": nom,
          "date": str(jour), "clientRecordedAt": a(jour, heure), "authorId": qui["id"], "reason": None}, qui["jeton"])


def pointer_du(qui, debut, fin, agents):
    for n in range((fin - debut).days + 1):
        jour = debut + timedelta(n)
        lignes = [(cle, fiche(cle, jour)) for cle in agents]
        lignes = [(cle, ligne) for cle, ligne in lignes if ligne]
        for cle, ligne in lignes:
            pointer(qui, cle, jour, ligne, ligne.get("arrivalTime") or "08:30")
        # Un jour de classe passé et complet est validé, à partir de la deuxième semaine.
        if lignes and jour.weekday() < 5 and date(2026, 9, 7) <= jour < fin and rang(jour) not in (922, 1021):
            geste(qui, "VALIDATE_DAY", jour, "16:00")


# ── Écoles ──
def retenir_les_absences(qui, jour, active):
    regle = {"childAllowanceInCents": 0, "defaultOvertimeRateInCents": 0, "overtimeRateStepInCents": 1,
             "iprFlatInCents": 0, "cnssPermille": 0}
    appel("PUT", "/sync/payroll-settings", {"authorId": qui["id"], "settings": {
        "monthlyHoursDivisor": 173, "overtimeMultiplierPermille": 1500, "workDaysDivisor": 26,
        "absenceDeductionEnabled": active, "allowanceEligibleKinds": ["PERMANENT"],
        "currencyRules": [{"currency": devise, **regle} for devise in ("USD", "CDF")],
        "clientUpdatedAt": a(jour, "06:30")}}, qui["jeton"])


def ouvrir():
    """Trois écoles, les comptes et les agents, le 1er septembre au matin."""
    regler(SEPT, "06:45")
    prete = os.environ["TNRA_ETAPES_EMAIL"]
    avant = rh.base(f"select platform_admin from app_user where email = '{prete}'")
    rh.base(f"update app_user set platform_admin = true where email = '{prete}'")
    try:
        plateforme = rh.connexion(prete)["jeton"]
        qui = rh.ouvrir_ecole(plateforme, "Complexe scolaire Eteelo", "ETL", "Gombe", DIRECTION)
        temoin = rh.ouvrir_ecole(plateforme, "École témoin", "TEM", "Limete", TEMOIN)
        rh.ouvrir_ecole(plateforme, "École vide", "VID", "Ngaliema", VIDE)
    finally:
        rh.base(f"update app_user set platform_admin = {avant == 't'} where email = '{prete}'")
    for role, email in COMPTES.items():
        appel("POST", "/users", {"email": email, "firstName": "Test", "lastName": role.replace("_", " "),
                                 "password": rh.PASSE, "role": role}, qui["jeton"])
    for numero, cle, nom, sexe, cat, fonction, entree, matieres, _, _, tel, lieu, diplome in AGENTS:
        rh.compteur(qui["ecole"], numero - 1)
        rh.poser_agent(qui, cle, nom, sexe, cat, fonction, date(*entree), matieres,
                       tel, lieu, diplome,
                       date(1975 + numero % 13, 1 + numero % 12, 5 + numero % 20))
        rh.poser_contrat(qui, cle, SALAIRES[cle], date(*entree))
    retenir_les_absences(qui, SEPT, True)
    # L'autre école : retenue coupée, et un agent que la recherche « Kalala » trouverait s'il fuyait.
    rh.poser_agent(temoin, "pres-temoin", ("Kalala", "Invisible", "Paul"), "M", rh.ENS, rh.COURS, date(2024, 9, 2),
                   ("Mathématiques",))
    rh.poser_contrat(temoin, "pres-temoin", rh.permanent(200), date(2024, 9, 2))
    retenir_les_absences(temoin, SEPT, False)
    return qui, temoin


CYCLES = (("PRI", "Primaire", "TRIMESTER"), ("HUM", "Humanités", "SEMESTER"))


def publier_le_conge(qui):
    """La fête du 14 : un congé par cycle, aucun de portée « école ». Le registre ferme parce que tous
    les cycles sont en congé. Le 21, le primaire seul est en congé : le registre reste ouvert."""
    calendrier = rh.fixe("calendrier/2026-2027")
    regler(date(2026, 10, 5), "09:00")
    annee = rh.base(f"select id from academic_years where school_id = '{qui['ecole']}' and is_current")
    for rang, (code, nom, rythme) in enumerate(CYCLES, 1):
        appel("POST", f"/school-level-groups?academicYearId={annee}",
              {"name": nom, "code": code, "periodType": rythme, "displayOrder": rang}, qui["jeton"])

    def conge(code, jour, titre):
        return {"id": rh.fixe(f"conge/{jour}/{code}"), "calendarId": calendrier, "nature": "BREAK", "title": titre,
                "startDate": str(jour), "endDate": str(jour), "scope": f"CYCLE:{code}", "note": None,
                "toVerify": False, "deleted": False, "clientUpdatedAt": a(date(2026, 10, 5), "08:55"),
                "replacesItemId": None}
    appel("POST", "/calendar/calendars", {"id": calendrier, "yearLabel": "2026-2027"}, qui["jeton"])
    lot = appel("POST", "/sync/calendar/events", {"events": [
        *(conge(code, CONGE, "Fête de l’école") for code, _, _ in CYCLES),
        conge("PRI", date(2026, 10, 21), "Congé du primaire")]}, qui["jeton"])
    assert json.dumps(lot).count("APPLIED") == 3, lot
    entete = next(c for c in appel("GET", "/calendar/calendars", jeton=qui["jeton"])["calendars"]
                  if c["id"] == calendrier)
    appel("POST", f"/calendar/calendars/{calendrier}/publish", {"revision": entete["revision"]}, qui["jeton"])


# ── Contrôle : ce que les scénarios attendent ──
def verifier(qui):
    def lire(chemin):
        return appel("GET", f"/hr/attendance-stats{chemin}", jeton=qui["jeton"])

    def egal(quoi, vu, attendu):
        assert vu == attendu, f"{quoi} : {vu} au lieu de {attendu}"
    if ETAT == "A":
        k = lire("?from=2026-09-01&to=2026-09-30")["kpis"]
        egal("tuiles", [k[c] for c in ("scored", "unscored", "late", "lateMinutes", "punctualityPct",
                                       "presenceRatePct", "unjustifiedAbsences")], [43, 7, 5, 181, 88, 100, 0])
        r = lire("/recap?month=2026-09")
        egal("salaires", [r["totals"]["amounts"][0][c] for c in ("grossInCents", "absenceDeductionInCents")],
             [318_400, 0])
        egal("jours à compléter", r["unscoredDays"], [{"date": "2026-09-04", "staffCount": 7}])
        o = lire("/overview")
        egal("catégories", [(c["staffCount"], c["punctualityPct"]) for c in o["categories"]], [(7, 95), (5, 89), (2, 67)])
        egal("arrivée moyenne de Bokele", lire(f"/staff/{rh.fixe('bokele')}?month=2026-09")["averageArrival"], "07:37")
    if ETAT == "B":
        r = lire("/recap?month=2026-09")
        egal("clôture", [r["closable"], r["closableFrom"], r["unscored"]], [True, "2026-09-30", 2])
        egal("absences", [r["totals"]["unjustifiedAbsences"], len(r["unjustifiedDays"])], [3, 3])
    if ETAT == "C":
        noms = {rh.fixe(c): c for c in [*CLES, NOUVELLE]}
        profils = {noms[p["staffMemberId"]]: (p["profile"], p["scored"])
                   for p in lire("/profiles?month=2026-10")["staff"]}
        for cle, attendu in {"mayala": ("EXEMPLAIRE", 21), "nsimba": ("REGULIER", 21), "kanku": ("RETARDATAIRE", 21),
                             "mbala": ("ABSENTEISTE", 21), NOUVELLE: ("NON_EVALUE", 9), "kalala": ("NON_EVALUE", 9),
                             "kiala": ("EXEMPLAIRE", 10)}.items():
            egal(cle, profils[cle], attendu)
        r = lire("/recap?month=2026-10")
        egal("octobre", [r["closable"], r["closableFrom"], r["unscored"], r["classDays"]], [True, "2026-10-30", 1, 21])
        egal("samedi", [d["classDay"] for d in r["unjustifiedDays"] if d["date"] == "2026-10-24"], [False])
        egal("devises", [m["currency"] for m in r["totals"]["amounts"]], ["CDF", "USD"])
        egal("septembre", lire("/recap?month=2026-09")["closed"], True)
        egal("tendance", len(lire("/overview")["trend"]), 8)


def remplir():
    qui, temoin = ouvrir()
    regler(date(2026, 9, 4), "07:16")
    pointer_du(qui, SEPT, date(2026, 9, 3), CLES)
    pointer_du(qui, date(2026, 9, 4), date(2026, 9, 4), VENDREDI)
    pointer(temoin, "pres-temoin", date(2026, 9, 3), {"status": "ABSENT"}, "08:30")
    if ETAT != "A":
        regler(date(2026, 9, 30), "15:00")
        pointer_du(qui, date(2026, 9, 4), date(2026, 9, 4), [c for c in CLES if c not in VENDREDI])
        pointer_du(qui, date(2026, 9, 7), date(2026, 9, 30), CLES)
    if ETAT == "C":
        regler(date(2026, 9, 30), "17:00")
        geste(qui, "CLOSE_MONTH", date(2026, 9, 30), "16:55")
        publier_le_conge(qui)
        regler(EMBAUCHE, "07:00")
        rh.compteur(qui["ecole"], 26)
        rh.poser_agent(qui, NOUVELLE, ("Makiese", "Ndona", "Grâce"), "F", rh.APP, "Aide-cuisinière", EMBAUCHE,
                       naissance=date(1995, 3, 9))
        rh.poser_contrat(qui, NOUVELLE, {"kind": "PERMANENT", "amountInCents": 660_000_00, "currency": "CDF"}, EMBAUCHE)
        regler(CIBLE.date(), "15:00")
        pointer_du(qui, OCT, date(2026, 10, 30), [*CLES, NOUVELLE])
    regler(CIBLE.date(), CIBLE.strftime("%H:%M"))
    verifier(qui)
    print(f"RH · Présences de test prêt, état {ETAT} : trois écoles, {15 if ETAT == 'C' else 14} agents.")


if __name__ == "__main__":
    remplir()
