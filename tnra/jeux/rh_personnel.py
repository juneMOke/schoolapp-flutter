"""Remplit la base du TNRA des agents des maquettes RH · Personnel v2.

  python3 rh_personnel.py          trois écoles neuves, 13 agents, comptes, pièces
  payer_mois_passe()               pour AG16, à appeler depuis le scénario

À lancer pendant `./tnra/tnra.sh --explorer`, puis recopier la base en référence
(voir le README). Rejouable. Tout passe par l'API, sauf trois réglages qui n'y
ont pas de route : le droit de plateforme (rendu aussitôt), le code d'école et
le compteur des matricules. Personnes et numéros sont ceux des maquettes, fictifs.
Le 14e agent, Kiala Mvuemba, est saisi à l'écran par la mise en scène."""
import functools
import json
import os
import struct
import subprocess
import urllib.error
import urllib.request
import uuid
import zlib
from datetime import date, datetime, timezone

API = f"http://127.0.0.1:{os.environ['TNRA_PORT_SERVEUR']}/api/v1"
BASE = os.environ["TNRA_BASE_JEU"]
assert "tnra" in BASE
PASSE = os.environ["TNRA_MOT_DE_PASSE"]
JOUR = date.today()
RENTREE = JOUR.year if JOUR.month >= 9 else JOUR.year - 1

ECOLE = "direction.rh@tnra.eteelo.test"
TEMOIN = "direction.temoin@tnra.eteelo.test"
VIDE = "direction.vide@tnra.eteelo.test"
COMPTES = {"SECRETARY": "secretariat.rh@tnra.eteelo.test", "ACCOUNTANT": "comptabilite.rh@tnra.eteelo.test",
           "ACADEMIC_ADMIN": "prefet.rh@tnra.eteelo.test", "TEACHER": "enseignant.rh@tnra.eteelo.test"}


def base(requete):
    return subprocess.run(
        ["docker", "exec", os.environ["TNRA_PG_CONTENEUR"], "psql", "-v", "ON_ERROR_STOP=1", "-U",
         os.environ["TNRA_PG_USER"], "-d", BASE, "-Atqc", requete],
        capture_output=True, text=True, check=True).stdout.strip()


@functools.cache
def glisse():
    """L'écart avec le jour des maquettes, figé au premier passage : un rejeu un autre jour retrouve
    les mêmes dates, donc les mêmes fiches et les mêmes contrats."""
    deja = base(f"select entry_date from staff_members where id = '{fixe('bokele')}'")
    return date.fromisoformat(deja) - date(2015, 9, 1) if deja else JOUR - date(2026, 12, 26)


def appel(methode, chemin, corps=None, jeton=None, brut=None):
    donnees, genre = brut or (None if corps is None else json.dumps(corps).encode(), "application/json")
    r = urllib.request.Request(API + chemin, donnees, method=methode, headers={"Content-Type": genre})
    if jeton:
        r.add_header("Authorization", f"Bearer {jeton}")
    try:
        with urllib.request.urlopen(r, timeout=60) as rep:
            return json.loads(rep.read() or b"null")
    except urllib.error.HTTPError as e:
        raise SystemExit(f"{methode} {chemin} -> {e.code} {e.read().decode()[:600]}")


@functools.cache  # le serveur n'accepte que quelques connexions par minute
def connexion(email):
    s = appel("POST", "/auth/login", {"email": email, "password": PASSE})
    ligne = base(f"select id, school_id from app_user where email = '{email}'").split("|")
    return {"jeton": s.get("accessToken") or s["token"], "id": ligne[0], "ecole": ligne[1]}


def fixe(cle):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"tnra-rh/{cle}"))


def instant(jour, heure=9):
    return datetime(jour.year, jour.month, jour.day, heure, tzinfo=timezone.utc).isoformat().replace("+00:00", "Z")


def maintenant():
    return datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")


# ── Pièces : de vrais fichiers, lisibles à l'écran, tous différents ──
def png(cle):
    n = zlib.crc32(cle.encode())
    fond, bande = (238, 232, 218), (n % 160, n // 256 % 160, 110)
    lignes = b"".join(b"\0" + bytes(bande if 30 < y < 90 else fond) * 480 for y in range(300))

    def bloc(nom, d):
        return struct.pack(">I", len(d)) + nom + d + struct.pack(">I", zlib.crc32(nom + d))
    return (b"\x89PNG\r\n\x1a\n" + bloc(b"IHDR", struct.pack(">IIBBBBB", 480, 300, 8, 2, 0, 0, 0))
            + bloc(b"IDAT", zlib.compress(lignes)) + bloc(b"IEND", b""))


def pdf(cle):
    texte = f"BT /F1 20 Tf 60 760 Td ({cle.encode('ascii', 'replace').decode()}) Tj ET".encode()
    objets = [b"<</Type/Catalog/Pages 2 0 R>>", b"<</Type/Pages/Kids[3 0 R]/Count 1>>",
              b"<</Type/Page/Parent 2 0 R/MediaBox[0 0 595 842]/Contents 4 0 R/Resources<</Font<</F1 5 0 R>>>>>>",
              b"<</Length %d>>stream\n%s\nendstream" % (len(texte), texte),
              b"<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>"]
    sortie, places = b"%PDF-1.4\n", []
    for i, o in enumerate(objets, 1):
        places.append(len(sortie))
        sortie += b"%d 0 obj\n%s\nendobj\n" % (i, o)
    fin = len(sortie)
    sortie += b"xref\n0 6\n0000000000 65535 f \n" + b"".join(b"%010d 00000 n \n" % p for p in places)
    return sortie + b"trailer<</Size 6/Root 1 0 R>>\nstartxref\n%d\n%%%%EOF" % fin


def verser(qui, agent, code, jour):
    image = code == "ID"
    contenu = png(agent + code) if image else pdf(f"{code} {agent}")
    entete = {"id": fixe(f"piece/{agent}/{code}"), "code": code, "source": "SCAN" if image else "IMPORT",
              "capturedAt": instant(jour), "fileName": f"{code}.{'png' if image else 'pdf'}", "authorId": qui["id"]}
    b = uuid.uuid4().hex
    corps = (f'--{b}\r\nContent-Disposition: form-data; name="metadata"\r\nContent-Type: application/json\r\n\r\n'
             f'{json.dumps(entete)}\r\n--{b}\r\nContent-Disposition: form-data; name="file"; '
             f'filename="{entete["fileName"]}"\r\nContent-Type: {"image/png" if image else "application/pdf"}\r\n\r\n'
             ).encode() + contenu + f"\r\n--{b}--\r\n".encode()
    appel("POST", f"/sync/staff-members/{fixe(agent)}/documents", jeton=qui["jeton"],
          brut=(corps, f"multipart/form-data; boundary={b}"))


# ── Agents ──
def poser_agent(qui, cle, nom, sexe, categorie, fonction, entree, matieres=(), tel="+243810000000",
                lieu=("Lukunga", "Lingwala", "Lokole"), diplome=None, naissance=None):
    n, p, prenom = nom
    agent = appel("POST", "/sync/staff-members", {"authorId": qui["id"], "staffMember": {
        "id": fixe(cle), "lastName": n.upper(), "middleName": p.upper(), "firstName": prenom.upper(), "sex": sexe,
        "birthDate": naissance and str(naissance), "phoneNumber": tel, "city": "Kinshasa", "district": lieu[0],
        "municipality": lieu[1], "neighborhood": lieu[2], "category": categorie, "jobTitle": fonction,
        "entryDate": str(entree), "branches": list(matieres),
        "diplomas": [dict(zip(("level", "title", "institution", "graduationYear"), diplome))] if diplome else [],
        # Une date figée au jour d'entrée : rejouer n'écrase pas une correction faite à l'écran.
        "clientUpdatedAt": instant(entree)}}, qui["jeton"])
    return agent


def poser_contrat(qui, cle, contrat, debut, rang=1):
    appel("POST", f"/sync/staff-members/{fixe(cle)}/contracts", {"authorId": qui["id"], "contract": {
        "id": fixe(f"contrat/{cle}/{rang}"), "effectiveFrom": str(debut), "recordedAt": instant(debut), **contrat}},
        qui["jeton"])


def permanent(dollars):
    return {"kind": "PERMANENT", "amountInCents": dollars * 100, "currency": "USD"}


def heures(dollars):
    return {"kind": "VACATAIRE", "payMode": "HEURES_PRESTEES", "amountInCents": dollars * 100, "currency": "USD"}


def forfait(dollars):
    return {"kind": "VACATAIRE", "payMode": "FORFAIT_MENSUEL", "amountInCents": dollars * 100, "currency": "USD"}


def convention(secope, prime):
    return {"kind": "CONVENTIONNE", "secopeNumber": secope, "bonusInCents": prime * 100, "bonusCurrency": "USD"}


COURS, ENS, ADM, APP = "Enseignant de cours", "ENSEIGNANT", "ADMINISTRATIF", "APPUI"
P4, V3, C4 = ("ID", "DP", "LD", "CT"), ("ID", "DP", "CP"), ("ID", "DP", "LD", "AN")
KALAMU, LINGWALA = ("Funa", "Kalamu", "Matonge I"), ("Lukunga", "Lingwala", "Lokole")
KINTAMBO, LEMBA = ("Lukunga", "Kintambo", "Wenze"), ("Mont-Amba", "Lemba", "Kimi Righini")
# (n° de matricule, clé, noms, sexe, catégorie, fonction, entrée, matières, contrat, pièces au dossier, téléphone, lieu, diplôme)
AGENTS = [
    (13, "mbuyi", ("Mbuyi", "Kalombo", "Jean-Pierre"), "M", ADM, "Préfet des études", (2012, 9, 3), (),
     convention("1 204 551", 150), C4, "+243811230013", LEMBA, ("L2", "Pédagogie", "UPN Kinshasa", 2008)),
    (14, "nsimba", ("Nsimba", "Luzolo", "Béatrice"), "F", ADM, "Censeur", (2016, 9, 5), (),
     permanent(380), P4, "+243811230014", LEMBA, ("L2", "Sciences de l'éducation", "UNIKIN", 2012)),
    (15, "kalala", ("Kalala", "Mutombo", "Didier"), "M", ENS, COURS, (2023, 9, 15), ("Mathématiques", "Physique"),
     heures(6), V3[:2], "+243824401276", KALAMU, ("G3", "Mathématiques-Physique", "ISP Gombe", 2019)),
    (16, "mayala", ("Mayala", "Nzuzi", "Ruth"), "F", ENS, "Enseignant titulaire", (2018, 9, 3), ("6e primaire A",),
     permanent(260), P4, "+243811230016", LINGWALA, ("D6", "Pédagogie générale", "Institut Lingwala", 2014)),
    (17, "lokwa", ("Lokwa", "Bosenge", "Fiston"), "M", ENS, COURS, (2024, 9, 9), ("Français",),
     heures(5), V3[:2], "+243811230017", KALAMU, ("G3", "Français-Linguistique", "ISP Gombe", 2021)),
    (18, "ngoyi", ("Ngoyi", "Kabeya", "Marthe"), "F", ADM, "Économe", (2014, 9, 1), (),
     permanent(350), P4, "+243811230018", LINGWALA, ("G3", "Comptabilité", "ISC Kinshasa", 2011)),
    (19, "tshibangu", ("Tshibangu", "Mulumba", "Serge"), "M", ENS, COURS, (2010, 9, 6), ("Chimie", "Biologie"),
     convention("0 987 214", 120), C4[:3], "+243993306612", KINTAMBO, ("L2", "Chimie-Biologie", "UPN Kinshasa", 2007)),
    (20, "mwamba", ("Mwamba", "Ilunga", "Clarisse"), "F", ENS, "Maître de maternelle", (2019, 9, 2), ("3e maternelle",),
     permanent(240), P4, "+243811230020", LEMBA, ("D6", "Pédagogie maternelle", "Lycée Lemba", 2015)),
    (22, "bokele", ("Bokele", "Engambe", "Josiane"), "F", ADM, "Secrétaire", (2015, 9, 1), (),
     permanent(320), P4, "+243819023345", LINGWALA, ("G3", "Secrétariat de direction", "ISS Kinshasa", 2010)),
    (23, "kanku", ("Kanku", "Tshiala", "Olivier"), "M", APP, "Sentinelle", (2021, 3, 1), (),
     forfait(120), V3[:2], "+243811230023", KALAMU, None),
    (24, "mputu", ("Mputu", "Lelo", "Gisèle"), "F", ENS, COURS, (2011, 9, 5), ("Histoire", "Géographie"),
     convention("1 033 870", 120), C4, "+243811230024", KINTAMBO, ("L2", "Histoire", "UPN Kinshasa", 2009)),
    (25, "kasongo", ("Kasongo", "Banza", "Patrick"), "M", ADM, "Directeur de discipline", (2013, 9, 2), (),
     permanent(340), P4, "+243811230025", LINGWALA, ("G3", "Psychologie", "ISP Gombe", 2010)),
    (26, "mbala", ("Mbala", "Nkosi", "Aimée"), "F", APP, "Agent d’entretien", (2025, 1, 13), (),
     forfait(100), V3[:1], "+243811230026", KALAMU, None),
]
# Les dates de numérisation de la maquette.
VERSE = {"ID": date(2025, 7, 4), "DP": date(2025, 8, 7), "LD": date(2025, 9, 10), "AN": date(2025, 10, 13),
         "CT": date(2025, 10, 13), "CP": date(2025, 10, 13)}


# ── Écoles ──
def ouvrir_ecole(plateforme, nom, code, commune, email):
    """L'école, sa direction et l'année en cours, rien d'autre : une année précédente qui déborderait
    sur août obligerait à clore son pointage avant de valider la paie d'AG16. Rend la session."""
    if not base(f"select 1 from app_user where email = '{email}'"):
        appel("POST", "/schools", {
            "school": {"name": nom, "country": "RDC", "city": "Kinshasa", "district": "Lukunga",
                       "municipality": commune, "address": "Avenue du TNRA 1", "phone": "+243810000001",
                       "email": email.replace("direction", "ecole")},
            "administrator": {"email": email, "firstName": "Marie", "lastName": "JEANNE", "password": PASSE}},
            plateforme)
    base("update schools s set establishment_code = '%s' from app_user u "
         "where u.school_id = s.id and u.email = '%s'" % (code, email))
    qui = connexion(email)
    if not base(f"select 1 from academic_years where school_id = '{qui['ecole']}' and is_current"):
        appel("POST", f"/academic-years?schoolId={qui['ecole']}", {
            "name": f"{RENTREE}-{RENTREE + 1}", "startDate": f"{RENTREE}-09-01T00:00:00Z",
            "endDate": f"{RENTREE + 1}-07-02T23:59:59Z", "current": True}, qui["jeton"])
    return qui


def compteur(ecole, valeur):
    base(f"insert into staff_sequences (school_id, current_value) values ('{ecole}', {valeur}) "
         f"on conflict (school_id) do update set current_value = {valeur}")


def remplir():
    prete = os.environ["TNRA_ETAPES_EMAIL"]
    avant = base(f"select platform_admin from app_user where email = '{prete}'")
    base(f"update app_user set platform_admin = true where email = '{prete}'")
    try:
        plateforme = connexion(prete)["jeton"]
        qui = ouvrir_ecole(plateforme, "Complexe scolaire Eteelo", "ETL", "Gombe", ECOLE)
        temoin = ouvrir_ecole(plateforme, "École témoin", "TEM", "Limete", TEMOIN)
        ouvrir_ecole(plateforme, "École vide", "VID", "Ngaliema", VIDE)
    finally:
        base(f"update app_user set platform_admin = {avant == 't'} where email = '{prete}'")

    for role, email in COMPTES.items():
        if not base(f"select 1 from app_user where email = '{email}'"):
            appel("POST", "/users", {"email": email, "firstName": "Test", "lastName": role.replace("_", " "),
                                     "password": PASSE, "role": role}, qui["jeton"])

    for numero, cle, nom, sexe, cat, fonction, entree, matieres, contrat, pieces, tel, lieu, diplome in AGENTS:
        entree = date(*entree) + glisse()
        if not base(f"select 1 from staff_members where id = '{fixe(cle)}'"):
            compteur(qui["ecole"], numero - 1)
        naissance = date(1987, 10, 13) if cle == "bokele" else date(1975 + numero % 13, 1 + numero % 12, 5 + numero % 20)
        poser_agent(qui, cle, nom, sexe, cat, fonction, entree, matieres, tel, lieu, diplome, naissance)
        poser_contrat(qui, cle, contrat, entree)
        for code in pieces:
            verser(qui, cle, code, VERSE[code] + glisse())
        assert base(f"select staff_number from staff_members where id = '{fixe(cle)}'") == f"ETL-AG-{numero:04d}"

    # Dans l'autre école, un agent que la recherche « Kalala » trouverait s'il fuyait.
    poser_agent(temoin, "temoin", ("Kalala", "Invisible", "Paul"), "M", ENS, COURS, date(2024, 7, 9) + glisse(),
                ("Mathématiques",))
    poser_contrat(temoin, "temoin", permanent(200), date(2024, 7, 9) + glisse())
    print("RH · Personnel de test prêt : 13 agents, trois écoles.")


# ── AG16 ──
def mois_a_payer():
    """Le mois d'avant la rentrée : hors de toute année scolaire, sa paie se valide sans clore de pointage."""
    return f"{RENTREE}-08"


def payer_mois_passe():
    """Crée un agent permanent (300 $) et valide la paie du mois passé où il figure.

    Rend {"agent", "contrat", "debut", "mois", "lignes"} ; `lignes` est à comparer après le changement."""
    qui, mois, debut = connexion(ECOLE), mois_a_payer(), date(RENTREE, 7, 1)
    poser_agent(qui, "ag16", ("Paye", "Avant", "Change"), "M", ADM, "Archiviste", debut)
    poser_contrat(qui, "ag16", permanent(300), debut)
    for geste in ("SUBMIT", "VALIDATE"):
        livre = appel("GET", f"/hr/payrolls/{mois}/preview", jeton=qui["jeton"])
        appel("POST", "/sync/payroll-gestures", {"authorId": qui["id"], "gesture": {
            "gestureId": fixe(f"paie/{mois}/{geste}"), "month": mois, "kind": geste,
            "expected": livre["fingerprint"], "clientRecordedAt": maintenant()}}, qui["jeton"])
    return {"agent": fixe("ag16"), "contrat": fixe("contrat/ag16/1"), "debut": str(debut), "mois": mois,
            "lignes": lignes_payees(mois, qui)}


def lignes_payees(mois, qui=None):
    qui = qui or connexion(ECOLE)
    livre = appel("GET", f"/hr/payrolls/{mois}/preview", jeton=qui["jeton"])
    assert livre["status"] == "VALIDATED", livre["status"]
    return sorted(livre["lines"], key=lambda ligne: ligne["staffMemberId"])


if __name__ == "__main__":
    remplir()
