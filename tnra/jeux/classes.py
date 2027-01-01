"""Remplit la base du TNRA pour Classes v2, au lundi 28 décembre 2026, 10 h.

Quatre écoles neuves, tout par l'API : R (Répartition et Listes), T (Tableau de bord, avec 2025-2026),
témoin (homonyme et cas que les nombres des maquettes ne laissent pas loger dans R) et vide. Seuls le droit
de plateforme (rendu aussitôt) et le code des écoles passent en base. Les effectifs sont ceux des
maquettes, classe par classe ; le script les relit à la fin et s'arrête au premier écart. Personnes et
numéros sont fictifs.

À lancer par `./tnra/horloge/horloge.sh jeu classes`, sur une base neuve."""
import json
import os
import random
import time
import urllib.error
import urllib.request
import uuid
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from datetime import date, datetime, timedelta, timezone

import rh_personnel as rh

assert os.environ["TNRA_DATE"].startswith("2026-12-28"), "TNRA_DATE=2026-12-28 10:00"
KIN = timezone(timedelta(hours=1))
DIRECTION, TABLEAU = "direction.cls@tnra.eteelo.test", "tableau.cls@tnra.eteelo.test"
TEMOIN, VIDE = "temoin.cls@tnra.eteelo.test", "vide.cls@tnra.eteelo.test"
ENSEIGNANT = "enseignant.cls@tnra.eteelo.test"
COMPTES = {"ACADEMIC_ADMIN": ("prefet.cls@tnra.eteelo.test", "Paul", "Tshibangu"),
           "SECRETARY": ("secretariat.cls@tnra.eteelo.test", "Ruth", "Kabeya"),
           "ACCOUNTANT": ("comptabilite.cls@tnra.eteelo.test", "Céline", "Ilunga"),
           "DISCIPLINE_SUPERVISOR": ("discipline.cls@tnra.eteelo.test", "Alain", "Mukendi"),
           "TEACHER": (ENSEIGNANT, "Mwamba", "Kasongo")}


# ── API ──
def appel(methode, chemin, corps=None, jeton=None, attendu=None):
    """La réponse ; ou, avec `attendu`, vérifie que le serveur refuse par ce statut."""
    r = urllib.request.Request(rh.API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json"})
    if jeton:
        r.add_header("Authorization", f"Bearer {jeton}")
    for essai in range(12):
        try:
            with urllib.request.urlopen(r, timeout=300) as rep:
                assert attendu is None, f"{methode} {chemin} : accepté, {attendu} attendu"
                return json.loads(rep.read() or b"null")
        except urllib.error.HTTPError as e:
            if e.code == 429 and essai < 11:  # quelques connexions par minute seulement
                time.sleep(15)
            elif e.code == attendu:
                return None
            else:
                raise SystemExit(f"{methode} {chemin} -> {e.code} {e.read().decode()[:700]}\n{json.dumps(corps)[:700]}")


rh.appel = appel


def ident(cle):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"tnra-classes/{cle}"))


def a(jour, heure="09:00"):
    h, m = map(int, heure.split(":"))
    return datetime(jour.year, jour.month, jour.day, h, m, tzinfo=KIN).astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000Z")


def ensemble(geste, choses, fils=4):
    with ThreadPoolExecutor(fils) as pool:
        return list(pool.map(geste, list(choses)))


# ── Structure ──
# Code, nom dans l'école ; le rang choisit le titulaire, comme sur les maquettes.
NIVEAUX = {"M1": "1ère maternelle", "M2": "2ème maternelle", "M3": "3ème maternelle",
           "P1": "1ère primaire", "P2": "2ème primaire", "P3": "3ème primaire", "P4": "4ème primaire",
           "P5": "5ème primaire", "P6": "6ème primaire", "CTEB7": "7ème (CTEB)", "CTEB8": "8ème (CTEB)",
           "HG-SCI-1": "1ère humanités Scientifique", "HG-SCI-2": "2ème humanités Scientifique",
           "HG-SCI-3": "3ème humanités Scientifique", "HG-SCI-4": "4ème humanités Scientifique",
           "HG-LP-1": "1ère humanités Littéraire", "HG-LP-2": "2ème humanités Littéraire",
           "HG-LP-3": "3ème humanités Littéraire", "HG-LP-4": "4ème humanités Littéraire",
           "HG-COM-1": "1ère humanités Commerciale & gestion", "HG-COM-3": "3ème humanités Commerciale & gestion"}
CYCLES = {"MAT": "Maternelle", "PRIM": "Primaire", "CTEB": "CTEB", "HG-SCI": "Humanités Scientifiques",
          "HG-LP": "Humanités Littéraires", "HG-COM": "Humanités Commerciales & gestion"}
TITULAIRES = [("Kasongo", "Mwamba", "M"), ("Kabeya", "Ntumba", "F"), ("Lukusa", "Ngoy", "M"), ("Mbuyi", "Kalala", "F"),
              ("Kabongo", "Mukendi", "M"), ("Mujinga", "Kapinga", "F"), ("Ilunga", "Banza", "M"), ("Ngalula", "Tshala", "F")]
PRENOMS_TITULAIRES = "Joseph Béatrice Albert Thérèse Simon Odette Pierre Cécile".split()

# (filles, garçons) par classe ; None : classe ouverte mais vide, élèves à placer.
R = {"M1": [(5, 3)], "M2": [(7, 2)], "M3": [None, None], "P1": [(14, 12), (13, 13)], "P2": [(15, 14)],
     "P3": [(11, 12), (10, 12)], "P4": [(12, 10)], "P5": [(5, 15)], "P6": [(10, 7)], "CTEB7": [None] * 3, "CTEB8": [(15, 8)],
     "HG-SCI-1": [(10, 3), (3, 10)], "HG-SCI-2": [(8, 4)], "HG-SCI-3": [(6, 7)], "HG-SCI-4": [(9, 3)], "HG-LP-1": [(2, 2)],
     "HG-LP-2": [(4, 3)], "HG-LP-3": [(1, 7)], "HG-LP-4": [(10, 0)], "HG-COM-1": [(4, 1)], "HG-COM-3": [(4, 2)]}
A_PLACER = {"M3": (23, 21), "CTEB7": (38, 30), "P3": (0, 3)}
# (filles, garçons, inactifs) de l'unique classe de chaque niveau.
T = {"M1": (5, 3, 0), "M2": (7, 2, 1), "M3": (15, 10, 0), "P1": (15, 10, 1), "P2": (15, 14, 0), "P3": (9, 16, 2),
     "P4": (12, 10, 0), "P5": (5, 15, 1), "P6": (10, 7, 0), "CTEB7": (22, 12, 2), "CTEB8": (15, 8, 1),
     "HG-SCI-1": (5, 5, 0), "HG-SCI-2": (8, 4, 1), "HG-SCI-3": (6, 7, 0), "HG-SCI-4": (9, 3, 0), "HG-LP-1": (2, 2, 1),
     "HG-LP-2": (4, 3, 0), "HG-LP-3": (1, 7, 1), "HG-LP-4": (10, 0, 0), "HG-COM-1": (4, 1, 0), "HG-COM-3": (4, 2, 2)}
T_AVANT = {"M1": (5, 3, 1), "M2": (6, 2, 0), "M3": (14, 8, 2), "P1": (13, 9, 1), "P2": (14, 13, 1), "P3": (8, 15, 1),
           "P4": (11, 9, 1), "P5": (5, 14, 1), "P6": (9, 6, 1), "CTEB7": (20, 11, 1), "CTEB8": (15, 8, 0),
           "HG-SCI-1": (5, 4, 1), "HG-SCI-2": (7, 4, 1), "HG-SCI-3": (5, 6, 1), "HG-SCI-4": (8, 3, 1), "HG-LP-1": (2, 2, 1),
           "HG-LP-2": (4, 3, 1), "HG-LP-3": (1, 6, 1), "HG-LP-4": (9, 0, 1), "HG-COM-1": (3, 1, 1), "HG-COM-3": (4, 2, 2)}


# ── Personnes ──
NOMS = ("BANZA BUKASA ILUNGA KABONGO KABWE KALONJI KAPINGA KASENGA KAZADI LUBOYA LUMBU MAVINGA MBAYA MUJINGA MUKENDI "
        "MWAMBA MWEPU NDAYA NGALULA NGOYI NKULU TSHALA TSHIBOLA TSHIMANGA").split()
POSTS = ("ILUNGA KABEYA KALALA KALONJI KAPENDA KASONGO LUKUSA MBOMBO MBUYI MPUTU MUKEBA MWAMBA NGOY NTUMBA NUMBI "
         "TSHIBANDA").split()
FILLES = ("Grâce Gloria Ruth Naomi Rachel Dorcas Sarah Rebecca Judith Marie Abigaël Espérance Divine Lydie Esther "
          "Déborah Bénédicte").split()
GARCONS = ("Élie David Daniel Patrick Cédric Samuel Christian Jonathan Isaac Nathan Moïse Gloire Emmanuel Benjamin Joël "
           "Josué Aaron").split()


def noms(texte):
    return [tuple(ligne.split()) for ligne in texte.strip().split(",")]


# Les élèves nommés sur les maquettes, filles puis garçons, dans l'ordre des colonnes.
NOMMES = {
    ("R", "P1", 0): noms("""KASENGA MBOMBO Grâce,MBAYA NGOY Gloria,MWEPU MPUTU Ruth,LUMBU KABEYA Naomi,TSHALA MWAMBA Rachel,
        KAZADI MWAMBA Dorcas,KAPINGA TSHIBANDA Sarah,MAVINGA TSHIBANDA Rebecca,NGALULA MWAMBA Rachel,BANZA NTUMBA Judith,
        KABWE KABEYA Gloria,MUJINGA MBUYI Gloria,MWAMBA MBOMBO Sarah,NGOYI KASONGO Abigaël,KABONGO ILUNGA Élie,
        NGOYI KASONGO David,NKULU KASONGO Daniel,KASENGA MPUTU Patrick,MWAMBA MBUYI Cédric,MAVINGA NUMBI Cédric,
        LUBOYA MWAMBA Samuel,KABWE MWAMBA Christian,ILUNGA LUKUSA Jonathan,BANZA NUMBI Christian,MBAYA KABEYA Christian,
        MWEPU MWAMBA Isaac"""),
    ("R", "P1", 1): noms("""MUKENDI MUKEBA Marie,NGALULA NTUMBA Abigaël,MWEPU KAPENDA Grâce,TSHALA KABEYA Dorcas,KAZADI KALONJI Judith,
        MBAYA MPUTU Abigaël,LUBOYA MBUYI Espérance,NGALULA KASONGO Espérance,MBAYA NTUMBA Divine,BUKASA KABEYA Lydie,
        KAPINGA KASONGO Grâce,LUMBU MBOMBO Lydie,KASENGA KALONJI Esther,MAVINGA TSHIBANDA Nathan,BUKASA LUKUSA Christian,
        MWAMBA TSHIBANDA Christian,NKULU KABEYA Patrick,KABWE LUKUSA Cédric,KASENGA TSHIBANDA Élie,BANZA MPUTU Moïse,
        MWAMBA KABEYA Élie,NDAYA KASONGO Gloire,ILUNGA MBUYI Emmanuel,KAPINGA MPUTU Emmanuel,MAVINGA MBUYI Emmanuel,
        TSHIMANGA NTUMBA Cédric"""),
    ("R", "P3", 0): noms("""LUBOYA KABEYA Naomi,NGALULA KABEYA Bénédicte,KAZADI ILUNGA Ruth,KABONGO NTUMBA Déborah,TSHALA LUKUSA Marie,
        NGOYI KASONGO Marie,NKULU KALALA Grâce,MAVINGA MBUYI Lydie,BANZA KALALA Abigaël,MUKENDI TSHIBANDA Rachel,
        MBAYA MWAMBA Rachel,MUKENDI NTUMBA Moïse,LUBOYA MWAMBA Merveille,TSHIBOLA TSHIBANDA Merveille,MUJINGA KAPENDA Élie,
        KALONJI NTUMBA Benjamin,MWAMBA MWAMBA Jonathan,NGALULA MUKEBA Patrick,LUBOYA LUKUSA Joël,TSHALA TSHIBANDA Josué,
        KABONGO ILUNGA Cédric,KABWE MUKEBA Nathan,MBAYA KABEYA Jonathan"""),
    ("R", "P3", 1): noms("""NGOYI NUMBI Déborah,TSHALA KAPENDA Judith,BUKASA KASONGO Rebecca,KAZADI KAPENDA Ruth,LUBOYA MPUTU Marie,
        NDAYA ILUNGA Grâce,MAVINGA MWAMBA Sarah,NGALULA MPUTU Abigaël,KASENGA ILUNGA Déborah,MUJINGA LUKUSA Espérance,
        LUBOYA MPUTU Gloire,KALONJI TSHIBANDA Jonathan,MUJINGA MBUYI Cédric,MBAYA LUKUSA Christian,NGALULA KASONGO Élie,
        KABONGO MPUTU Cédric,LUMBU MUKEBA Merveille,MWAMBA MUKEBA Patrick,TSHIBOLA KABEYA Moïse,KABWE TSHIBANDA Jonathan,
        NGOYI KALONJI Aaron,BUKASA KALALA Josué"""),
    ("R", "P3", None): noms("KABWE NGOY Merveille,MAVINGA NTUMBA Daniel,MAVINGA ILUNGA Emmanuel"),
    ("R", "HG-SCI-1", 0): noms("""NKULU MWAMBA Grâce,KASENGA KASONGO Rebecca,MBAYA TSHIBANDA Naomi,TSHALA TSHIBANDA Naomi,
        TSHIMANGA KASONGO Rachel,LUBOYA MUKEBA Lydie,MWEPU MWAMBA Espérance,NGALULA KALONJI Gloria,KAPINGA NTUMBA Sarah,
        ILUNGA NGOY Sarah,MUJINGA KASONGO Josué,KASENGA MPUTU Isaac,LUBOYA NTUMBA Nathan"""),
    ("R", "HG-SCI-1", 1): noms("""BUKASA KABEYA Judith,KAZADI MBOMBO Déborah,BUKASA KASONGO Abigaël,MWEPU KALONJI Josué,
        MAVINGA MUKEBA David,MWAMBA KASONGO Élie,MWEPU KASONGO Cédric,BUKASA KABEYA Benjamin,MWEPU KAPENDA Daniel,
        TSHIBOLA MUKEBA Emmanuel,MWEPU KABEYA Merveille,NKULU KABEYA Christian,ILUNGA MBOMBO Benjamin"""),
    ("R", "M3", None): noms("""LUBOYA KALALA Judith,KABWE KALALA Marie,KALONJI KABEYA Ruth,TSHIBOLA KAPENDA Dorcas,
        KAPINGA KASONGO Naomi,KALONJI KALALA Espérance,LUBOYA KALALA Rebecca"""),
    ("T", "CTEB7", 0): noms("""NGALULA LUKUSA Judith,NKULU MWAMBA Judith,MAVINGA MBUYI Grâce,MAVINGA MWAMBA Bénédicte,
        TSHALA MBOMBO Divine,NGOYI KASONGO Grâce"""),
}
A_LA_MAIN = {("LUBOYA", "MUKEBA", "Lydie"), ("BUKASA", "KABEYA", "Judith"), ("MAVINGA", "MUKEBA", "David"),
             ("TSHIBOLA", "MUKEBA", "Emmanuel")}
# 1ère primaire A : naissance, prénom du parent, lien, téléphone, comme sur la maquette.
FICHES = {tuple(c[:3]): c[3:] for c in noms("""BANZA NTUMBA Judith 2020-04-05 Christian FATHER 896558945,
    BANZA NUMBI Christian 2020-01-01 Marie MOTHER 868836615,ILUNGA LUKUSA Jonathan 2020-05-13 Merveille FATHER 891299047,
    KABONGO ILUNGA Élie 2020-11-21 Lydie MOTHER 856046495,KABWE KABEYA Gloria 2020-05-22 Benjamin FATHER 827729126,
    KABWE MWAMBA Christian 2020-05-01 David FATHER 852428915,KAPINGA TSHIBANDA Sarah 2020-02-23 Gloire FATHER 882592364,
    KASENGA MBOMBO Grâce 2020-10-28 Daniel FATHER 821437660,KASENGA MPUTU Patrick 2019-12-06 Joël FATHER 803065299,
    KAZADI MWAMBA Dorcas 2020-08-15 Élie FATHER 864521184,LUBOYA MWAMBA Samuel 2019-06-03 Grâce MOTHER 838121455,
    LUMBU KABEYA Naomi 2020-02-08 Gloria MOTHER 826833232,MAVINGA NUMBI Cédric 2019-01-16 Aaron FATHER 862605297,
    MAVINGA TSHIBANDA Rebecca 2020-06-16 Patrick FATHER 843236543,MBAYA KABEYA Christian 2019-01-07 Dorcas MOTHER 812716315,
    MBAYA NGOY Gloria 2020-03-26 Abigaël MOTHER 806205280,MUJINGA MBUYI Gloria 2019-07-18 Marie MOTHER 835047356,
    MWAMBA MBOMBO Sarah 2020-08-23 Rachel MOTHER 817967417,MWAMBA MBUYI Cédric 2020-05-14 Nathan FATHER 882369963,
    MWEPU MPUTU Ruth 2020-04-07 David FATHER 812433040,MWEPU MWAMBA Isaac 2020-08-17 Sarah MOTHER 845372672,
    NGALULA MWAMBA Rachel 2019-10-14 Espérance MOTHER 859851450,NGOYI KASONGO Abigaël 2019-01-16 Jonathan FATHER 815824955,
    NGOYI KASONGO David 2020-12-04 Christian FATHER 831468735,NKULU KASONGO Daniel 2020-05-23 Dorcas MOTHER 849833262""")}
# Désactivés de T : niveau, nom, sexe, motif, date. « Frais non réglés » n'est pas un motif (décision 4) : OTHER, précisé.
PARTIS = [("M2", "MUJINGA LUKUSA Emmanuel", "M", "OTHER", (11, 12)), ("P1", "NGOYI NTUMBA Divine", "F", "TRANSFERRED_OUT", (11, 3)),
          ("P3", "MWEPU KAPENDA Merveille", "F", "TRANSFERRED_OUT", (9, 14)), ("P3", "KALONJI NGOY Gloire", "M", "TRANSFERRED_OUT", (12, 21)),
          ("P5", "LUBOYA MWAMBA Emmanuel", "M", "DROPPED_OUT", (12, 10)), ("CTEB7", "MBAYA TSHIBANDA Abigaël", "F", "TRANSFERRED_OUT", (12, 14)),
          ("CTEB7", "TSHIBOLA MPUTU Christian", "M", "RELOCATED", (9, 23)), ("CTEB8", "KAZADI NUMBI Samuel", "M", "DISCIPLINARY", (11, 26)),
          ("HG-SCI-2", "LUMBU MPUTU Nathan", "M", "DISCIPLINARY", (10, 19)), ("HG-LP-1", "NDAYA KALALA Judith", "F", "TRANSFERRED_OUT", (10, 7)),
          ("HG-LP-3", "KABWE MBUYI Aaron", "M", "RELOCATED", (10, 30)), ("HG-COM-3", "BUKASA NUMBI Dorcas", "F", "TRANSFERRED_OUT", (11, 21)),
          ("HG-COM-3", "TSHALA NGOY Benjamin", "M", "DISCIPLINARY", (12, 3))]


class Ecole:
    def __init__(self, code, qui, blocs_tel):
        self.code, self.qui, self.jeton = code, qui, qui["jeton"]
        self.hasard, self.pris, self.tel = random.Random(f"classes/{code}"), set(), blocs_tel
        self.annee, self.niveaux, self.classes, self.titulaires = {}, {}, {}, []

    def appel(self, methode, chemin, corps=None):
        return appel(methode, chemin, corps, self.jeton)

    def ouvrir_annee(self, an, niveaux, courante):
        cycles = defaultdict(list)
        for n in niveaux:
            cycles[{"M": "MAT", "P": "PRIM", "C": "CTEB"}.get(n[0]) or n.rsplit("-", 1)[0]].append(
                {"catalogCode": n, "name": NIVEAUX[n], "classrooms": 0})
        self.appel("POST", "/provisioning/apply?dryRun=false", {
            "academicYear": {"name": f"{an}-{an + 1}", "startDate": f"{an}-09-01T00:00:00Z", "endDate": f"{an + 1}-07-02T23:59:59Z",
                             "current": courante},
            "defaultClassroomsPerLevel": 0, "grilleDifferee": True, "fees": [],
            "cycles": [{"catalogCode": c, "name": CYCLES[c], "levels": n} for c, n in cycles.items()]})
        self.annee[an] = rh.base(f"select id from academic_years where school_id = '{self.qui['ecole']}' and name = '{an}-{an + 1}'")
        for ligne in rh.base("select l.catalog_level_code, l.id, l.level_group_id from school_levels l join school_level_groups g "
                             f"on g.id = l.level_group_id where g.academic_year_id = '{self.annee[an]}'").splitlines():
            code, niv, cycle = ligne.split("|")
            self.niveaux[an, code] = niv, cycle

    def ouvrir_classe(self, an, code, nom, salle=None, titulaire=None):
        niv, cycle = self.niveaux[an, code]
        ident_classe = self.appel("POST", "/classrooms", {"schoolLevelGroupId": cycle, "schoolLevelId": niv,
                                                          "academicYearId": self.annee[an], "name": nom, "grilleId": None})["id"]
        if salle:
            self.appel("PUT", f"/classrooms/{ident_classe}/room", {"room": salle})
        if titulaire is not None:
            self.appel("PUT", f"/classrooms/{ident_classe}/homeroom-teacher", {"teacherId": self.titulaires[titulaire]})
        self.classes.setdefault((an, code), []).append(ident_classe)
        return ident_classe

    def embaucher(self):
        """Les huit titulaires : leur fiche d'agent crée l'enseignant et porte la civilité."""
        for i, (nom, post, sexe) in enumerate(TITULAIRES):
            agent = ident(f"{self.code}/agent/{i}")
            self.appel("POST", "/sync/staff-members", {"authorId": self.qui["id"], "staffMember": {
                "id": agent, "lastName": nom.upper(), "middleName": post.upper(), "firstName": PRENOMS_TITULAIRES[i].upper(), "sex": sexe,
                "birthDate": f"{1975 + i}-03-1{i}", "phoneNumber": f"+24381900{self.tel}0{i}", "city": "Kinshasa", "district": "Lukunga",
                "municipality": "Gombe", "neighborhood": "Batetela", "category": "ENSEIGNANT", "jobTitle": "Enseignant titulaire",
                "email": ENSEIGNANT if (self.code, i) == ("R", 0) else None,
                "entryDate": "2024-09-02", "branches": ["Français"], "diplomas": [], "clientUpdatedAt": a(date(2024, 9, 2))}})
            for _ in range(40):  # l'enseignant naît d'un événement, après la réponse
                enseignant = rh.base(f"select id from teachers where staff_member_id = '{agent}'")
                if enseignant:
                    break
                time.sleep(0.5)
            assert enseignant, f"aucun enseignant pour {nom} {post}"
            self.titulaires.append(enseignant)

    # ── Élèves ──
    def eleve(self, an, code, fille, nomme=None, **autres):
        rang = len(self.pris)
        while True:
            nom, post, prenom = nomme or (self.hasard.choice(NOMS), self.hasard.choice(POSTS),
                                          self.hasard.choice(FILLES if fille else GARCONS))
            if nomme or (nom, post, prenom) not in self.pris:
                break
        self.pris.add((nom, post, prenom) if (nom, post, prenom) not in self.pris else rang)
        naissance = an - 3 - list(NIVEAUX).index(code) if not code.startswith("HG") else an - 14 - int(code[-1])
        # Jamais entre le 20 décembre et le 5 janvier : les âges ne changent pas autour de la date simulée.
        ne = date(naissance, 1, 6) + timedelta(days=self.hasard.randrange(345))
        sexe = "FEMALE" if fille else "MALE"
        e = {"rang": rang, "id": ident(f"{self.code}/eleve/{rang}"), "ins": ident(f"{self.code}/inscription/{rang}"), "an": an, "niveau": code,
             "nom": nom, "post": post, "prenom": prenom, "sexe": sexe, "ne": str(ne), "le": date(an, 9, 1) + timedelta(days=rang % 3),
             "parent": self.hasard.choice(GARCONS if rang % 2 else FILLES), "lien": "FATHER" if rang % 2 else "MOTHER",
             "tel": f"+2438{self.tel}{1_000_000 + rang}"}
        if self.code == "R" and code == "P1" and (nom, post, prenom) in FICHES:
            e["ne"], e["parent"], e["lien"], tel = FICHES[nom, post, prenom]
            e["tel"] = "+243" + tel
        return {**e, **autres}

    def inscrire(self, e):
        niv, cycle = self.niveaux[e["an"], e["niveau"]]
        commun = {"firstName": e["prenom"] and e["prenom"].upper(), "lastName": e["nom"], "surname": e["post"], "dateOfBirth": e["ne"],
                  "gender": e["sexe"]}
        parents = [] if not e["parent"] else [{
            "id": ident(f"{self.code}/parent/{e['rang']}"), "firstName": e["parent"].upper(), "lastName": e["nom"], "phoneNumber": e["tel"],
            "phones": [{"number": e["tel"], "primary": True}] if e["tel"] else [], "relationshipType": e["lien"],
            "emergencyContact": True, "primaryGuardian": True}]
        appel("POST", "/sync/enrollments", {
            "authorId": self.qui["id"], "parents": parents,
            "enrollment": {"id": e["ins"], "studentId": e["id"], "schoolLevelId": niv, "schoolLevelGroupId": cycle,
                           "academicYearId": self.annee[e["an"]], "enrollmentType": "NEW_ENROLLMENT", "status": "COMPLETED",
                           "enrollmentDate": str(e["le"]), "recordedAt": a(e["le"]), **commun},
            "student": {"id": e["id"], "birthPlace": "Kinshasa", "nationality": "Congolaise (R.D. Congo)", "city": "Kinshasa",
                        "district": "Lukunga", "municipality": "Gombe", "neighborhood": "Batetela", "address": "Avenue du TNRA 2",
                        "schoolLevelId": niv, "schoolLevelGroupId": cycle, "confirmedNotDuplicate": True, **commun}}, self.jeton)

    def groupe(self, an, code, classe, filles, garcons):
        """Les élèves d'une classe : les noms des maquettes d'abord, le reste tiré au sort."""
        connus = list(NOMMES.get((self.code, code, classe), [])) if an == 2026 else []
        return [self.eleve(an, code, i < filles, connus[i] if i < len(connus) else None) for i in range(filles + garcons)]

    def mouvement(self, cle, an, code, genre, jour, couples, heure="09:00"):
        r = self.appel("POST", "/sync/classroom-movements", {"authorId": self.qui["id"], "movement": {
            "id": ident(f"{self.code}/mouvement/{cle}"), "academicYearId": self.annee[an], "schoolLevelId": self.niveaux[an, code][0],
            "kind": genre, "revertsId": None, "movedAt": a(jour, heure),
            "moves": [{"studentId": e["id"], "fromClassroomId": None, "toClassroomId": c} for e, c in couples]}})
        assert len(r["applied"]) == len(couples), (cle, r)

    def desactiver(self, e, motif, jour, precision=None):
        self.appel("POST", "/sync/enrollment-suspensions", {"authorId": self.qui["id"], "suspension": {
            "id": ident(f"{self.code}/depart/{e['rang']}"), "enrollmentId": e["ins"], "suspendedAt": a(jour), "reason": motif,
            "precision": precision}})


# ── Écoles ──
def ouvrir():
    prete = os.environ["TNRA_ETAPES_EMAIL"]
    avant = rh.base(f"select platform_admin from app_user where email = '{prete}'")
    rh.base(f"update app_user set platform_admin = true where email = '{prete}'")
    try:
        plateforme = rh.connexion(prete)["jeton"]
        for nom, code, commune, email in (("Complexe scolaire Eteelo", "GO", "Gombe", DIRECTION),
                                          ("Complexe scolaire Eteelo · Limete", "LI", "Limete", TABLEAU),
                                          ("École témoin", "TEM", "Lemba", TEMOIN), ("École vide", "VID", "Ngaliema", VIDE)):
            appel("POST", "/schools", {
                "school": {"name": nom, "country": "RDC", "city": "Kinshasa", "district": "Lukunga", "municipality": commune,
                           "address": "Avenue du TNRA 1", "phone": "+243810000001", "email": f"ecole.{code.lower()}@tnra.eteelo.test"},
                "administrator": {"email": email, "firstName": "Junior", "lastName": "Moke", "password": rh.PASSE}}, plateforme)
            rh.base(f"update schools set establishment_code = '{code}' where email = 'ecole.{code.lower()}@tnra.eteelo.test'")
        # DR4 : la direction de R entre aussi dans T.
        ecole_t = rh.base(f"select school_id from app_user where email = '{TABLEAU}'")
        appel("POST", f"/my-schools/{ecole_t}/members", {"email": DIRECTION, "role": "DIRECTOR", "title": None}, plateforme)
    finally:
        rh.base(f"update app_user set platform_admin = {avant == 't'} where email = '{prete}'")


def remplir_r():
    x = Ecole("R", rh.connexion(DIRECTION), "11")
    for role, (email, prenom, nom) in COMPTES.items():
        x.appel("POST", "/users", {"email": email, "firstName": prenom, "lastName": nom, "password": rh.PASSE, "role": role})
    x.embaucher()
    x.ouvrir_annee(2026, R, True)
    salle = 100
    for rang, (code, classes) in enumerate(R.items()):
        for k in range(len(classes)):
            salle += 1
            nu = (code, k) == ("CTEB7", 2)  # une classe sans titulaire ni salle
            x.ouvrir_classe(2026, code, NIVEAUX[code] + (f" {'ABC'[k]}" if len(classes) > 1 else ""),
                            None if nu else str(salle), None if nu else (rang - 3 + k) % 8)
    places, attente = {}, []
    for code, classes in R.items():
        for k, effectif in enumerate(classes):
            if effectif:
                places[code, k] = x.groupe(2026, code, k, *effectif)
        if code in A_PLACER:
            attente += x.groupe(2026, code, None, *A_PLACER[code])
    # Les dossiers qui piègent un affichage, tous en 2ème primaire : aucun nom de maquette n'y figure.
    p2 = places["P2", 0]
    p2[0].update(parent=None)
    p2[1].update(tel=None)
    p2[2].update(prenom=None)
    p2[4].update({c: p2[3][c] for c in ("nom", "post", "prenom")}, ne="2018-02-11")
    for e in attente:
        if e["niveau"] == "P3":
            e["le"] = date(2026, 12, 21)
    ensemble(x.inscrire, [*(e for g in places.values() for e in g), *attente])
    for code in ("P1", "P3", "HG-SCI-1"):
        couples = [(e, x.classes[2026, code][k]) for k in (0, 1) for e in places[code, k]]
        main = [c for c in couples if code == "HG-SCI-1" and (c[0]["nom"], c[0]["post"], c[0]["prenom"]) in A_LA_MAIN]
        x.mouvement(f"repartir/{code}", 2026, code, "DISTRIBUTION", date(2026, 9, 7), [c for c in couples if c not in main])
        for i, c in enumerate(main):
            x.mouvement(f"placer/{code}/{i}", 2026, code, "PLACEMENT", date(2026, 9, 14 + i), [c])
    # L'enseignant du compte donne un cours dans deux classes, et n'en voit pas d'autre.
    for classe in (x.classes[2026, "P1"][0], x.classes[2026, "P2"][0]):
        grille = x.appel("GET", f"/provisioning/classrooms/{classe}/grille")
        x.appel("PUT", f"/provisioning/classrooms/{classe}/grille", {"grilleId": premiere_grille(grille)})
        cours = x.appel("GET", f"/academics/cours?classroomId={classe}")[0]
        x.appel("PUT", f"/academics/cours/{cours['id']}/teacher", {"teacherId": x.titulaires[0]})
    return x


def premiere_grille(vue):
    """Le barème proposé pour la classe, où que la vue le range."""
    if isinstance(vue, dict):
        if vue.get("grilleId"):
            return vue["grilleId"]
        vue = list(vue.values())
    for v in vue if isinstance(vue, list) else []:
        trouve = premiere_grille(v) if isinstance(v, (dict, list)) else None
        if trouve:
            return trouve
    return None


def remplir_t():
    x = Ecole("T", rh.connexion(TABLEAU), "22")
    x.embaucher()
    motifs = ["TRANSFERRED_OUT", "DROPPED_OUT", "RELOCATED", "DISCIPLINARY", "FAMILY"]
    for an, effectifs, courante in ((2025, T_AVANT, False), (2026, T, True)):
        x.ouvrir_annee(an, effectifs, courante)
        for rang, code in enumerate(effectifs):
            x.ouvrir_classe(an, code, NIVEAUX[code] + ("" if code.startswith("HG") else " A"), str(101 + rang), (rang - 3) % 8)
        eleves, partis = [], []
        for code, (filles, garcons, inactifs) in effectifs.items():
            eleves += x.groupe(an, code, 0, filles, garcons)
            if an == 2025:
                partis += [(x.eleve(an, code, i % 2 == 0), motifs[(len(partis) + i) % 5],
                            date(2025, 10, 6) + timedelta(days=9 * (len(partis) + i))) for i in range(inactifs)]
        if an == 2026:
            partis = [(x.eleve(an, code, sexe == "F", tuple(nom.split())), motif, date(2026, *jour)) for code, nom, sexe, motif, jour in PARTIS]
        ensemble(x.inscrire, [*eleves, *(e for e, _, _ in partis)])
        for e, motif, jour in partis:
            x.desactiver(e, motif, jour, "Frais non réglés" if motif == "OTHER" else None)
    return x


def remplir_temoin():
    """L'homonyme de R, une classe unique ouverte après les inscriptions, et un élève de sexe OTHER."""
    x = Ecole("TEMOIN", rh.connexion(TEMOIN), "33")
    x.ouvrir_annee(2026, ["P1", "P2", "P4"], True)
    x.ouvrir_classe(2026, "P1", "1ère primaire")
    for lettre in "AB":
        x.ouvrir_classe(2026, "P4", f"4ème primaire {lettre}")
    eleves = [x.eleve(2026, "P1", True, ("KASENGA", "MBOMBO", "Grâce")), *(x.eleve(2026, "P2", i % 2 == 0) for i in range(6)),
              x.eleve(2026, "P4", False, sexe="OTHER"), *(x.eleve(2026, "P4", i % 2 == 0) for i in range(5))]
    ensemble(x.inscrire, eleves)
    x.ouvrir_classe(2026, "P2", "2ème primaire")
    return x


def remplir_vide():
    """Une année ouverte et un niveau, mais ni classe ni élève : sans année, l'app renvoie à la Configuration."""
    Ecole("VIDE", rh.connexion(VIDE), "44").ouvrir_annee(2026, ["P1"], True)


# ── Contrôle ──
def egal(quoi, vu, attendu):
    assert vu == attendu, f"{quoi} : {vu} au lieu de {attendu}"


def flux(x, chemin, **filtre):
    """Tout un flux, page par page, lu comme la tablette."""
    lignes, curseur = [], ""
    while True:
        page = x.appel("GET", chemin + ("&" if "?" in chemin else "?") + "size=200" + (f"&cursor={curseur}" if curseur else ""))
        lignes += page["items"]
        curseur = page.get("nextCursor")
        if not page.get("hasMore"):
            return [ligne for ligne in lignes if all(ligne[c] == v for c, v in filtre.items())]


def compter(x, an):
    membres = rh.base("select m.status, m.student_gender, count(*) from classroom_members m "
                      f"where m.academic_year_id = '{x.annee[an]}' group by 1, 2").splitlines()
    n = Counter({tuple(ligne.split("|")[:2]): int(ligne.split("|")[2]) for ligne in membres})
    actifs = [n["ACTIVE", s] for s in ("FEMALE", "MALE")]
    classes, inscrits = rh.base(f"select (select count(*) from classrooms where academic_year_id = '{x.annee[an]}'), "
                                f"(select count(*) from enrollments where academic_year_id = '{x.annee[an]}')").split("|")
    ecart = rh.base("select count(*) from classrooms c where academic_year_id = '%s' and (total_count, female_count, male_count) <> "
                    "(select count(*), count(*) filter (where student_gender = 'FEMALE'), count(*) filter (where student_gender = 'MALE') "
                    "from classroom_members m where m.classroom_id = c.id and m.status = 'ACTIVE')" % x.annee[an])
    egal("compteurs des classes", ecart, "0")
    return [int(classes), sum(actifs), *actifs, sum(v for (statut, _), v in n.items() if statut == "INACTIVE"), int(inscrits)]


def verifier(r, t, temoin):
    egal("R : classes, placés, filles, garçons, désactivés, inscrits", compter(r, 2026), [27, 328, 178, 150, 0, 328 + 115])
    egal("T 2026-2027", compter(t, 2026), [21, 324, 183, 141, 13, 337])
    egal("T 2025-2026", compter(t, 2025), [21, 297, 168, 129, 21, 318])
    egal("année en cours de T", rh.base(f"select name from academic_years where school_id = '{t.qui['ecole']}' and is_current"), "2026-2027")
    for code, classes in R.items():
        vus = [rh.base(f"select female_count || ' ' || male_count from classrooms where id = '{c}'") for c in r.classes[2026, code]]
        egal(f"R {code}", vus, ["%d %d" % (e or (0, 0)) for e in classes])
    motifs = Counter(rh.base("select s.reason from enrollment_suspensions s join enrollments e on e.id = s.enrollment_id "
                             f"where e.academic_year_id = '{t.annee[2026]}'").splitlines())
    egal("motifs de T", dict(motifs), {"OTHER": 1, "TRANSFERRED_OUT": 6, "DROPPED_OUT": 1, "RELOCATED": 2, "DISCIPLINARY": 3})
    egal("placés à la main", rh.base(f"select count(*) from classroom_members where academic_year_id = '{r.annee[2026]}' and placement = 'MANUAL'"), "4")
    egal("mouvements lus par le flux",
         Counter(m["kind"] for m in flux(r, f"/sync/classroom-movements?academicYearId={r.annee[2026]}") if m["kind"] in ("DISTRIBUTION", "PLACEMENT")),
         {"DISTRIBUTION": 3, "PLACEMENT": 4})
    egal("témoin : placés, inscrits", [compter(temoin, 2026)[i] for i in (0, 5)], [4, 13])
    droits(r)
    print("Classes de test prêtes : R 328 placés et 115 à placer, T 324 et 297, un témoin, une école vide.")


def droits(r):
    """DR9 : le secrétariat déplace des élèves (seule la classe inconnue est refusée) mais ne crée pas de classe."""
    qui = rh.connexion(COMPTES["SECRETARY"][0])
    niv, cycle = r.niveaux[2026, "M3"]
    appel("POST", "/classrooms", {"schoolLevelGroupId": cycle, "schoolLevelId": niv, "academicYearId": r.annee[2026], "name": "Refusée",
                                  "grilleId": None}, qui["jeton"], attendu=403)
    appel("POST", "/sync/classroom-movements", {"authorId": qui["id"], "movement": {
        "id": ident("droits"), "academicYearId": r.annee[2026], "schoolLevelId": niv, "kind": "PLACEMENT", "revertsId": None,
        "movedAt": a(date(2026, 12, 28)), "moves": [{"studentId": ident("R/eleve/0"), "fromClassroomId": None,
                                                    "toClassroomId": ident("classe inconnue")}]}}, qui["jeton"], attendu=422)


def remplir():
    if rh.base(f"select count(*) from app_user where email = '{DIRECTION}'") != "0":
        raise SystemExit("Jeu déjà en place : repartir d'une base neuve.")
    ouvrir()
    ecoles = remplir_r()
    print("R remplie", flush=True)
    tableau = remplir_t()
    print("T remplie", flush=True)
    remplir_vide()
    verifier(ecoles, tableau, remplir_temoin())


if __name__ == "__main__":
    remplir()
