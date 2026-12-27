"""Remplit la base du TNRA pour « Mes écoles » v2, au vendredi 11 décembre 2026, 10 h : le Groupe
scolaire Eteelo (quatre écoles) et vingt écoles clientes.

Par l'API : écoles, comptes, structure, tarifs, élèves arrivés après la rentrée, départs, agents, paie,
notes, et tout décembre (versements, ventes, dépenses, présences, incidents, caisses). En base, parce que
l'API scelle un PDF par ligne : les élèves présents à la rentrée et les versements de septembre à
novembre du groupe, et les volumes des écoles clientes. Ces lignes n'ont donc ni fiche, ni reçu imprimé.

À lancer sur une base NEUVE, contre un serveur et un PostgreSQL à date simulée (tnra/horloge/). Les
montants, effectifs et taux sont ceux des maquettes ; le script les relit par les routes des écrans à la
fin et s'arrête au premier écart. Aucun chiffre consolidé n'est écrit : le serveur calcule sa photo.

Étapes, dans l'ordre (toutes sans argument) : ecoles, passe, notes, clientes, decembre, fin."""
import functools
import json
import math
import os
import random
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
import uuid
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from datetime import date, datetime, timedelta, timezone

API = f"http://127.0.0.1:{os.environ['TNRA_PORT_SERVEUR']}/api/v1"
BASE = os.environ["TNRA_BASE_JEU"]
assert "tnra" in BASE
PASSE = os.environ["TNRA_MOT_DE_PASSE"]
DECALAGE = os.path.join(os.environ["TNRA_HORLOGE"], "decalage")
KIN = timezone(timedelta(hours=1))
RENTREE, JOUR_DIT = date(2026, 9, 1), date(2026, 12, 11)
D = functools.partial(date, 2026, 12)
CAISSE = [D(j) for j in (1, 2, 3, 4, 5, 7, 8, 9, 10, 11)]        # lundi-samedi
CLASSE = [j for j in CAISSE if j.weekday() < 5]                  # lundi-vendredi


def courriel(nom):
    return f"{nom}@tnra.eteelo.test"


PROMOTEUR, EQUIPE = courriel("promoteur"), courriel("equipe")

# Les quatre écoles. `parts` : entrées de septembre, octobre, novembre, décembre ; `reste` : échu non payé.
ECOLES = {
    "GO": dict(nom="Complexe scolaire Eteelo · Gombe", commune="Gombe", province="Lukunga", tel="+243814552014",
               titre="Directeur", eleves=612, arrives=20, partis=6, agents=46, presence=.96, assiduite=.94,
               usd=(33_890, 21_900, 20_500, 8_430), cdf=(6_000_000, 3_960_000, 3_800_000, 1_200_000),
               reste=(29_770, 1_200_000), solde=(3_330, 884_000), depenses=(1_900, 210_000), a_valider=2,
               reussite=.72, examen=.82, incidents=3, frais_cdf="Frais de laboratoire et d’informatique"),
    "LI": dict(nom="Complexe scolaire Eteelo · Limete", commune="Limete", province="Mont-Amba", tel="+243814552015",
               titre="Promoteur", eleves=948, arrives=25, partis=8, agents=64, presence=.93, assiduite=.91,
               usd=(47_800, 30_900, 28_700, 12_120), cdf=(8_400_000, 5_600_000, 5_346_000, 1_604_000),
               reste=(70_190, 4_000_000), solde=(4_750, 1_250_000), depenses=(2_800, 380_000), a_valider=5,
               reussite=.66, examen=1, incidents=4, frais_cdf="Frais d’internat et de transport"),
    "NG": dict(nom="Complexe scolaire Eteelo · Ngaliema", commune="Ngaliema", province="Lukunga", tel="+243814552016",
               titre="Promoteur", eleves=431, arrives=5, partis=20, agents=33, presence=.90, assiduite=.88,
               usd=(17_300, 11_200, 10_270, 4_150), cdf=(3_400_000, 2_200_000, 2_115_000, 735_000),
               reste=(48_390, 2_700_000), solde=(2_310, 573_000), depenses=(1_250, 160_000), a_valider=3,
               reussite=.58, examen=.54, incidents=2, frais_cdf="Frais de bibliothèque"),
    "KI": dict(nom="École primaire Eteelo · Kintambo", commune="Kintambo", province="Lukunga", tel="+243814552017",
               titre="Promoteur", eleves=238, arrives=14, partis=2, agents=17, presence=.97, assiduite=.95,
               usd=(9_600, 6_200, 5_790, 2_360), cdf=(1_700_000, 1_100_000, 976_000, 384_000),
               reste=(10_770, 795_000), solde=(1_680, 400_000), depenses=(520, 70_000), a_valider=0,
               reussite=None, examen=None, incidents=1, frais_cdf="Frais de cantine"),
}
BOUTIQUE = 120                      # dollars vendus à la boutique en décembre, compris dans `usd`
OUVERTURE = (1_000, 300_000)        # ce que contient chaque caisse au matin du 1er décembre
PAIE = "2026-11"
NIVEAUX = ["M1", "M2", "M3", "P1", "P2", "P3", "P4", "P5", "P6", "CTEB7", "CTEB8",
           "HG-SCI-1", "HG-SCI-2", "HG-SCI-3", "HG-SCI-4"]

# Écoles clientes : nom, commune, province, élèves, recouvré en dollars, dernière saisie, dépenses à valider.
# `alerte` : ce qui la met « À surveiller » en plus du taux ; `sigle` est aussi son code d'établissement.
CLIENTES = [
    ("LOS", "Complexe scolaire Losako", "Maluku", "Tshangu", 1060, .47, (10, 12), 4, "caisse"),
    ("BOL", "Complexe scolaire Bolingo", "Masina", "Tshangu", 631, .50, (10, 15), 2, "caisse+incident"),
    ("BES", "École Bonne Espérance", "Makala", "Funa", 520, .50, (10, 13), 3, "incident"),
    ("ESE", "École Esengo", "Matete", "Mont-Amba", 830, .49, (9, 16), 2, ""),
    ("MON", "Institut Moninga", "Kisenso", "Mont-Amba", 297, .42, (11, 2), 1, ""),
    ("SAG", "Complexe scolaire La Sagesse", "Barumbu", "Lukunga", 1050, .55, (11, 4), 2, "caisse"),
    ("LIS", "Complexe scolaire Lisanga", "Kasa-Vubu", "Funa", 958, .81, (11, 8), 2, ""),
    ("NDA", "Complexe scolaire Ndako", "Ngiri-Ngiri", "Funa", 1034, .61, (5, 10), 1, "arret"),
    ("TUY", "Complexe scolaire Tuyambe", "Selembao", "Funa", 420, .62, (11, 0), 1, ""),
    ("MPI", "École Mpiko", "Kimbanseke", "Tshangu", 712, .65, (2, 10), 1, "arret"),
    ("KIM", "Institut Kimia", "Bandalungwa", "Funa", 710, .69, (11, 8), 2, ""),
    ("BOM", "Collège Bomoi", "Gombe", "Lukunga", 673, .66, (10, 21), 1, ""),
    ("MWI", "Complexe scolaire Mwinda", "Kalamu", "Funa", 689, .73, (11, 2), 1, ""),
    ("LUM", "École La Lumière", "Lingwala", "Lukunga", 342, .67, (11, 0), 1, ""),
    ("ETO", "École Les Étoiles", "Mont-Ngafula", "Lukunga", 523, .86, (10, 22), 1, ""),
    ("HIR", "École Les Hirondelles", "Ngaliema", "Lukunga", 449, .68, (11, 4), 1, ""),
    ("BOB", "Institut Boboto", "Ngaba", "Mont-Amba", 294, .77, (10, 21), 1, ""),
    ("MAB", "Institut Mabele", "Nsele", "Tshangu", 205, .78, (11, 5), 1, ""),
    ("ELI", "Institut Elikya", "Lemba", "Mont-Amba", 579, .66, (11, 5), 0, ""),
    ("NKE", "Institut Nkembo", "Ndjili", "Tshangu", 530, .85, (11, 5), 0, "")]
CLIENTES_TOTAUX = dict(decembre=(150_500, 24_555_000), reste=(970_450, 59_695_000), solde=(59_790, 19_722_000),
                       depuis_rentree=159)

NOMS = ("Kabongo Ngalula Kalala Mpiana Mbuyi Tshala Ilunga Mutombo Nsimba Lukusa Bokele Mwepu Kasongo Ngoyi Lokwa "
        "Mayala Tshibangu Kiala Mbala Kanku Mukendi Kabeya Nzuzi Matondo Makiese Ekanga Mosengo Kitenge Banza Omari").split()
POSTS = ("Mwamba Kashala Banza Ilunga Kanku Mbuyi Kasongo Kabeya Luzolo Ntumba Engambe Kalonji Tshiala Mulumba "
         "Bosenge Nzuzi Kitenge Mvuemba Nkosi Lelo Mavungu Okito Lomami Yamba Kapinga").split()
GARCONS = "Exaucé Trésor Daniel Plamedi Josué Samuel Gloire Benjamin Emmanuel Caleb Junior David Nathan Elie".split()
FILLES = "Merveille Grâce Naomie Divine Sarah Esther Rachel Dorcas Ketsia Jemima Ruth Déborah Naomi Bénie".split()


# ── Base, API, horloge ──
def base(requete):
    r = subprocess.run(["docker", "exec", "-i", os.environ["TNRA_PG_CONTENEUR"], "psql", "-v", "ON_ERROR_STOP=1", "-U",
                        os.environ["TNRA_PG_USER"], "-d", BASE, "-Atq"], input=requete, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"SQL : {r.stderr[:900]}\n{requete[:400]}")
    return r.stdout.strip()


def lignes(requete):
    return [ligne.split("|") for ligne in base(requete).splitlines()]


def appel(methode, chemin, corps=None, qui=None):
    donnees = None if corps is None else json.dumps(corps).encode()
    for essai in range(12):
        r = urllib.request.Request(API + chemin, donnees, method=methode, headers={"Content-Type": "application/json"})
        if qui and "jeton" in qui:
            r.add_header("Authorization", f"Bearer {qui['jeton']}")
        elif qui:
            r.add_header("X-Refresh-Token", qui["suite"])
        try:
            with urllib.request.urlopen(r, timeout=300) as rep:
                return json.loads(rep.read() or b"null")
        except urllib.error.HTTPError as e:
            if e.code == 429 and essai < 11:  # quelques connexions par minute seulement
                time.sleep(15)
                continue
            raise RuntimeError(f"{methode} {chemin} -> {e.code} {e.read().decode()[:700]}\n{json.dumps(corps)[:500]}")


def ensemble(geste, choses, fils=4):
    """Les gestes indépendants, quatre à la fois ; le premier échec arrête tout."""
    with ThreadPoolExecutor(fils) as pool:
        return list(pool.map(lambda c: geste(*c) if isinstance(c, tuple) else geste(c), list(choses)))


def regler(jour, heure):
    """Met le serveur et PostgreSQL à cette heure de Kinshasa, et attend qu'ils y soient."""
    h, m = map(int, heure.split(":"))
    cible = datetime(jour.year, jour.month, jour.day, h, m, 2, tzinfo=KIN)
    with open(DECALAGE + ".neuf", "w") as f:
        f.write(str(int(cible.timestamp() - time.time())))
    os.chmod(DECALAGE + ".neuf", 0o644)
    os.replace(DECALAGE + ".neuf", DECALAGE)
    for _ in range(60):
        time.sleep(0.4)
        try:
            with urllib.request.urlopen(API.replace("/api/v1", "/actuator/health"), timeout=30) as rep:
                serveur = datetime.strptime(rep.headers["Date"], "%a, %d %b %Y %H:%M:%S %Z").replace(tzinfo=timezone.utc)
        except urllib.error.HTTPError:  # le saut d'horloge fait perdre au serveur ses connexions : il les rouvre
            continue
        if abs((serveur - cible).total_seconds()) < 30:
            pg = float(base("select extract(epoch from clock_timestamp())"))
            if abs(pg - cible.timestamp()) < 35:
                print(f"— {jour:%d/%m} {heure}", flush=True)
                return
    raise SystemExit("L'horloge ne suit pas : serveur ou PostgreSQL lancé sans horloge.so ?")


def maintenant():
    with open(DECALAGE) as f:
        t = datetime.fromtimestamp(time.time() + int(f.read()), timezone.utc)
    return t.isoformat(timespec="milliseconds").replace("+00:00", "Z")


def ident(cle):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"tnra-multi-ecole/{cle}"))


def a(jour, heure):
    h, m = map(int, heure.split(":"))
    t = datetime(jour.year, jour.month, jour.day, h, m, tzinfo=KIN).astimezone(timezone.utc)
    return t.strftime("%Y-%m-%dT%H:%M:%S.000Z")


def alea(*cle):
    return random.Random("/".join(map(str, cle)))


def partager(total, combien, pas=1, hasard=None):
    """`total` en `combien` parts entières multiples de `pas` (la dernière prend le reste), toutes positives."""
    poids = [(hasard or random).uniform(0.7, 1.3) for _ in range(combien)]
    parts = [max(pas, int(total * p / sum(poids)) // pas * pas) for p in poids]
    parts[-1] += total - sum(parts)
    assert min(parts) > 0 and sum(parts) == total, (total, combien, pas)
    return parts


VERROU = threading.Lock()
SESSIONS = {}


def connexion(email, ecole=None):
    """Une seule connexion par compte ; ses autres écoles s'ouvrent comme dans l'app, par changement d'école."""
    with VERROU:
        if (email, None) not in SESSIONS:
            r = appel("POST", "/auth/login", {"email": email, "password": PASSE})
            SESSIONS[email, None] = {"jeton": r["accessToken"], "suite": r["refreshToken"], "ecole": None,
                                     "id": base(f"select id from app_user where email = '{email}'")}
        if (email, ecole) not in SESSIONS:
            compte = SESSIONS[email, None]
            r = appel("POST", "/auth/switch-school", {"schoolId": ecole}, {"suite": compte["suite"]})
            SESSIONS[email, ecole] = {**compte, "jeton": r["accessToken"], "ecole": ecole}
        return SESSIONS[email, ecole]


def ecole_de(code):
    """La session du promoteur dans une de ses écoles, avec l'année et les classes."""
    ecole, annee = lignes("select s.id, y.id from schools s left join academic_years y on y.school_id = s.id "
                          f"and y.is_current where s.establishment_code = '{code}'")[0]
    return {**connexion(PROMOTEUR, ecole), "annee": annee, "code": code}


# ── Effectifs, tarifs : tout se déduit des totaux ──
def effectifs(code):
    """[(niveau, nombre d'élèves, dont partis)], sans dépendre du serveur."""
    e = ECOLES[code]
    niveaux = NIVEAUX[:9] if code == "KI" else NIVEAUX
    parts, reste = divmod(e["eleves"], len(niveaux))
    n = [parts + (i < reste) for i in range(len(niveaux))]
    partis = [e["partis"] // len(n) + (i < e["partis"] % len(n)) for i in range(len(n))]
    return list(zip(niveaux, n, partis))


def tarifs(actifs, cible, pas):
    """Un prix par niveau, croissant, multiple de `pas`, dont le total sur les élèves actifs vaut `cible`."""
    assert cible % pas == 0
    total = cible // pas
    moyen = total / sum(actifs)
    prix = [round(moyen * (.8 + .4 * i / (len(actifs) - 1))) for i in range(len(actifs))]
    manque = total - sum(p * n for p, n in zip(prix, actifs))
    essais = [(abs(x) + abs(y), i, j, x, y) for i in range(len(actifs)) for j in range(i) for x in range(-60, 61)
              for y, r in [divmod(manque - x * actifs[i], actifs[j])] if r == 0]
    _, i, j, x, y = min(essais)
    prix[i], prix[j] = prix[i] + x, prix[j] + y
    assert min(prix) > 0 and sum(p * n for p, n in zip(prix, actifs)) == total
    return [p * pas for p in prix]


def compte(email, prenom, nom, role, qui):
    if not base(f"select 1 from app_user where email = '{email}'"):
        appel("POST", "/users", {"email": email, "firstName": prenom, "lastName": nom, "password": PASSE, "role": role}, qui)


def creer_ecole(plateforme, code, nom, commune, province, tel, email, prenom, nom_direction):
    if not base(f"select 1 from schools where establishment_code = '{code}'"):
        appel("POST", "/schools", {
            "school": {"name": nom, "country": "RDC", "city": "Kinshasa", "district": province, "municipality": commune,
                       "address": "Avenue du TNRA 1", "phone": tel, "email": courriel(f"ecole.{code.lower()}")},
            "administrator": {"email": email, "firstName": prenom, "lastName": nom_direction, "password": PASSE}}, plateforme)
        base(f"update schools set establishment_code = '{code}' where email = '{courriel(f'ecole.{code.lower()}')}'")
    return base(f"select id from schools where establishment_code = '{code}'")


def parametrer(qui, niveaux, frais):
    """`niveaux` : [(code, classes)]."""
    cycles = defaultdict(list)
    for n, classes in niveaux:
        cycles["MAT" if n[0] == "M" else "PRIM" if n[0] == "P" else "CTEB" if n[0] == "C" else "HG-SCI"].append(
            {"catalogCode": n, "classrooms": classes})
    appel("POST", "/provisioning/apply?dryRun=false", {
        "academicYear": {"name": "2026-2027", "startDate": "2026-09-01T00:00:00Z", "endDate": "2027-07-02T23:59:59Z",
                         "current": True},
        "defaultClassroomsPerLevel": 1, "grilleDifferee": True,
        "cycles": [{"catalogCode": c, "levels": n} for c, n in cycles.items()], "fees": frais}, qui)


# ── 1. Écoles, comptes, structure, élèves ──
def etape_ecoles():
    if base("select count(*) from app_user") != "0":
        raise SystemExit("Jeu déjà en place : repartir d'une base neuve.")
    regler(D(1), "05:00")
    # Le premier compte de la plateforme n'a pas de route : il n'a ni école, ni rattachement.
    base("create extension if not exists pgcrypto")
    base("insert into app_user (id, email, password, first_name, last_name, role, school_id, platform_admin, created_by) "
         f"select '{ident('equipe')}', '{EQUIPE}', '{{bcrypt}}' || crypt($p${PASSE}$p$, gen_salt('bf', 10)), 'Grâce', 'Lukusa', 'DIRECTOR', "
         "id, true, 'SYSTEM' from schools")
    base("drop extension pgcrypto")
    # Les migrations laissent une école vide : l'équipe entre par elle, puis elle disparaît (etape_fin).
    equipe = connexion(EQUIPE)
    groupe = appel("POST", "/platform/school-groups", {"name": "Groupe scolaire Eteelo"}, equipe)["id"]
    ids = {}
    for code, e in ECOLES.items():
        ids[code] = creer_ecole(equipe, code, e["nom"], e["commune"], e["province"], e["tel"], PROMOTEUR, "Junior", "Moke")
        appel("PUT", f"/schools/{ids[code]}/group", {"groupId": groupe}, equipe)
        appel("POST", f"/my-schools/{ids[code]}/members", {"email": PROMOTEUR, "role": "DIRECTOR", "title": e["titre"]}, equipe)
    for code, e in ECOLES.items():
        qui = connexion(PROMOTEUR, ids[code])
        appel("PUT", f"/schools/{ids[code]}/bulletin-identity",
              {"educationProvince": f"Kinshasa-{e['province']}", "headOfSchoolName": "Moke Junior"}, qui)
        rangs = effectifs(code)
        actifs = [n - p for _, n, p in rangs]
        usd = tarifs(actifs, sum(e["usd"]) - BOUTIQUE + e["reste"][0], 1)
        cdf = tarifs(actifs, sum(e["cdf"]) + e["reste"][1], 500)
        frais = [{"feeCode": "TUITION", "code": "MIN2-USD", "label": "Minerval du 2e trimestre", "currency": "USD",
                  "amountInCents": 6_000, "dueAt": "2027-01-15T00:00:00Z", "appliesTo": {"scope": "ALL_OPENED_LEVELS"}}]
        for (niveau, _, _), dollars, francs in zip(rangs, usd, cdf):
            portee = {"scope": "LEVELS", "levelCatalogCodes": [niveau]}
            frais.append({"feeCode": "TUITION", "code": f"MIN1-{niveau}", "label": "Minerval du 1er trimestre", "currency": "USD",
                          "amountInCents": dollars * 100, "dueAt": "2026-10-15T00:00:00Z", "appliesTo": portee})
            frais.append({"feeCode": "DEVELOPMENT", "code": f"FC-{niveau}", "label": e["frais_cdf"], "currency": "CDF",
                          "amountInCents": francs * 100, "dueAt": "2026-11-16T00:00:00Z", "appliesTo": portee})
        parametrer(qui, [(n, math.ceil(combien / 45)) for n, combien, _ in rangs], frais)
        inscrire(ecole_de(code), rangs, e)
        print(code, "prête :", e["eleves"], "élèves", flush=True)
    gombe, limete = ecole_de("GO"), ecole_de("LI")
    compte(courriel("enseignant2"), "Ruth", "Mayala", "TEACHER", gombe)
    compte(courriel("mixte2"), "Céline", "Ilunga", "ACCOUNTANT", gombe)
    compte(courriel("seule"), "Josiane", "Bokele", "SECRETARY", gombe)
    compte(courriel("sans_ecole"), "Alain", "Mukendi", "TEACHER", gombe)
    for email in ("enseignant2", "mixte2"):
        appel("POST", f"/my-schools/{ids['LI']}/members", {"email": courriel(email), "role": "TEACHER", "title": None}, limete)
    base(f"update user_school set enabled = false where user_id = (select id from app_user where email = '{courriel('sans_ecole')}')")


def identite(rang, graine):
    """Un nom par rang ; le rang 0 est le même enfant dans toutes les écoles : l'homonyme des pièges."""
    if rang == 0:
        return "Kabongo", "Mwamba", "Exaucé", "MALE", 15
    h, fille = alea(graine, rang), rang % 2 == 0
    return (h.choice(NOMS), h.choice(POSTS), h.choice(FILLES if fille else GARCONS), "FEMALE" if fille else "MALE",
            h.randrange(365))


def inscrire(qui, rangs, e):
    niveaux = {c: (n, g) for c, n, g in lignes(
        "select l.catalog_level_code, l.id, l.level_group_id from school_levels l join school_level_groups g "
        f"on g.id = l.level_group_id where g.academic_year_id = '{qui['annee']}'")}
    salles = defaultdict(list)
    for salle, niv in lignes(f"select id, school_level_id from classrooms where academic_year_id = '{qui['annee']}' order by name"):
        salles[niv].append(salle)
    liste, rang = [], 0
    for ordre, (niveau, combien, partis) in enumerate(rangs):
        for i in range(combien):
            liste.append((rang, niveau, ordre, i, i >= combien - partis))
            rang += 1
    tardifs = set(alea("tardifs", qui["code"]).sample([x[0] for x in liste if not x[4]], e["arrives"]))

    def un(rang, niveau, ordre, i, parti):
        nom, post, prenom, genre, jour = identite(rang, qui["code"])
        eleve, inscription = ident(f"{qui['code']}/eleve/{rang}"), ident(f"{qui['code']}/inscription/{rang}")
        niv, cycle = niveaux[niveau]
        ne = str(date(2023 - ordre, 1, 1) + timedelta(days=jour))
        le = RENTREE + timedelta(days=3 + rang % 40) if rang in tardifs else RENTREE
        commun = {"firstName": prenom, "lastName": nom, "surname": post, "dateOfBirth": ne, "gender": genre}
        appel("POST", "/sync/enrollments", {
            "authorId": qui["id"], "parents": [],
            "enrollment": {"id": inscription, "studentId": eleve, "schoolLevelId": niv, "schoolLevelGroupId": cycle,
                           "academicYearId": qui["annee"], "enrollmentType": "NEW_ENROLLMENT", "status": "COMPLETED",
                           "enrollmentDate": str(le), **commun},
            "student": {"id": eleve, "birthPlace": "Kinshasa", "nationality": "Congolaise", "city": "Kinshasa",
                        "district": "Lukunga", "municipality": "Gombe", "neighborhood": "Batetela",
                        "address": "Avenue du TNRA 2", "schoolLevelId": niv, "schoolLevelGroupId": cycle,
                        "confirmedNotDuplicate": True, **commun}}, qui)
        return eleve, inscription, salles[niv][i % len(salles[niv])], parti
    en_masse(qui, [x for x in liste if x[0] and x[0] not in tardifs], niveaux, salles)
    faits = ensemble(un, [x for x in liste if not x[0] or x[0] in tardifs])
    places = {e for e, in lignes(f"select student_id from classroom_members where academic_year_id = '{qui['annee']}'")}
    ensemble(lambda eleve, inscription, salle, parti: appel(
        "POST", f"/classrooms/{salle}/members", {"enrollmentId": inscription}, qui), [f for f in faits if f[0] not in places], 1)  # deux à la fois : 500
    faits += [(None, ident(f"{qui['code']}/inscription/{x[0]}"), None, True) for x in liste if x[0] and x[4]]
    ensemble(lambda eleve, inscription, salle, parti: appel("POST", "/sync/enrollment-suspensions", {
        "authorId": qui["id"], "suspension": {"id": ident(f"depart/{inscription}"), "enrollmentId": inscription,
                                              "suspendedAt": a(date(2026, 10, 5), "09:00"), "reason": "FAMILY"}}, qui),
             [f for f in faits if f[3]], 1)


def valeurs(rangees):
    return ",\n".join("(" + ",".join("null" if v is None else str(v) if isinstance(v, int) else "'" + str(v).replace("'", "''") + "'"
                                     for v in rangee) + ")" for rangee in rangees)


def en_masse(qui, liste, niveaux, salles):
    """Les élèves de la rentrée : élève, inscription, place en classe, et une créance par tarif de leur niveau."""
    rangees = []
    for rang, niveau, ordre, i, _ in liste:
        nom, post, prenom, genre, jour = identite(rang, qui["code"])
        niv, cycle = niveaux[niveau]
        rangees.append((ident(f"{qui['code']}/eleve/{rang}"), ident(f"{qui['code']}/inscription/{rang}"), nom.upper(), post.upper(),
                        prenom.upper(), genre, date(2023 - ordre, 1, 1) + timedelta(days=jour), niv, cycle, salles[niv][i % len(salles[niv])],
                        f"{qui['code']}-{niveau}-{900000 + rang}", f"TNRA-{qui['code']}-{rang}"))
    base(f"""begin;
create temp table e as select id::uuid, ins::uuid, nom, post, prenom, genre, ne::date, niv::uuid, gid::uuid, salle::uuid, matricule, code
  from (values {valeurs(rangees)}) v(id, ins, nom, post, prenom, genre, ne, niv, gid, salle, matricule, code);
{ELEVES_SQL.format(annee=qui['annee'], ecole=qui['ecole'], le="date '2026-09-01'")}
insert into student_charges (student_id, academic_year_id, school_level_id, school_level_group_id, fee_code, fee_tariff_id,
                             expected_amount_in_cents, gross_amount_in_cents, amount_paid_in_cents, currency, status, created_at, created_by,
                             version, label, due_at, school_id)
select e.id, '{qui['annee']}', niv, gid, t.fee_code, t.id, t.amount_in_cents, t.amount_in_cents, 0, t.currency, 'DUE', now(), 'tnra', 0, t.label,
       t.due_at, '{qui['ecole']}'
  from e join fee_tariffs t on t.school_level_id = e.niv;
commit;""")


# Depuis une table temporaire `e` : id, ins, nom, post, prenom, genre, ne, niv, gid, salle, matricule, code.
ELEVES_SQL = """
insert into students (id, created_at, created_by, matriculation_number, first_name, last_name, surname, gender, date_of_birth, birth_place,
                      nationality, city, district, municipality, neighborhood, address, school_level_id, school_level_group_id, school_id)
select id, now(), 'tnra', matricule, prenom, nom, post, genre, ne, 'Kinshasa', 'Congolaise', 'Kinshasa', 'Lukunga', 'Gombe', 'Batetela',
       'Avenue du TNRA 2', niv, gid, '{ecole}' from e;
insert into enrollments (id, student_id, school_level_id, school_level_group_id, academic_year_id, status, enrollment_code, enrollment_date,
                         first_name, last_name, surname, date_of_birth, gender, enrollment_type, school_id, created_at, created_by)
select ins, id, niv, gid, '{annee}', 'COMPLETED', code, {le}, prenom, nom, post, ne, genre, 'NEW_ENROLLMENT', '{ecole}', now(), 'tnra' from e;
insert into classroom_members (created_at, created_by, student_id, classroom_id, academic_year_id, student_first_name, student_last_name,
                               student_middle_name, student_gender, version, status, school_id)
select now(), 'tnra', id, salle, '{annee}', prenom, nom, post, genre, 0, 'ACTIVE', '{ecole}' from e;"""


# ── 2. De septembre à novembre : versements, agents, paie ──
class Guichet:
    """Les créances échues d'une école ; chaque versement en éteint un morceau, jamais plus que le dû."""

    def __init__(self, qui):
        self.qui, self.h = qui, alea("guichet", qui["code"])
        self.reste, self.creance = {"USD": {}, "CDF": {}}, {}
        partis = {e for e, in lignes("select e.student_id from enrollment_suspensions s join enrollments e on e.id = s.enrollment_id "
                                     f"where e.academic_year_id = '{qui['annee']}'")}
        self.classe = dict(lignes("select student_id, classroom_id from classroom_members where status = 'ACTIVE' "
                                  f"and academic_year_id = '{qui['annee']}'"))
        for eleve, devise, creance, code, tarif, libelle, reste in lignes(
                "select student_id, currency, id, fee_code, fee_tariff_id, label, (expected_amount_in_cents - amount_paid_in_cents) / 100 "
                f"from student_charges where academic_year_id = '{qui['annee']}' and due_at < '2026-12-01' order by student_id, id"):
            if eleve not in partis:
                self.reste[devise][eleve], self.creance[devise, eleve] = int(reste), (creance, code, tarif, libelle)
        # Une famille sur huit n'a encore rien payé, une sur quatre paie tout de suite : l'écran a tous les cas.
        self.ordre = {d: self.h.sample(sorted(r), len(r)) for d, r in self.reste.items()}
        self.sourds = {d: set(o[:len(o) // 8]) for d, o in self.ordre.items()}

    def prevoir(self, devise, montant, jours):
        """[(élève, devise, montant, instant)] pour ce total."""
        pas, grand = (5, 90) if devise == "USD" else (500, 16_000)
        restes, sortie = self.reste[devise], []
        while montant:
            payeurs = [e for e in self.ordre[devise] if restes[e] and e not in self.sourds[devise]] \
                or [e for e in self.ordre[devise] if restes[e]]
            for eleve in payeurs:
                if not montant:
                    break
                part = restes[eleve] if self.h.random() < .25 else self.h.randrange(pas, grand + 1, pas)
                part = min(part, restes[eleve], montant)
                restes[eleve] -= part
                montant -= part
                jour = self.h.choice(jours)
                sortie.append((eleve, devise, part, a(jour, f"{self.h.randrange(8, 10 if jour == JOUR_DIT else 12)}:{self.h.randrange(60):02}")))
        return sortie

    def verser(self, eleve, devise, montant, quand):
        creance, code, tarif, libelle = self.creance[devise, eleve]
        cle = f"{creance}/{quand}/{montant}/{uuid.uuid4()}"
        appel("POST", "/sync/payments", {
            "payment": {"id": ident(f"versement/{cle}"), "studentId": eleve, "academicYearId": self.qui["annee"],
                        "classroomId": self.classe[eleve], "amounts": [{"amountInCents": montant * 100, "currency": devise}],
                        "method": "CASH", "paidAt": quand},
            "allocations": [{"id": ident(f"imputation/{cle}"), "studentChargeId": creance, "feeTariffId": tarif, "feeCode": code,
                             "studentChargeLabel": libelle, "amountInCents": montant * 100, "currency": devise}],
            "authorId": self.qui["id"]}, self.qui)


    def verser_en_masse(self, plan):
        rangees = []
        for n, (eleve, devise, montant, quand) in enumerate(plan):
            creance, code, _, libelle = self.creance[devise, eleve]
            rangees.append((ident(f"{self.qui['code']}/passe/{n}"), eleve, self.classe[eleve], quand, creance, code, libelle, montant * 100, devise))
        base(f"""begin;
create temp table v as select id::uuid, eleve::uuid, salle::uuid, quand::timestamptz, creance::uuid, code, libelle, montant::bigint, devise
  from (values {valeurs(rangees)}) x(id, eleve, salle, quand, creance, code, libelle, montant, devise);
{VERSEMENTS_SQL.format(annee=self.qui['annee'], ecole=self.qui['ecole'])}
update student_charges c set amount_paid_in_cents = p.total, status = case when p.total < c.expected_amount_in_cents then 'PARTIAL' else 'PAID' end
  from (select creance, sum(montant) total from v group by 1) p where p.creance = c.id;
commit;""")


# Depuis une table temporaire `v` : id, eleve, salle, quand, creance, code, libelle, montant (centimes), devise.
VERSEMENTS_SQL = """
insert into payments (id, student_id, academic_year_id, classroom_id, method, created_by, paid_at, created_at, version, school_id)
select id, eleve, '{annee}', salle, 'CASH', 'tnra', quand, quand, 0, '{ecole}' from v;
insert into payment_allocations (payment_id, student_charge_id, fee_code, amount_in_cents, currency, created_at, student_charge_label, school_id, created_by)
select id, creance, code, montant, devise, quand, libelle, '{ecole}', 'tnra' from v;
insert into payment_tenders (school_id, payment_id, amount_in_cents, currency, rate, pivot_currency, created_by, source)
select '{ecole}', id, montant, devise, 1, devise, 'tnra', 'DERIVED' from v;"""


def jours_du_mois(mois):
    debut = date(2026, mois, 1)
    return [j for j in (debut + timedelta(days=i) for i in range(31)) if j.month == mois and j.weekday() != 6]


FONCTIONS = [("ENSEIGNANT", "Enseignant titulaire", 260), ("ENSEIGNANT", "Enseignant de cours", 230),
             ("ADMINISTRATIF", "Secrétaire", 240), ("APPUI", "Sentinelle", 130), ("ENSEIGNANT", "Enseignant titulaire", 250)]


def agents(qui, combien):
    def un(i):
        nom, post, prenom, genre, jour = identite(1000 + i, "agent" + qui["code"])
        categorie, fonction, salaire = FONCTIONS[i % len(FONCTIONS)]
        agent, entree = ident(f"{qui['code']}/agent/{i}"), date(2024, 9, 2)
        appel("POST", "/sync/staff-members", {"authorId": qui["id"], "staffMember": {
            "id": agent, "lastName": nom.upper(), "middleName": post.upper(), "firstName": prenom.upper(),
            "sex": "F" if genre == "FEMALE" else "M", "phoneNumber": f"+24382{list(ECOLES).index(qui['code'])}{i:06}",
            "city": "Kinshasa", "district": "Lukunga", "municipality": "Lingwala", "neighborhood": "Lokole",
            "category": categorie, "jobTitle": fonction, "entryDate": str(entree), "branches": [], "diplomas": [],
            "clientUpdatedAt": a(entree, "09:00")}}, qui)
        appel("POST", f"/sync/staff-members/{agent}/contracts", {"authorId": qui["id"], "contract": {
            "id": ident(f"{qui['code']}/contrat/{i}"), "effectiveFrom": str(entree), "recordedAt": a(entree, "09:00"),
            "kind": "PERMANENT", "amountInCents": salaire * 100, "currency": "USD"}}, qui)
    ensemble(un, range(combien))


def paie_de_novembre(qui, versee):
    appel("POST", "/sync/staff-attendance-locks", {
        "gestureId": ident(f"{qui['code']}/clore-novembre"), "gesture": "CLOSE_MONTH", "date": "2026-11-01",
        "clientRecordedAt": maintenant(), "authorId": qui["id"]}, qui)
    for geste in ("SUBMIT", "VALIDATE"):
        livre = appel("GET", f"/hr/payrolls/{PAIE}/preview", qui=qui)
        appel("POST", "/sync/payroll-gestures", {"authorId": qui["id"], "gesture": {
            "gestureId": ident(f"{qui['code']}/paie/{geste}"), "month": PAIE, "kind": geste, "expected": livre["fingerprint"],
            "clientRecordedAt": maintenant()}}, qui)
    if versee:  # par la banque : la caisse n'en voit rien
        quand = maintenant()
        ensemble(lambda ligne: appel("POST", "/sync/payroll-disbursements", {"authorId": qui["id"], "disbursement": {
            "id": ident(f"{qui['code']}/salaire/{ligne['staffMemberId']}"), "month": PAIE, "staffMemberId": ligne["staffMemberId"],
            "validationGestureId": ident(f"{qui['code']}/paie/VALIDATE"), "amountInCents": ligne["netInCents"],
            "currency": ligne["currency"], "mode": "BANK", "bankName": "Rawbank", "bankAccount": "0010-TNRA",
            "reference": "VIR-NOV", "signedRegister": False, "paidAt": quand}}, qui), livre["lines"])


def etape_passe():
    regler(D(1), "05:30")
    for code, e in ECOLES.items():
        qui = ecole_de(code)
        guichet = Guichet(qui)
        plan = [v for i, mois in enumerate((9, 10, 11)) for d in ("USD", "CDF")
                for v in guichet.prevoir(d, e[d.lower()][i], jours_du_mois(mois))]
        guichet.verser_en_masse(sorted(plan, key=lambda v: v[3]))
        agents(qui, e["agents"])
        paie_de_novembre(qui, code != "NG")
        print(code, len(plan), "versements,", e["agents"], "agents, paie de novembre", flush=True)


# ── 3. Notes du primaire : P1, P2 scellées, examen du premier trimestre en cours ──
def cours_de(rubriques):
    for r in rubriques or []:
        yield from r.get("cours") or []
        yield from cours_de(r.get("sousRubriques"))


def noter(qui, colonnes, part=1.0):
    """Remplit les colonnes désignées (« sousPeriodeId » ou « periodeScolaireId », rang) du primaire. Les élèves en
    réussite sont tirés sur toute l'école, pour que le taux tombe juste ; `part` : cases remplies."""
    salles = [s for s, in lignes("select c.id from classrooms c join school_levels l on l.id = c.school_level_id "
                                 f"where c.academic_year_id = '{qui['annee']}' and l.catalog_level_code like 'P%' order by c.name")]
    vues = ensemble(lambda s: appel("GET", f"/academics/cotes?classroomId={s}", qui=qui), salles)
    eleves = sorted(e["studentId"] for v in vues for e in v["eleves"])
    h = alea("notes", qui["code"])
    forts = set(h.sample(eleves, round(len(eleves) * (ECOLES[qui["code"]]["reussite"] or .7))))
    cases = []
    for v in vues:
        periodes = sorted(v["periodes"], key=lambda p: p["ordre"])
        sous = [s for p in periodes for s in sorted(p["sousPeriodes"], key=lambda s: s["ordre"])]
        for cle, rang in colonnes:
            colonne, maximum = (sous[rang]["id"], "maxJournalier") if cle == "sousPeriodeId" else (periodes[rang]["id"], "maxExamen")
            for c in cours_de(v["rubriques"]):
                m = c[maximum]
                if m:
                    cases += [(e["studentId"], c["coursId"], cle, colonne,
                               math.ceil(m * h.uniform(.55, .92)) if e["studentId"] in forts else math.floor(m * h.uniform(.25, .45)))
                              for e in v["eleves"]]
    gardees = cases if part == 1 else h.sample(cases, round(len(cases) * part))
    quand = maintenant()
    lots = [gardees[i:i + 200] for i in range(0, len(gardees), 200)]

    def envoyer(lot):
        r = appel("POST", "/sync/academics/cotes", {"authorId": qui["id"], "cotes": [
            {"studentId": s, "coursId": c, cle: col, "valeur": val, "updatedAt": quand} for s, c, cle, col, val in lot]}, qui)
        refus = [x for x in r["results"] if x.get("reason")]
        assert not refus, refus[:2]
    ensemble(lambda i: envoyer(lots[i]), range(len(lots)), 2)
    return len(gardees)


def sceller(qui, rang):
    cible = f"TRIMESTER:SOUS_PERIODE:{rang}"
    page = appel("GET", f"/academics/tableau-de-bord/cloture?academicYearId={qui['annee']}", qui=qui)
    ligne = next(x for x in page["lignes"] if x["cibleKey"] == cible)
    tache = appel("POST", "/academics/tableau-de-bord/cloturer", {
        "academicYearId": qui["annee"], "cibleKey": cible, "elevesSansNoteVus": ligne["elevesSansNote"],
        "gesteId": ident(f"{qui['code']}/sceller/{rang}")}, qui)
    while not tache["termineLe"]:
        time.sleep(2)
        tache = appel("GET", f"/academics/tableau-de-bord/clotures/{tache['tacheId']}", qui=qui)
    assert not tache["erreur"] and not tache["refusees"], tache
    print("  ", qui["code"], cible, tache["scellees"], "classes scellées", flush=True)


def etape_notes():
    regler(D(1), "06:15")

    def une(code):
        qui = ecole_de(code)
        salles = [s for s, in lignes("select c.id from classrooms c join school_levels l on l.id = c.school_level_id "
                                     f"where c.academic_year_id = '{qui['annee']}' and l.catalog_level_code like 'P%'")]
        for salle in salles:
            grille = appel("GET", f"/provisioning/classrooms/{salle}/grille", qui=qui)
            if grille["status"] != "ASSIGNED":
                appel("PUT", f"/provisioning/classrooms/{salle}/grille", {"grilleId": grille["proposed"]["grilleId"]}, qui)
        if code == "KI":  # P1 complète, rien de scellé : « bulletins prêts »
            print(code, noter(qui, [("sousPeriodeId", 0)]), "cotes", flush=True)
            return
        print(code, noter(qui, [("sousPeriodeId", 0), ("sousPeriodeId", 1)]), "cotes", flush=True)
        sceller(qui, 1)
        sceller(qui, 2)
        print(code, noter(qui, [("periodeScolaireId", 0)], ECOLES[code]["examen"]), "cotes d'examen", flush=True)
    ensemble(une, ECOLES)


# ── 4. Décembre, jour par jour ──
SORTIES = [("Carburant du groupe électrogène", "CARBURANT"), ("Craies et cahiers de préparation", "FOURNITURES"),
           ("Réparation des bancs", "ENTRETIEN"), ("Facture d’eau et d’électricité", "ELECTRICITE")]


def demander(qui, intitule, type_, devise, montant, quand, cle, payer=True):
    ici = ident(f"{qui['code']}/depense/{cle}")
    genre = base(f"select id from expense_types where school_id = '{qui['ecole']}' and code = '{type_}'")
    appel("POST", "/sync/expenses", {"authorId": qui["id"], "expense": {
        "id": ici, "typeId": genre, "title": intitule, "description": "Besoin de l’école", "currency": devise,
        "amountInCents": montant * 100, "expenseDate": quand[:10], "fundingSource": "CASH", "clientUpdatedAt": quand}}, qui)
    for chemin, corps in ((("decision", {"action": "APPROVE"}), ("payment", {"fundingSource": "CASH"})) if payer else ()):
        appel("POST", f"/sync/expenses/{ici}/{chemin}", {
            "decidedAt": quand, "message": {"id": ident(f"{ici}/{chemin}")}, "authorId": qui["id"], **corps}, qui)


def incident(qui, rang, jour, gravite, titre, statut="OPEN", sanction=None):
    eleve = base(f"select student_id from classroom_members where academic_year_id = '{qui['annee']}' and status = 'ACTIVE' "
                 f"order by student_id offset {rang} limit 1")
    appel("POST", "/sync/disciplinary-cases", {"authorId": qui["id"], "comments": [], "case": {
        "id": ident(f"{qui['code']}/incident/{rang}"), "studentId": eleve, "academicYearId": qui["annee"],
        "category": "FIGHTING" if gravite == "SERIOUS" else "LATENESS", "severity": gravite, "title": titre, "content": titre,
        "disciplinaryCaseDate": str(jour), "status": statut, "sanction": sanction, "clientUpdatedAt": a(jour, "11:00")}}, qui)


def clore(qui, jour, devises=("USD", "CDF")):
    fiche = appel("GET", f"/treasury/days/{jour}", qui=qui)
    for r in fiche["registers"]:
        devise = r["register"]["currency"]
        if devise in devises:
            appel("POST", f"/treasury/days/{jour}/closures", {
                "id": ident(f"{qui['code']}/cloture/{jour}/{devise}"), "registerId": r["register"]["id"], "matches": True,
                "shownExpectedInCents": r["expectedInCents"]}, qui)


def ouvrir_caisse(qui, devise, montant):
    appel("POST", "/treasury/cash-registers", {"currency": devise, "openingAmountInCents": montant * 100}, qui)


def absences(qui, jours, taux, quoi):
    """{jour: rangs absents}, le nombre d'absences étant le plus proche du taux sur la période."""
    cases = [(j, x) for j in jours for x in quoi]
    absents = defaultdict(set)
    for j, x in alea("absences", qui["code"], len(quoi)).sample(cases, round(len(cases) * (1 - taux))):
        absents[j].add(x)
    return absents


class Decembre:
    def __init__(self, code):
        e = ECOLES[code]
        self.e, self.qui = e, ecole_de(code)
        qui, h = self.qui, alea("decembre", code)
        guichet = Guichet(qui)
        self.guichet = guichet
        self.versements = defaultdict(list)
        for d in ("USD", "CDF"):
            total = e[d.lower()][3] - (BOUTIQUE if d == "USD" else 0)
            for jour, part in zip(CAISSE, partager(total, len(CAISSE), 5 if d == "USD" else 500, h)):
                self.versements[jour] += guichet.prevoir(d, part, [jour])
        # Ce qui sort : les dépenses du mois, et le reste à la banque, pour finir au solde voulu.
        self.sorties = defaultdict(list)
        for i, d in enumerate(("USD", "CDF")):
            depense, sorti = e["depenses"][i], OUVERTURE[i] + e[d.lower()][3] - e["solde"][i]
            pas = 5 if d == "USD" else 500
            assert sorti > depense, (code, d, sorti, depense)
            for (intitule, type_), jour, part in zip(SORTIES, (D(2), D(4), D(8), D(10)), partager(depense, 4, pas, h)):
                self.sorties[jour].append((intitule, type_, d, part))
            for jour, part in zip((D(5), D(9), D(10)), partager(sorti - depense, 3, pas, h)):
                self.sorties[jour].append(("Dépôt à la banque", "BANK_DEPOSIT", d, part))
        self.salles = defaultdict(list)
        for salle, eleve in lignes("select classroom_id, student_id from classroom_members where status = 'ACTIVE' "
                                   f"and academic_year_id = '{qui['annee']}' order by classroom_id, student_id"):
            self.salles[salle].append(eleve)
        self.absents = absences(qui, CLASSE, e["assiduite"], sorted(x for s in self.salles.values() for x in s))
        self.manquants = absences(qui, CLASSE[:-1], e["presence"], range(e["agents"]))

    def matin(self):
        for i, d in enumerate(("USD", "CDF")):
            ouvrir_caisse(self.qui, d, OUVERTURE[i])
        self.article = appel("POST", "/boutique/articles", {
            "academicYearId": self.qui["annee"], "label": "Kit de rentrée", "family": "FOURNITURES", "currency": "USD",
            "active": True, "pricingMode": "PRIX_UNIQUE", "unitPriceInCents": 2000, "levelPrices": None,
            "stockTracked": False, "sizeScheme": "NONE", "alertThreshold": 0}, self.qui)["id"]

    def appel_du_jour(self, jour):
        """Les élèves de chaque classe, puis les agents (sauf aujourd'hui, pas encore pointés)."""
        qui = self.qui

        def classe(salle):
            appel("POST", "/sync/attendance", {
                "authorId": qui["id"],
                "session": {"id": ident(f"appel/{salle}/{jour}"), "classroomId": salle, "attendanceDate": str(jour),
                            "academicYearId": qui["annee"], "takenAt": a(jour, "07:45"), "takenBy": "Moke Junior",
                            "updatedAt": a(jour, "07:45")},
                "absences": [{"id": ident(f"absent/{e}/{jour}"), "studentId": e, "status": "ABSENT", "updatedAt": a(jour, "07:45")}
                             for e in self.salles[salle] if e in self.absents[jour]]}, qui)
        ensemble(classe, sorted(self.salles))
        if jour == JOUR_DIT:
            return

        def pointer(i):
            agent, absent = ident(f"{qui['code']}/agent/{i}"), i in self.manquants[jour]
            appel("POST", "/sync/staff-attendance", {"authorId": qui["id"], "staffAttendance": {
                "id": str(uuid.uuid5(uuid.UUID(agent), f"attendance:{jour}")), "staffMemberId": agent, "workDate": str(jour),
                "status": "ABSENT" if absent else "PRESENT", "arrivalTime": None if absent else "07:20",
                "justificationReason": "MALADIE" if absent else None, "clientUpdatedAt": a(jour, "08:00")}}, qui)
        ensemble(pointer, range(self.e["agents"]))

    def argent(self, jour):
        ensemble(self.guichet.verser, self.versements[jour])
        if jour in CAISSE[:BOUTIQUE // 20]:
            eleve = sorted(self.guichet.classe)[jour.day]
            niveau = base(f"select school_level_id from classrooms where id = '{self.guichet.classe[eleve]}'")
            cle = ident(f"{self.qui['code']}/vente/{jour}")
            appel("POST", "/sync/boutique/sales", {
                "sale": {"id": cle, "academicYearId": self.qui["annee"], "saleContract": 2, "soldAt": a(jour, "11:40"),
                         "sentAt": maintenant(), "amounts": [{"amountInCents": 2000, "currency": "USD"}],
                         "tenders": [{"amountInCents": 2000, "currency": "USD"}]},
                "authorId": self.qui["id"],
                "lines": [{"id": ident(f"{cle}/ligne"), "articleId": self.article, "beneficiaryStudentId": eleve,
                           "schoolLevelId": niveau, "size": None, "quantity": 1, "unitPriceInCents": 2000,
                           "lineTotalInCents": 2000, "currency": "USD", "deliveredQuantity": 1}]}, self.qui)
        for i, (intitule, type_, devise, montant) in enumerate(self.sorties[jour]):
            demander(self.qui, intitule, type_, devise, montant, a(jour, "11:50"), f"{jour}/{i}")


def etape_decembre():
    regler(D(1), "06:45")
    ecoles = {code: Decembre(code) for code in ECOLES}
    for x in ecoles.values():
        x.matin()
    for jour in CAISSE:
        aujourdhui = jour == JOUR_DIT
        regler(jour, "09:50" if aujourdhui else "12:05")
        for code, x in ecoles.items():
            if jour in CLASSE:
                x.appel_du_jour(jour)
            x.argent(jour)
            if jour == D(9):
                for i in range(x.e["incidents"] - (code == "LI")):
                    incident(x.qui, 3 + i, D(2 + i), "MINOR", "Retards répétés", "RESOLVED", "ORAL_WARNING")
                if code == "LI":
                    incident(x.qui, 30, jour, "SERIOUS", "Bagarre dans la cour")
            if jour == D(10):
                for i in range(x.e["a_valider"]):
                    intitule, type_ = SORTIES[i % 4]
                    demander(x.qui, intitule, type_, "USD", 60 + 15 * i, a(jour, "11:55"), f"attente/{i}", payer=False)
        if jour == D(10):
            clientes_du_jour()
        if not aujourdhui:
            regler(jour, "18:06")
            for code, x in ecoles.items():
                clore(x.qui, jour, ("CDF",) if code == "LI" and jour == D(10) else ("USD", "CDF"))
            if jour == D(10):
                clientes_du_soir()


# ── 5. Écoles clientes : structure par l'API, volumes en base ──
def direction(code):
    nom, post, prenom, _, _ = identite(1, "direction" + code)
    return ("Paul", "Kitenge Banza") if code == "LOS" else (prenom, f"{nom} {post}")


def session_cliente(code):
    ecole, annee = lignes("select s.id, y.id from schools s join academic_years y on y.school_id = s.id and y.is_current "
                          f"where s.establishment_code = '{code}'")[0]
    return {**connexion(EQUIPE, ecole), "annee": annee, "code": code}


def au_prorata(total, poids, pas=1):
    """`total` réparti selon `poids`, en multiples de `pas`, sans rien perdre."""
    cumul, avant, parts = 0, 0, []
    for p in poids:
        cumul += p
        ici = round(total * cumul / sum(poids) / pas) * pas
        parts.append(ici - avant)
        avant = ici
    parts[-1] += total - avant
    return parts


def etape_clientes():
    regler(D(1), "06:30")
    equipe = connexion(EQUIPE)
    tailles = [c[4] for c in CLIENTES]
    taux = {"USD": [c[5] for c in CLIENTES], "CDF": [min(.93, c[5] + .08) for c in CLIENTES]}
    argent = {d: list(zip(au_prorata(CLIENTES_TOTAUX["reste"][i], [n * (1 - t) for n, t in zip(tailles, taux[d])], pas),
                          au_prorata(CLIENTES_TOTAUX["decembre"][i], tailles, pas)))
              for i, (d, pas) in enumerate((("USD", 1), ("CDF", 500)))}
    arrives = au_prorata(CLIENTES_TOTAUX["depuis_rentree"], tailles)
    niveaux = NIVEAUX[3:11]
    for i, (code, nom, commune, province, eleves, _, derniere, _, _) in enumerate(CLIENTES):
        prenom, famille = direction(code)
        email = courriel("temoin") if code == "LOS" else courriel(f"direction.{code.lower()}")
        ecole = creer_ecole(equipe, code, nom, commune, province, "+243824379289" if code == "LOS" else f"+2438243700{i:02}",
                            email, prenom, famille)
        qui = connexion(EQUIPE, ecole)
        appel("PUT", f"/schools/{ecole}/bulletin-identity",
              {"educationProvince": f"Kinshasa-{province}", "headOfSchoolName": f"{famille} {prenom}"}, qui)
        parametrer(qui, [(n, math.ceil(eleves / 8 / 45)) for n in niveaux], [])
        annee = base(f"select id from academic_years where school_id = '{ecole}' and is_current")
        remplir_cliente(code, ecole, annee, eleves, arrives[i], derniere,
                        {d: (*argent[d][i], taux[d][i]) for d in argent})
        print(code, eleves, "élèves", flush=True)


def remplir_cliente(code, ecole, annee, eleves, arrives, derniere, argent):
    """Élèves, classes, créances, versements, agents, appels. Le total de chaque mois est exact : la part du k-ième
    élève est la différence de deux cumuls arrondis."""
    tableau = lambda mots: "array[" + ",".join(f"'{m}'" for m in mots) + "]"
    cle = lambda quoi: f"uuid_generate_v5(uuid_ns_url(), 'tnra-multi-ecole/{code}/{quoi}/' || i)"
    part = lambda total, pas: f"(round({total}::numeric * i / {eleves} / {pas}) - round({total}::numeric * (i - 1) / {eleves} / {pas})) * {pas}"
    ordres = [f"""
create temp table e as
select i, {cle('eleve')} id, {cle('inscription')} ins, c.id salle, c.school_level_id niv, c.gid,
       upper(({tableau(NOMS)})[1 + (i * 7) % {len(NOMS)}]) nom, upper(({tableau(POSTS)})[1 + (i * 11 + i / 30) % {len(POSTS)}]) post,
       case when i % 2 = 0 then ({tableau(FILLES)})[1 + (i / 2) % {len(FILLES)}] else ({tableau(GARCONS)})[1 + (i / 2) % {len(GARCONS)}] end prenom,
       case when i % 2 = 0 then 'FEMALE' else 'MALE' end genre, date '2012-01-01' + i * 2 ne,
       '{code}-' || lpad(i::text, 6, '0') matricule, 'TNRA-{code}-' || i code, i code_rang
  from generate_series(1, {eleves}) i
  join (select c.id, c.school_level_id, l.level_group_id gid, row_number() over (order by l.catalog_level_code, c.name) - 1 k, count(*) over () nb
          from classrooms c join school_levels l on l.id = c.school_level_id where c.academic_year_id = '{annee}') c on c.k = i % c.nb;
{ELEVES_SQL.format(annee=annee, ecole=ecole, le=f"date '2026-09-01' + case when code_rang <= {arrives} then 10 + code_rang else 0 end")}
insert into staff_members (id, school_id, staff_number, last_name, middle_name, first_name, sex, phone_number, city, district, municipality,
                           neighborhood, category, job_title, entry_date, created_at, created_by)
select {cle('agent')}, '{ecole}', '{code}-AG-' || lpad(i::text, 4, '0'), upper(({tableau(NOMS)})[1 + (i * 3) % {len(NOMS)}]),
       upper(({tableau(POSTS)})[1 + i % {len(POSTS)}]), ({tableau(GARCONS)})[1 + i % {len(GARCONS)}], 'M', '+24385' || lpad(i::text, 7, '0'),
       'Kinshasa', 'Lukunga', 'Lingwala', 'Lokole', 'ENSEIGNANT', 'Enseignant titulaire', date '2024-09-02', now(), 'tnra'
  from generate_series(1, {80 if code == 'LOS' else max(6, round(eleves / 13.5))}) i;
insert into activity_log (id, occurred_at, request_id, actor_id, actor_label, source, school_id, kind, code, outcome, http_status)
select gen_random_uuid(), '{a(D(derniere[0]), f'{derniere[1]:02}:05')}', gen_random_uuid(), user_id, 'direction', 'SYNC', '{ecole}',
       'REQUEST', 'POST /api/v1/sync/attendance', 'OK', 200 from user_school where school_id = '{ecole}' and role = 'DIRECTOR' limit 1;"""]
    for devise, (reste, decembre, taux) in argent.items():
        pas, code_frais, libelle, du_le = (1, "TUITION", "Minerval du 1er trimestre", "2026-10-15") if devise == "USD" \
            else (500, "DEVELOPMENT", "Frais de fonctionnement", "2026-11-16")
        du = round(reste / (1 - taux) / pas) * pas
        avant = au_prorata(du - reste - decembre, (.44, .29, .27), pas)
        assert min(avant) > 0, (code, devise, avant)
        ordres.append(f"""
create temp table c_{devise} as select e.*, {cle('creance' + devise)} creance, {part(du, pas)} du from e;
create temp table v_{devise} as
select c.*, m.mois, m.debut + (((i * 13) % m.jours) || ' days')::interval + interval '9 hours' quand, m.paye,
       uuid_generate_v5(uuid_ns_url(), 'tnra-multi-ecole/{code}/versement{devise}/' || m.mois || '/' || i) versement
  from c_{devise} c cross join lateral (values {", ".join(
            f"({mois}, timestamptz '2026-{mois:02}-01 00:00+01', {jours}, {part(total, pas)})"
            for mois, jours, total in ((9, 30, avant[0]), (10, 31, avant[1]), (11, 30, avant[2]), (12, 10, decembre)))}) m(mois, debut, jours, paye)
 where m.paye > 0;
insert into student_charges (id, student_id, academic_year_id, school_level_id, school_level_group_id, fee_code, expected_amount_in_cents,
                             gross_amount_in_cents, amount_paid_in_cents, currency, status, created_at, created_by, version, label, due_at, school_id)
select creance, id, '{annee}', niv, gid, '{code_frais}', du * 100, du * 100, p * 100, '{devise}',
       case when p = 0 then 'DUE' when p < du then 'PARTIAL' else 'PAID' end, now(), 'tnra', 0, '{libelle}', timestamptz '{du_le} 00:00+00', '{ecole}'
  from (select c.*, coalesce((select sum(paye) from v_{devise} v where v.i = c.i), 0) p from c_{devise} c) x;
create temp table v as select versement id, id eleve, salle, quand, creance, '{code_frais}' code, '{libelle}' libelle, paye * 100 montant, '{devise}' devise
  from v_{devise};{VERSEMENTS_SQL.format(annee=annee, ecole=ecole)}
drop table v;""")
    # L'appel de chaque classe jusqu'à la dernière saisie, et ses absents : un élève sur seize environ.
    ordres.append(f"""
insert into attendance_sessions (id, school_id, classroom_id, academic_year_id, attendance_date, expected_count, taken_at, taken_by, version,
                                 created_at, created_by)
select uuid_generate_v5(uuid_ns_url(), 'tnra-multi-ecole/appel/' || s.salle || j), '{ecole}', s.salle, '{annee}', j, s.nb,
       j + interval '7 hours', 'tnra', 0, j + interval '7 hours', 'tnra'
  from (select salle, count(*) nb from e group by salle) s
 cross join unnest(array[{", ".join(f"date '{j}'" for j in CLASSE if j <= D(derniere[0]) and j < JOUR_DIT)}]) j;
insert into attendance_records (id, student_id, student_first_name, student_last_name, student_middle_name, student_gender, classroom_id,
                                academic_year_id, attendance_date, present, absence_reason, version, created_at, created_by, school_id, session_id, status)
select gen_random_uuid(), e.id, prenom, nom, post, genre, salle, '{annee}', s.attendance_date, false, 'SICKNESS', 0, s.created_at, 'tnra',
       '{ecole}', s.id, 'ABSENT'
  from e join attendance_sessions s on s.classroom_id = e.salle
 where (e.i * 31 + extract(day from s.attendance_date)::int * 7) % 100 < {5 + eleves % 7};""")
    base("begin;" + "".join(ordres) + "commit;")


def clientes_du_jour():
    """Le 10 décembre à midi : les caisses entrent en service à leur solde ; dépenses et incidents attendent."""
    soldes = [au_prorata(CLIENTES_TOTAUX["solde"][i], [c[4] for c in CLIENTES], pas) for i, pas in enumerate((1, 500))]
    for i, (code, *_, a_valider, alerte) in enumerate(CLIENTES):
        qui = session_cliente(code)
        for d, solde in zip(("USD", "CDF"), soldes):
            ouvrir_caisse(qui, d, solde[i])
        for k in range(a_valider):
            demander(qui, *SORTIES[k % 4], "USD", 40 + 10 * k, a(D(10), "11:00"), f"attente/{k}", payer=False)
        if "incident" in alerte:
            incident(qui, 5, D(9) if code == "BOL" else D(8), "SERIOUS", "Bagarre dans la cour")


def clientes_du_soir():
    for code, *_, alerte in CLIENTES:
        if "caisse" not in alerte:
            clore(session_cliente(code), D(10))


# ── 6. Vérification, par les routes des écrans ──
def etape_fin():
    regler(JOUR_DIT, "10:00")
    # Les lignes posées en base n'ont pas de date de modification, que l'app exige ; sans réveiller les curseurs de descente.
    base("\n".join(f"begin; alter table {t} disable trigger user; update {t} set updated_at = created_at where updated_at is null; "
                   f"alter table {t} enable trigger user; commit;" for t in DATEES))
    base("update user_school set last_opened_at = null")
    base("update user_school set last_opened_at = '2026-12-10 16:20+01' where school_id = "
         f"(select id from schools where establishment_code = 'GO') and user_id = (select id from app_user where email = '{PROMOTEUR}')")
    base("update app_user set school_id = (select id from schools where establishment_code = 'GO') where platform_admin; "
         "delete from user_school where school_id in (select id from schools where establishment_code is null); "
         "delete from schools where establishment_code is null")
    # Sans statistiques, PostgreSQL choisit de mauvais plans sur les lignes posées en masse : 75 s au lieu de 11 s pour les chiffres.
    base("analyze")
    ecarts = []

    def egal(quoi, vu, attendu):
        print(f"  {'✓' if vu == attendu else '✗'} {quoi} : {vu}" + ("" if vu == attendu else f", attendu {attendu}"))
        if vu != attendu:
            ecarts.append(quoi)

    equipe, promoteur = connexion(EQUIPE), connexion(PROMOTEUR, base("select id from schools where establishment_code = 'GO'"))
    egal("Photos recalculées", appel("POST", "/platform/school-figures/refresh", {}, equipe)["schools"], 24)
    codes = dict(lignes("select id, establishment_code from schools"))

    def lire(qui, periode):
        return appel("GET", f"/my-schools/dashboard?period={periode}", qui=qui)

    def argent(page, champ):
        return tuple(next(m[champ] for m in page["totals"]["money"] if m["currency"] == d) // 100 for d in ("USD", "CDF"))
    groupe, rentree = lire(promoteur, "CURRENT_MONTH"), lire(promoteur, "SINCE_START")
    t = groupe["totals"]
    print("Groupe scolaire Eteelo")
    egal("Élèves", (t["students"], t["studentsSinceStart"]), (2229, 28))
    egal("Personnel", (t["staff"], t["staffPresencePercent"]), (160, 94))
    egal("Points à traiter, dont urgents", (t["issues"]["total"], t["issues"]["urgent"]), (10, 3))
    egal("Encaissé en décembre", argent(groupe, "collectedInCents"), (27_060, 3_923_000))
    egal("Encaissé depuis la rentrée", argent(rentree, "collectedInCents"), (271_110, 48_520_000))
    egal("Reste à percevoir", argent(groupe, "outstandingInCents"), (159_120, 8_695_000))
    egal("Solde des caisses", argent(groupe, "balanceInCents"), (12_070, 3_107_000))
    egal("Caisses non clôturées", t["openRegisters"], 1)
    par_code = {codes[s["id"]]: s for s in groupe["schools"]}
    attendus = {"GO": ("ACTIVE", 1, 74, 72, "Période 2"), "LI": ("WATCH", 4, 63, 66, "Période 2"), "NG": ("WATCH", 4, 47, 58, "Période 2"),
                "KI": ("ACTIVE", 1, 69, None, None)}
    for code, attendu in attendus.items():
        s, e = par_code[code], ECOLES[code]
        usd = next(c["percent"] for c in s["recovery"]["byCurrency"] if c["currency"] == "USD")
        egal(f"{code} : état, points, recouvré, réussite, étape", (
            s["state"], len(s["issues"]), usd, s["results"]["successPercent"], s["results"]["lastSealedStage"]), attendu)
        egal(f"{code} : élèves", (s["students"]["count"], s["students"]["sinceStart"], s["students"]["attendancePercent"]),
             (e["eleves"], e["arrives"] - e["partis"], round(e["assiduite"] * 100)))
        egal(f"{code} : personnel", (s["staff"]["count"], s["staff"]["presencePercent"]), (e["agents"], round(e["presence"] * 100)))
        egal(f"{code} : notes", s["results"]["gradesPercent"], round((e["examen"] or 1) * 100))
        egal(f"{code} : incidents du mois", s["incidents"]["month"], e["incidents"])
        egal(f"{code} : caisse", s["registers"]["status"], "OPEN" if code == "LI" else "CLOSED")
        egal(f"{code} : paie", s["payroll"]["status"], "UNPAID" if code == "NG" else "PAID")
    clientes = lire(equipe, "CURRENT_MONTH")
    t, etats = clientes["totals"], defaultdict(int)
    for s in clientes["schools"]:
        etats[s["state"]] += 1
    print("Équipe ETEELO")
    egal("Écoles, élèves", (len(clientes["schools"]), t["students"], t["studentsSinceStart"]), (24, 14_735, 187))
    egal("États", dict(etats), {"ACTIVE": 14, "WATCH": 8, "STOPPED": 2})
    egal("Encaissé en décembre", argent(clientes, "collectedInCents"), (177_560, 28_478_000))
    egal("Reste à percevoir", argent(clientes, "outstandingInCents"), (1_129_570, 68_390_000))
    egal("Solde des caisses", argent(clientes, "balanceInCents"), (71_860, 22_829_000))
    egal("Caisses non clôturées", t["openRegisters"], 7)
    par_code = {codes[s["id"]]: s for s in clientes["schools"]}
    egal("Recouvré des clientes", [next(c["percent"] for c in par_code[c[0]]["recovery"]["byCurrency"] if c["currency"] == "USD")
                                   for c in CLIENTES], [round(c[5] * 100) for c in CLIENTES])
    print("  Points de l'équipe :", t["issues"])
    if ecarts:
        raise SystemExit(f"{len(ecarts)} écart(s) : " + " ; ".join(ecarts))
    print("Multi-école de test prêt : 24 écoles, 14 735 élèves, sept comptes.")


DATEES = ("students", "enrollments", "classroom_members", "staff_members", "student_charges", "payments", "payment_allocations",
          "payment_tenders", "attendance_sessions", "attendance_records")
ETAPES = {"ecoles": etape_ecoles, "passe": etape_passe, "notes": etape_notes, "clientes": etape_clientes,
          "decembre": etape_decembre, "fin": etape_fin}

if __name__ == "__main__":
    for nom in sys.argv[1:] or ETAPES:
        debut = time.time()
        print(f"▸ {nom}", flush=True)
        ETAPES[nom]()
        print(f"  ({time.time() - debut:.0f} s)", flush=True)
