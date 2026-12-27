"""Remplit la base du TNRA de l'historique de caisse des maquettes Trésorerie v2 : du mardi 1er
septembre au jeudi 22 octobre 2026, 14 h, 45 journées de caisse.

À lancer une fois, contre un serveur et un PostgreSQL à date simulée (voir tnra/horloge/), puis
recopier la base en référence. Le script avance la date jour par jour et fait tout par l'API,
clôtures comprises : le registre écrit lui-même ses lignes. Seuls passent en base le droit de
plateforme (rendu aussitôt) et le code des écoles, qui n'ont pas de route.
Les totaux par jour, semaine et mois sont ceux des maquettes ; le script les vérifie à la fin."""
import functools
import json
import os
import random
import subprocess
import time
import urllib.error
import urllib.request
import uuid
from collections import defaultdict
from datetime import date, datetime, timedelta, timezone

API = f"http://127.0.0.1:{os.environ['TNRA_PORT_SERVEUR']}/api/v1"
BASE = os.environ["TNRA_BASE_JEU"]
assert "tnra" in BASE
PASSE = os.environ["TNRA_MOT_DE_PASSE"]
DECALAGE = os.path.join(os.environ["TNRA_HORLOGE"], "decalage")
KIN = timezone(timedelta(hours=1))
ALEA = random.Random(20261022)

PROMOTEUR, CAISSIERE = "direction.tre@tnra.eteelo.test", "caisse.tre@tnra.eteelo.test"
COMPTES = [(CAISSIERE, "ACCOUNTANT", "Céline", "Ilunga"),
           ("prefet.tre@tnra.eteelo.test", "ACADEMIC_ADMIN", "Alain", "Mukendi"),
           ("enseignant.tre@tnra.eteelo.test", "TEACHER", "Ruth", "Mayala")]
TEMOIN, SANS_CAISSE, USD_SEUL = (f"direction.{n}@tnra.eteelo.test" for n in ("tre-temoin", "tre-vide", "tre-usd"))
OUVERTURE = {"USD": 3067, "CDF": 885_843}
FIN = {"USD": 4820, "CDF": 3_450_000}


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
            pg = float(base("select extract(epoch from clock_timestamp())"))
            if abs(pg - cible.timestamp()) < 25:
                return
    raise SystemExit("L'horloge ne suit pas : serveur ou PostgreSQL lancé sans horloge.so ?")


def ident(cle):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"tnra-tresorerie/{cle}"))


def a(jour, heure):
    h, m = map(int, heure.split(":"))
    t = datetime(jour.year, jour.month, jour.day, h, m, tzinfo=KIN).astimezone(timezone.utc)
    return t.strftime("%Y-%m-%dT%H:%M:%S.000Z")


@functools.cache
def connexion(email):
    s = appel("POST", "/auth/login", {"email": email, "password": PASSE})
    ligne = base(f"select id, school_id from app_user where email = '{email}'").split("|")
    return {"jeton": s["accessToken"], "id": ligne[0], "ecole": ligne[1]}


# ── Écoles ──
RENTREE = date(2026, 9, 1)
JOUR_DIT = date(2026, 10, 22)
# (nom, post-nom, prénom, genre, niveau) ; les six premiers sont ceux des maquettes.
ELEVES = [("Kabongo", "Mwamba", "Exaucé", "MALE", "P5"), ("Ngalula", "Kashala", "Merveille", "FEMALE", "P5"),
          ("Kalala", "Banza", "Trésor", "MALE", "CTEB8"), ("Mpiana", "Ilunga", "Grâce", "FEMALE", "HG-SCI-1"),
          ("Mbuyi", "Kanku", "Daniel", "MALE", "P6"), ("Tshala", "Mbuyi", "Naomie", "FEMALE", "CTEB7"),
          ("Ilunga", "Kasongo", "Plamedi", "MALE", "P5"), ("Mutombo", "Kabeya", "Divine", "FEMALE", "P6"),
          ("Nsimba", "Luzolo", "Josué", "MALE", "CTEB7"), ("Lukusa", "Ntumba", "Sarah", "FEMALE", "CTEB8"),
          ("Bokele", "Engambe", "Samuel", "MALE", "HG-SCI-1"), ("Mwepu", "Kalonji", "Esther", "FEMALE", "P5"),
          ("Kasongo", "Tshiala", "Gloire", "MALE", "P6"), ("Ngoyi", "Mulumba", "Rachel", "FEMALE", "CTEB7"),
          ("Lokwa", "Bosenge", "Benjamin", "MALE", "CTEB8"), ("Mayala", "Nzuzi", "Dorcas", "FEMALE", "HG-SCI-1"),
          ("Tshibangu", "Kitenge", "Emmanuel", "MALE", "P5"), ("Kiala", "Mvuemba", "Ketsia", "FEMALE", "P6"),
          ("Mbala", "Nkosi", "Caleb", "MALE", "CTEB7"), ("Kanku", "Lelo", "Jemima", "FEMALE", "HG-SCI-1")]
# Les frais de chaque élève : (code, libellé, dollars, francs). Le libellé d'une ligne de caisse est celui du frais.
FRAIS = {9: ("SEPT", "Frais de scolarité — tranche de septembre", 700, 480_000),
         10: ("OCT", "Frais de scolarité — tranche d’octobre", 560, 580_000)}
INSCRIPTION = ("INSC", "Frais d’inscription 2026-2027", 27)


def ouvrir_ecole(plateforme, nom, code, commune, email, niveaux=("P5",)):
    appel("POST", "/schools", {
        "school": {"name": nom, "country": "RDC", "city": "Kinshasa", "district": "Lukunga", "municipality": commune,
                   "address": "Avenue du TNRA 1", "phone": "+243810000001",
                   "email": email.replace("direction", "ecole")},
        "administrator": {"email": email, "firstName": "Marie", "lastName": "JEANNE", "password": PASSE}}, plateforme)
    base(f"update schools s set establishment_code = '{code}' from app_user u where u.school_id = s.id "
         f"and u.email = '{email}'")
    qui = connexion(email)
    cycles = defaultdict(list)
    for n in niveaux:
        cycles["PRIM" if n[0] == "P" else "CTEB" if n.startswith("CTEB") else "HG-SCI"].append(
            {"catalogCode": n, "classrooms": 1})
    tous = {"scope": "ALL_OPENED_LEVELS"}
    appel("POST", "/provisioning/apply?dryRun=false", {
        "academicYear": {"name": "2026-2027", "startDate": "2026-09-01T00:00:00Z", "endDate": "2027-07-02T23:59:59Z",
                         "current": True},
        "defaultClassroomsPerLevel": 1, "grilleDifferee": True,
        "cycles": [{"catalogCode": c, "levels": n} for c, n in cycles.items()],
        "fees": [{"feeCode": "TUITION", "code": f"{code}-{devise}", "label": libelle, "currency": devise,
                  "amountInCents": montant * 100, "appliesTo": tous}
                 for code, libelle, usd, cdf in FRAIS.values() for devise, montant in (("USD", usd), ("CDF", cdf))]
        + [{"feeCode": "REGISTRATION", "code": INSCRIPTION[0], "label": INSCRIPTION[1], "currency": "USD",
            "amountInCents": INSCRIPTION[2] * 100, "appliesTo": tous}]}, qui)
    qui["annee"] = base(f"select id from academic_years where school_id = '{qui['ecole']}' and is_current")
    return qui


class Eleve:
    """Un élève inscrit et placé, ce qu'il doit et dans quelle créance."""

    def __init__(self, qui, rang, nom, post, prenom, genre, niveau):
        self.nom, self.id = f"{nom} {post}", ident(f"{qui['ecole']}/eleve/{rang}")
        inscription = ident(f"{qui['ecole']}/inscription/{rang}")
        niv, cycle = base("select l.id, l.level_group_id from school_levels l join school_level_groups g "
                          f"on g.id = l.level_group_id where g.academic_year_id = '{qui['annee']}' "
                          f"and l.catalog_level_code = '{niveau}'").split("|")
        naissance = str(date(2015 - rang % 5, 1 + rang % 12, 3 + rang))
        appel("POST", "/sync/enrollments", {
            "authorId": qui["id"],
            "enrollment": {"id": inscription, "studentId": self.id, "schoolLevelId": niv, "schoolLevelGroupId": cycle,
                           "academicYearId": qui["annee"], "enrollmentType": "NEW_ENROLLMENT", "status": "COMPLETED",
                           "enrollmentDate": str(RENTREE), "firstName": prenom, "lastName": nom,
                           "surname": post, "dateOfBirth": naissance, "gender": genre},
            "student": {"id": self.id, "firstName": prenom, "lastName": nom, "surname": post,
                        "gender": genre, "dateOfBirth": naissance, "birthPlace": "Kinshasa", "nationality": "Congolaise",
                        "city": "Kinshasa", "district": "Lukunga", "municipality": "Gombe", "neighborhood": "Batetela",
                        "address": "Avenue du TNRA 2", "schoolLevelId": niv, "schoolLevelGroupId": cycle,
                        "confirmedNotDuplicate": True},
            "parents": []}, qui)
        place = f"select classroom_id from classroom_members where student_id = '{self.id}' and status = 'ACTIVE'"
        self.classe = base(place)
        if not self.classe:
            salle = base(f"select id from classrooms where school_level_id = '{niv}' limit 1")
            appel("POST", f"/classrooms/{salle}/members", {"enrollmentId": inscription}, qui)
            self.classe = base(place)
        assert self.classe, f"{self.nom} n'a pas de classe"
        self.creances, self.reste = {}, {}  # par (devise, libellé du frais)
        for ligne in base("select currency, label, id, fee_code, fee_tariff_id, expected_amount_in_cents / 100 from student_charges "
                          f"where student_id = '{self.id}'").splitlines():
            devise, libelle, creance, code, tarif, du = ligne.split("|")
            self.creances[devise, libelle], self.reste[devise, libelle] = (creance, code, tarif), int(du)
        assert len(self.creances) == 5, f"Créances de {self.nom} : {self.creances}"


# ── Faits d'argent ──
def maintenant():
    """L'heure que vit le serveur : une vente dont l'envoi paraît en retard serait redatée d'autant."""
    with open(DECALAGE) as f:
        t = datetime.fromtimestamp(time.time() + int(f.read()), timezone.utc)
    return t.isoformat(timespec="milliseconds").replace("+00:00", "Z")


def encaisser(qui, eleve, devise, montant, quand, cle, libelle=None, **plus):
    libelle = libelle or FRAIS[int(quand[5:7])][1]
    creance, code, tarif = eleve.creances[devise, libelle]
    corps = {"payment": {"id": ident(f"versement/{cle}"), "studentId": eleve.id, "academicYearId": qui["annee"],
                         "classroomId": eleve.classe, "amounts": [{"amountInCents": montant * 100, "currency": devise}],
                         "method": "CASH", "paidAt": quand, **plus},
             "allocations": [{"id": ident(f"imputation/{cle}"), "studentChargeId": creance, "feeTariffId": tarif,
                              "feeCode": code, "studentChargeLabel": libelle, "amountInCents": montant * 100, "currency": devise}],
             "authorId": qui["id"]}
    appel("POST", "/sync/payments", corps, qui)
    eleve.reste[devise, libelle] -= montant
    return corps["payment"]["id"]


def annuler_versement(qui, versement, motif, rendu, quand, texte=None):
    appel("POST", "/sync/payment-corrections", {
        "id": ident(f"annulation/{versement}"), "paymentId": versement, "reasonCode": motif, "reason": texte,
        "cashMoved": rendu, "clientCancelledAt": quand, "authorId": qui["id"]}, qui)


def vendre(qui, eleve, article, prix, quand, cle):
    appel("POST", "/sync/boutique/sales", {
        "sale": {"id": ident(f"vente/{cle}"), "academicYearId": qui["annee"], "saleContract": 2,
                 "amounts": [{"amountInCents": prix * 100, "currency": "USD"}],
                 "tenders": [{"amountInCents": prix * 100, "currency": "USD"}], "soldAt": quand, "sentAt": maintenant()},
        "authorId": qui["id"],
        "lines": [{"id": ident(f"vente/{cle}/ligne"), "articleId": article, "beneficiaryStudentId": eleve.id,
                   "schoolLevelId": base("select school_level_id from enrollments where student_id = "
                                         f"'{eleve.id}' limit 1"),
                   "size": None, "quantity": 1, "unitPriceInCents": prix * 100, "lineTotalInCents": prix * 100,
                   "currency": "USD", "deliveredQuantity": 1}]}, qui)


def depenser(ecole, intitule, type_, devise, montant, quand, cle):
    """Une demande déposée par la caisse, approuvée par la direction, payée en espèces."""
    caisse, direction, ici = ecole["caisse"], ecole["direction"], ident(f"depense/{cle}")
    genre = base(f"select id from expense_types where school_id = '{caisse['ecole']}' and code = '{type_}'")

    def geste(suffixe, qui, chemin, **corps):
        appel("POST", f"/sync/expenses/{ici}/{chemin}", {
            "decidedAt": quand, "message": {"id": ident(f"depense/{cle}/{suffixe}")}, "authorId": qui["id"], **corps}, qui)
    appel("POST", "/sync/expenses", {"authorId": caisse["id"], "expense": {
        "id": ici, "typeId": genre, "title": intitule, "description": "Besoin de l’école", "currency": devise,
        "amountInCents": montant * 100, "expenseDate": quand[:10], "fundingSource": "CASH",
        "clientUpdatedAt": quand}}, caisse)
    geste("accord", direction, "decision", action="APPROVE")
    geste("paiement", caisse, "payment", fundingSource="CASH")


# ── Paie : un mois d'avant la rentrée, hors de toute année scolaire, se valide sans pointage ──
AGENTS = [("Kasongo", "Banza", "Patrick", "Directeur de discipline", 340), ("Mwamba", "Ilunga", "Clarisse", "Secrétaire", 240)]


def valider_paie(qui):
    for i, (nom, post, prenom, fonction, salaire) in enumerate(AGENTS):
        agent, debut = ident(f"agent/{i}"), date(2026, 7, 1)
        appel("POST", "/sync/staff-members", {"authorId": qui["id"], "staffMember": {
            "id": agent, "lastName": nom.upper(), "middleName": post.upper(), "firstName": prenom.upper(), "sex": "M" if i == 0 else "F",
            "phoneNumber": f"+24381000010{i}", "city": "Kinshasa", "district": "Lukunga", "municipality": "Lingwala",
            "neighborhood": "Lokole", "category": "ADMINISTRATIF", "jobTitle": fonction, "entryDate": str(debut),
            "branches": [], "diplomas": [], "clientUpdatedAt": a(debut, "09:00")}}, qui)
        appel("POST", f"/sync/staff-members/{agent}/contracts", {"authorId": qui["id"], "contract": {
            "id": ident(f"contrat/{i}"), "effectiveFrom": str(debut), "recordedAt": a(debut, "09:00"),
            "kind": "PERMANENT", "amountInCents": salaire * 100, "currency": "USD"}}, qui)
    for geste in ("SUBMIT", "VALIDATE"):
        livre = appel("GET", "/hr/payrolls/2026-08/preview", qui=qui)
        appel("POST", "/sync/payroll-gestures", {"authorId": qui["id"], "gesture": {
            "gestureId": ident(f"paie/{geste}"), "month": "2026-08", "kind": geste, "expected": livre["fingerprint"],
            "clientRecordedAt": a(RENTREE, "06:30")}}, qui)


def verser_salaire(qui, agent, montant, quand, cle):
    appel("POST", "/sync/payroll-disbursements", {"authorId": qui["id"], "disbursement": {
        "id": ident(f"salaire/{cle}"), "month": "2026-08", "staffMemberId": ident(f"agent/{agent}"),
        "validationGestureId": ident("paie/VALIDATE"), "amountInCents": montant * 100, "currency": "USD",
        "mode": "CASH", "signedRegister": True, "paidAt": quand}}, qui)


# ── Le plan des 45 journées ──
def journees(debut, fin):
    n = (fin - debut).days + 1
    return [j for j in (debut + timedelta(days=i) for i in range(n)) if j.weekday() != 6]


def partager(total, combien, pas=1):
    """`total` en `combien` parts entières, toutes positives, jamais très inégales."""
    poids = [ALEA.uniform(0.7, 1.3) for _ in range(combien)]
    parts = [max(pas, int(total * p / sum(poids)) // pas * pas) for p in poids]
    parts[-1] += total - sum(parts)
    assert min(parts) > 0 and sum(parts) == total
    return parts


def plan():
    """{devise: {jour: [entrées, sorties]}} : totaux des maquettes, répartis sur les jours qu'elles taisent."""
    o = functools.partial(date, 2026, 10)
    periodes = [  # du, au, USD entrées et sorties, CDF entrées et sorties
        (RENTREE, date(2026, 9, 30), 11_109, 11_222, 7_061_494, 7_076_653),
        (o(1), o(3), 2_168, 500, 1_239_316, 500_000), (o(5), o(10), 3_461, 1_900, 3_494_000, 1_600_000),
        (o(12), o(14), 800, 1_371, 1_090_803, 1_000_000), (o(15), o(15), 270, 468, 381_149, 430_910),
        (o(16), o(17), 570, 615, 756_282, 658_064), (o(19), o(19), 281, 500, 338_282, 430_394),
        (o(20), o(20), 186, 384, 380_209, 486_303), (o(21), o(21), 272, 291, 226_318, 345_103)]
    p = {"USD": {}, "CDF": {}}
    for du, au, *montants in periodes:
        jours = journees(du, au)
        for devise, (entrees, sorties) in (("USD", montants[:2]), ("CDF", montants[2:])):
            for jour, e, s in zip(jours, partager(entrees, len(jours)), partager(sorties, len(jours))):
                p[devise][jour] = [e, s]
    return p


NOMBRES = {(date(2026, 10, 15), "USD"): (7, 2), (date(2026, 10, 15), "CDF"): (4, 3)}
DEPENSES = [("Carburant du groupe électrogène", "CARBURANT"), ("Craies et cahiers de préparation", "FOURNITURES"),
            ("Réparation des bancs", "ENTRETIEN"), ("Facture d’eau et d’électricité", "ELECTRICITE"),
            ("Unités et connexion internet", "INTERNET"), ("Gardiennage de nuit", "SECURITE")]
SANS_CLOTURE = {(date(2026, 10, 15), "CDF")}
# Clôtures « Non » : ce qu'il manquait en dollars, et pourquoi. Les deux se compensent, le mois reste juste.
ECARTS = {date(2026, 9, 17): (5, "Billet de 5 $ introuvable au comptage"),
          date(2026, 9, 24): (-5, "Billet de 5 $ retrouvé sous le tiroir")}


class Historique:
    def __init__(self, ecole, eleves, article):
        self.ecole, self.eleves, self.article, self.n = ecole, eleves, article, 0
        self.caisse = ecole["caisse"]

    def eleve(self, devise, montant, mois):
        """Celui à qui il reste le plus à payer, au hasard parmi les cinq premiers."""
        frais = FRAIS[mois][1]
        possibles = sorted((e for e in self.eleves if e.reste[devise, frais] > montant),
                           key=lambda e: -e.reste[devise, frais])[:5]
        assert possibles, f"Plus personne ne doit {montant} {devise}"
        return ALEA.choice(possibles)

    def cle(self):
        self.n += 1
        return f"{self.n:04}"

    def entrees(self, jour, devise, montants):
        for i, montant in enumerate(montants):
            quand = a(jour, f"{7 + (i * 9) // max(1, len(montants))}:{ALEA.randrange(10, 59)}")
            encaisser(self.caisse, self.eleve(devise, montant, jour.month), devise, montant, quand, self.cle())

    def sorties(self, jour, devise, montants):
        for i, montant in enumerate(montants):
            quand = a(jour, f"{9 + 2 * i}:{ALEA.randrange(10, 59)}")
            # Les gros montants partent à la banque ; le reste paie la vie de l'école.
            gros = montant > (250 if devise == "USD" else 220_000)
            intitule, type_ = ("Dépôt à la banque", "BANK_DEPOSIT") if gros else ALEA.choice(DEPENSES)
            depenser(self.ecole, intitule, type_, devise, montant, quand, self.cle())

    def jour(self, jour, montants):
        """Les faits d'une journée ordinaire, saisis à 17 h 30 à leur heure ; la clôture suit."""
        regler(jour, "17:30")
        for devise in ("USD", "CDF"):
            entrees, sorties = montants[devise][jour]
            n_e, n_s = NOMBRES.get((jour, devise), (3 if jour.month == 9 else 4, 1 if jour.month == 9 else 2))
            entrees, sorties = self.particuliers(jour, devise, entrees, sorties)
            self.entrees(jour, devise, partager(entrees, n_e))
            self.sorties(jour, devise, partager(sorties, n_s))
        regler(jour, "18:06")
        for devise in ("USD", "CDF"):
            if (jour, devise) not in SANS_CLOTURE:
                self.clore(jour, devise, *(ECARTS.get(jour, ()) if devise == "USD" else ()))

    def particuliers(self, jour, devise, entrees, sorties):
        """Les cas à part, pris sur les totaux de leur journée ; rend ce qu'il reste à répartir."""
        cas = (jour.month, jour.day, devise)
        if cas == (9, 3, "USD"):  # la paie d'août, en partie seulement
            verser_salaire(self.caisse, 0, 200, a(jour, "10:15"), "sept-0")
            verser_salaire(self.caisse, 1, 100, a(jour, "10:25"), "sept-1")
            return entrees, sorties - 300
        if cas == (10, 5, "USD"):  # le reste des salaires d'août
            verser_salaire(self.caisse, 0, 140, a(jour, "10:15"), "oct-0")
            verser_salaire(self.caisse, 1, 140, a(jour, "10:25"), "oct-1")
            return entrees, sorties - 280
        if cas in ((9, 7, "USD"), (10, 6, "USD"), (10, 21, "USD")):
            vendre(self.caisse, self.eleves[jour.day % 9], self.article, 20, a(jour, "11:40"), self.cle())
            return entrees - 20, sorties
        if cas == (10, 19, "USD"):  # annulé demain, journée close : aucune ligne, seul `cancellation` le dira
            self.double = encaisser(self.caisse, self.eleves[8], "USD", 35, a(jour, "12:20"), "double-close")
            return entrees - 35, sorties
        if cas == (10, 20, "USD"):
            annuler_versement(self.caisse, self.double, "DUPLICATE", False, a(jour, "09:05"), "Saisi deux fois la veille")
            # Annulé le jour même sans argent rendu : la journée est ouverte, une ligne « Annulation » le défait.
            double = encaisser(self.caisse, self.eleves[9], "USD", 30, a(jour, "10:10"), "double-ouverte")
            annuler_versement(self.caisse, double, "DUPLICATE", False, a(jour, "10:30"))
            # N'entre dans aucune caisse.
            encaisser(self.caisse, self.eleves[10], "USD", 45, a(jour, "11:00"), "mobile", method="MOBILE_MONEY",
                      externalReference="MP261020.1100.C04512", mobileMoneyOperator="MPESA")
            return entrees - 30, sorties - 30
        return entrees, sorties

    def attendu(self, jour, devise):
        fiche = appel("GET", f"/treasury/days/{jour}", qui=self.caisse)
        return next(r for r in fiche["registers"] if r["register"]["currency"] == devise)

    def clore(self, jour, devise, manque=0, justification=None):
        reste = self.attendu(jour, devise)["expectedInCents"]
        appel("POST", f"/treasury/days/{jour}/closures", {
            "id": ident(f"cloture/{jour}/{devise}"), "registerId": self.ecole["caisses"][devise], "matches": not manque,
            "shownExpectedInCents": reste, "declaredAmountInCents": reste - manque * 100 if manque else None,
            "justification": justification}, self.caisse)

    def aujourdhui(self):
        """Le jeudi 22, tel que la maquette de la clôture le détaille."""
        e, j, qui = {x.nom: x for x in self.eleves}, JOUR_DIT, self.caisse
        regler(j, "07:02")
        encaisser(qui, e["Mpiana Ilunga"], "CDF", 56_000, a(j - timedelta(days=1), "18:20"), "apres-cloture")
        regler(j, "13:58")
        rembourse = encaisser(qui, e["Kabongo Mwamba"], "USD", 20, a(j, "07:30"), "22-1")
        encaisser(qui, e["Ngalula Kashala"], "USD", 27, a(j, "08:10"), "22-2", INSCRIPTION[1])
        encaisser(qui, e["Kalala Banza"], "USD", 25, a(j, "08:15"), "22-3")
        vendre(qui, e["Ngalula Kashala"], self.article, 20, a(j, "08:25"), "22-4")
        encaisser(qui, e["Mpiana Ilunga"], "USD", 30, a(j, "09:05"), "22-5")
        encaisser(qui, e["Nsimba Luzolo"], "USD", 15, a(j, "10:20"), "22-6")
        encaisser(qui, e["Lukusa Ntumba"], "USD", 25, a(j, "11:35"), "22-7")
        encaisser(qui, e["Mwepu Kalonji"], "USD", 20, a(j, "12:50"), "22-8")
        encaisser(qui, e["Mpiana Ilunga"], "CDF", 113_000, a(j, "09:55"), "22-cdf-1")
        errone = encaisser(qui, e["Mbuyi Kanku"], "CDF", 89_500, a(j, "09:55"), "22-cdf-2")
        encaisser(qui, e["Tshala Mbuyi"], "CDF", 83_461, a(j, "13:05"), "22-cdf-3")
        annuler_versement(qui, rembourse, "REFUNDED", True, a(j, "09:40"), "Paiement remboursé au parent")
        annuler_versement(qui, errone, "WRONG_AMOUNT", True, a(j, "10:40"), "Erreur de montant")
        depenser(self.ecole, "Carburant du groupe électrogène", "CARBURANT", "USD", 75, a(j, "09:30"), "22-s1")
        depenser(self.ecole, "Réparation des bancs", "ENTRETIEN", "USD", 80, a(j, "11:20"), "22-s2")
        depenser(self.ecole, "Matériel de laboratoire", "MATERIEL", "USD", 120, a(j, "13:10"), "22-s3")
        depenser(self.ecole, "Craies et cahiers de préparation", "FOURNITURES", "CDF", 128_730, a(j, "10:15"), "22-s4")


def ouvrir_caisse(qui, devise, montant):
    return appel("POST", "/treasury/cash-registers", {"currency": devise, "openingAmountInCents": montant * 100}, qui)


def verifier(qui):
    """Les chiffres des maquettes, lus par les routes que les écrans appellent."""
    def egal(quoi, vu, attendu):
        assert vu == attendu, f"{quoi} : {vu}, attendu {attendu}"
        print(f"  {quoi} : {attendu}")
    vue = appel("GET", "/treasury/overview", qui=qui)
    egal("Reste", {r["register"]["currency"]: r["balanceInCents"] // 100 for r in vue["registers"]}, FIN)
    egal("Aujourd'hui", {r["register"]["currency"]: r["deltaTodayInCents"] // 100 for r in vue["registers"]},
         {"USD": -113, "CDF": 123_731})
    egal("Journées passées non closes", vue["unclosedPastDays"], 1)
    egal("Rapports journaliers", appel("GET", "/treasury/reports?kind=DAILY&page=0&size=8", qui=qui)["totalElements"], 45)
    for jour, usd, cdf in ((15, (5612, 270, 468, 5414), (3_594_803, 381_149, 430_910, 3_545_042)),
                           (21, (4952, 272, 291, 4933), (3_445_054, 226_318, 345_103, 3_326_269)),
                           (22, (4933, 182, 295, 4820), (3_326_269, 341_961, 218_230, 3_450_000))):
        fiche = appel("GET", f"/treasury/days/2026-10-{jour}", qui=qui)
        for r in fiche["registers"]:
            vu = tuple(r[k] // 100 for k in ("openingInCents", "inflowsInCents", "outflowsInCents", "expectedInCents"))
            egal(f"{jour} octobre {r['register']['currency']}", vu, usd if r["register"]["currency"] == "USD" else cdf)


def remplir():
    if base(f"select 1 from app_user where email = '{PROMOTEUR}'"):
        raise SystemExit("Jeu déjà en place : repartir d'une base neuve.")
    regler(RENTREE, "06:30")
    prete = os.environ["TNRA_ETAPES_EMAIL"]
    avant = base(f"select platform_admin from app_user where email = '{prete}'")
    base(f"update app_user set platform_admin = true where email = '{prete}'")
    try:
        plateforme = connexion(prete)
        niveaux = sorted({e[4] for e in ELEVES})
        direction = ouvrir_ecole(plateforme, "Complexe scolaire Eteelo", "ETL", "Gombe", PROMOTEUR, niveaux)
        temoin = ouvrir_ecole(plateforme, "École témoin", "TEM", "Limete", TEMOIN)
        ouvrir_ecole(plateforme, "École sans caisse", "VID", "Ngaliema", SANS_CAISSE)
        usd = ouvrir_ecole(plateforme, "École en dollars", "USD", "Kintambo", USD_SEUL)
    finally:
        base(f"update app_user set platform_admin = {avant == 't'} where email = '{prete}'")
    for email, role, prenom, nom in COMPTES:
        appel("POST", "/users", {"email": email, "firstName": prenom, "lastName": nom, "password": PASSE, "role": role},
              direction)
    caisse = {**connexion(CAISSIERE), "annee": direction["annee"]}
    eleves = [Eleve(direction, i, *e) for i, e in enumerate(ELEVES)]
    article = appel("POST", "/boutique/articles", {
        "academicYearId": direction["annee"], "label": "Kit de rentrée", "family": "FOURNITURES", "currency": "USD",
        "active": True, "pricingMode": "PRIX_UNIQUE", "unitPriceInCents": 2000, "levelPrices": None,
        "stockTracked": False, "sizeScheme": "NONE", "alertThreshold": 0}, direction)["id"]
    valider_paie(direction)
    regler(RENTREE, "07:00")
    caisses = {d: ouvrir_caisse(direction, d, m)["id"] for d, m in OUVERTURE.items()}
    ouvrir_caisse(usd, "USD", 500)
    ouvrir_caisse(temoin, "USD", 9999)
    etranger = Eleve(temoin, 0, "Invisible", "Ailleurs", "Paul", "MALE", "P5")
    encaisser(temoin, etranger, "USD", 77, a(RENTREE, "07:00"), "temoin")

    ecole = {"direction": direction, "caisse": caisse, "caisses": caisses}
    h, p = Historique(ecole, eleves, article), plan()
    for jour in sorted(p["USD"]):
        h.jour(jour, p)
        print(jour, flush=True)
    h.aujourdhui()
    regler(JOUR_DIT, "14:00")
    verifier(caisse)
    print("Trésorerie de test prête : 45 journées, quatre écoles.")


if __name__ == "__main__":
    remplir()
