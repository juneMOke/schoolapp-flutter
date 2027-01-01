"""Remplit la base du TNRA Finances v2, au samedi 5 septembre 2026, 16 h 50 : celle des maquettes.

Trois écoles. GO, « Complexe scolaire Eteelo · Gombe » : 478 élèves, quatre frais par classe, 529 versements
valides et 7 annulés depuis l'ouverture de la caisse. TE, témoin : un versement qui ne doit se voir nulle part.
VI : des élèves, aucun frais ni versement.

Par l'API : écoles, comptes, structure, barème (la v2 facture elle-même les inscrits), taux, caisses, versements,
annulations. En base : les élèves et leurs tuteurs, et l'oubli du motif de deux annulations, que l'API refuse
désormais. Le script relit les totaux par les routes des écrans et s'arrête au premier écart.

Le bandeau compte en espèces seulement : la maquette mêle parfois mobile money et caisse, le jeu suit ses tuiles.
À lancer sur une base NEUVE, par tnra/horloge/horloge.sh jeu finances. Étapes : ecoles, eleves, bareme, avant,
versements, controle."""
import os
import sys
import time
from collections import defaultdict
from datetime import date, timedelta

from multi_ecole import (EQUIPE, PASSE, SESSIONS, a, alea, appel, base, connexion, courriel, ensemble, lignes, partager, regler,
                         valeurs)
from multi_ecole import ident as _ident

JOUR, OUVERTURE = date(2026, 9, 5), date(2026, 8, 3)
TAUX = 2850
DIRECTION, CAISSE = os.environ["TNRA_DIRECTION_EMAIL"], os.environ["TNRA_CAISSE_EMAIL"]
COMPTABLE, VIDE = os.environ["TNRA_COMPTABLE_EMAIL"], os.environ["TNRA_VIDE_EMAIL"]
TEMOIN = courriel("direction.fin-temoin")

NIVEAUX = {"M1": ("1ère maternelle", 30), "M2": ("2ème maternelle", 28), "M3": ("3ème maternelle", 28),
           "P1": ("1ère primaire", 40), "P2": ("2ème primaire", 38), "P3": ("3ème primaire", 36),
           "P4": ("4ème primaire", 34), "P5": ("5ème primaire", 34), "P6": ("6ème primaire", 32),
           "CTEB7": ("7ème EB", 48), "CTEB8": ("8ème EB", 46), "HG-SCI-1": ("1ère humanités", 44),
           "HG-SCI-2": ("2ème humanités", 40)}
CODES = list(NIVEAUX)
CYCLES = {"MAT": ("Maternelle", CODES[:3]), "PRIM": ("Primaire", CODES[3:9]), "CTEB": ("Secondaire", CODES[9:11]),
          "HG-SCI": ("Humanités", CODES[11:])}
# Le barème des maquettes : nom, nature, devise, montants (maternelle, primaire, secondaire), échéances.
# Les frais d'inscription y sont dus le 20 août ; ici le 3, premier jour de l'année : c'est ce qui en fait, pour le
# serveur comme pour l'app, un frais « à payer à l'inscription ».
BAREME = [("Frais d'inscription", "REGISTRATION", "CDF", (70_000, 85_000, 115_000), (OUVERTURE,)),
          ("Frais de scolarité", "TUITION", "USD", (180, 240, 360), (date(2026, 9, 1), date(2027, 1, 15), date(2027, 4, 15))),
          ("Fournitures scolaires", "BOOKS", "USD", (30, 40, 55), (date(2026, 9, 1),)),
          ("Activités parascolaires", "ACTIVITY", "USD", (15, 20, 25), (date(2026, 10, 1), date(2027, 2, 1)))]

NOMS = ("Tshala Lukusa Mputu Ntumba Mbala Kalonji Banza Kapinga Bofunda Nkulu Mwadi Kayembe Mbuyi Kasongo Mujinga "
        "Ngoy Kasenda Mutombo Tshibangu Mukendi Kitenge Lokwa Ilunga").split()
POSTS = "Nsimba Kalala Kanku Tshiala Muteba Mbuyi Lwanga Mwamba Wembo Ntumba Kasongo Bakonga Luzolo Tshibola".split()
GARCONS = "Emmanuel Daniel Benjamin Jonathan Patrick Serge Samuel Trésor Gloire Exaucé Junior David Nathan Michel Éric".split()
FILLES = "Merveille Chantal Sarah Ruth Divine Nathalie Esther Grâce Rachel Naomie Dorcas Déborah Bénie Céline Bénédicte".split()

# Les élèves que les maquettes nomment : nom, genre, classe, matricule, déjà payé en dollars et en francs
# (None : rien d'imposé, ses versements sont dans DU_JOUR ou ANNULES).
NOMMES = [
    ("Banza Kasongo Josué", "M", "P1", 114, 20, 85_000), ("Banza Lwanga Jonathan", "M", "P1", 104, 260, 42_500),
    ("Ilunga Ntumba Grâce", "F", "P1", 119, 14, 29_000), ("Kalonji Wembo Emmanuel", "M", "P1", 113, 40, 85_000),
    ("Kapinga Bakonga Éric", "M", "P1", 96, 240, 29_000), ("Kapinga Kasongo Michel", "M", "P1", 105, 40, 85_000),
    ("Kasenda Kalala Patrick", "M", "P1", 125, 20, 85_000), ("Kasenda Kasongo Bénédicte", "F", "P1", 112, 280, 29_000),
    ("Kasenda Lwanga Patrick", "M", "P1", 116, 40, 85_000), ("Kasenda Nsimba Sarah", "F", "P1", 115, 0, 85_000),
    ("Kasenda Tshiala Serge", "M", "P1", 110, 280, 85_000), ("Kayembe Nsimba Nathalie", "F", "P1", 92, 40, 85_000),
    ("Kayembe Ntumba Michel", "M", "P1", 106, 20, 85_000), ("Kayembe Wembo Michel", "M", "P1", 89, 40, 85_000),
    ("Lukusa Kalala Patrick", "M", "P1", 109, 260, 0),
    ("Kabongo Bakonga Esther", "F", "M2", 35, 225, 70_000), ("Kabongo Bakonga Nathalie", "F", "M2", 37, 30, 70_000),
    ("Kabongo Bakonga Patrick", "M", "P6", 289, 40, 85_000), ("Kabongo Kalala Sarah", "F", "M1", 30, 0, 35_000),
    ("Kabongo Kalala Serge", "M", "P2", 130, 300, 42_500), ("Kabongo Kanku Michel", "M", "HG-SCI-1", 410, 360, 39_000),
    ("Kabongo Kasongo Michel", "M", "M2", 32, 60, 24_000),
    ("Ngoy Wembo Merveille", "F", "P6", 305, None, None), ("Kasenda Ntumba Esther", "F", "CTEB8", 425, None, None),
    ("Mbala Mwamba Divine", "F", "P4", 226, None, None), ("Tshala Mwamba Divine", "F", "M1", 27, None, None),
    ("Kalonji Ntumba Nathalie", "F", "M2", 51, None, None), ("Banza Mbuyi Josué", "M", "P2", 147, None, None),
    ("Lukusa Nsimba Ruth", "F", "P5", 291, None, None), ("Mbuyi Mwamba Éric", "M", "P2", 139, None, None),
    ("Kapinga Kasongo Merveille", "F", "CTEB7", 379, None, None), ("Ilunga Mwamba Esther", "F", "P6", 303, None, None),
    ("Kalonji Wembo Michel", "M", "CTEB8", 433, None, None), ("Mujinga Nsimba Daniel", "M", "CTEB7", 380, None, None),
    ("Kayembe Bakonga Esther", "F", "M2", 41, None, None), ("Kasenda Lwanga Prince", "M", "CTEB7", 381, None, None),
    ("Mbuyi Ntumba Éric", "M", "M3", 60, None, None), ("Nkulu Muteba Serge", "M", "CTEB8", 434, None, None),
    ("Mbuyi Kalala Ruth", "F", "HG-SCI-2", 460, None, None)]

# Espèces : totaux des tuiles. Septembre jour par jour, au prorata des barres ; le reste d'août est réparti.
S = [date(2026, 9, j) for j in (1, 2, 3, 4, 5)]
SAMEDI = date(2026, 8, 29)
ESPECES = {"USD": dict(total=31_588, recus=227, fixes={S[0]: 1_007, S[1]: 738, S[2]: 2_420, S[3]: 1_656, S[4]: 4_016, SAMEDI: 2_076},
                       debut=1_353, recus_sept=(8, 6, 14, 11, 29)),
           "CDF": dict(total=42_374_500, recus=192, fixes={S[0]: 892_500, S[1]: 2_232_000, S[2]: 2_530_000, S[3]: 3_940_000,
                                                         S[4]: 7_762_500, SAMEDI: 3_589_500},
                       debut=653_000, recus_sept=(5, 9, 10, 13, 24))}
MOBILE = {"USD": (8_317, 62, 1_979, 17, 210, 5), "CDF": (3_408_500, 48, 987_000, 14, 212_500, 3)}  # an, mois, jour ; francs : l'inscription seule
AVANT = {"USD": 26_534, "CDF": 32_628_365}

# Le samedi 5, tel que le journal le montre. Imputations : (nature, montant) dans la devise du frais.
DU_JOUR = [  # élève, heure, qui, devise reçue, montant reçu, imputations, monnaie rendue en francs
    ("Ngoy Wembo Merveille", "15:11", "BOFUNDA", "CDF", 85_000, [("REGISTRATION", 85_000)], 0),
    ("Kasenda Ntumba Esther", "15:01", "BOFUNDA", "USD", 53, [("BOOKS", 28), ("ACTIVITY", 25)], 0),
    ("Mbala Mwamba Divine", "14:58", "ILUNGA", "CDF", 42_500, [("REGISTRATION", 42_500)], 0),
    ("Tshala Mwamba Divine", "14:55", "MOKE", "CDF", 24_000, [("REGISTRATION", 24_000)], 0),
    ("Kalonji Ntumba Nathalie", "14:53", "MOKE", "USD", 220, [("REGISTRATION", 70_000), ("TUITION", 180), ("BOOKS", 15)], 1_500),
    ("Banza Mbuyi Josué", "14:45", "MOKE", "USD", 254, [("TUITION", 240), ("BOOKS", 14)], 0),
    ("Lukusa Nsimba Ruth", "14:33", "MOKE", "USD", 15, [("REGISTRATION", 42_750)], 0)]
MOBILES_DU_JOUR = [("Mbuyi Mwamba Éric", "16:45", "AIRTEL_MONEY", 70), ("Kapinga Kasongo Merveille", "16:17", "ORANGE_MONEY", 75),
                   ("Ilunga Mwamba Esther", "15:21", "AIRTEL_MONEY", 10)]
D8 = lambda j: date(2026, 8, j)  # noqa: E731
ANNULES = [  # élève, perçu le, devise, montant, nature, annulé le, motif (None : l'ancien oubli), précision
    ("Kalonji Wembo Michel", (S[4], "09:47"), "CDF", 57_500, "REGISTRATION", (S[4], "12:16"), "WRONG_ALLOCATION", None),
    ("Mujinga Nsimba Daniel", (S[4], "09:12"), "USD", 55, "BOOKS", (S[4], "10:31"), "WRONG_STUDENT", None),
    ("Kayembe Bakonga Esther", (S[2], "10:05"), "USD", 60, "TUITION", (S[3], "09:20"), None, None),
    ("Kasenda Lwanga Prince", (S[0], "11:40"), "CDF", 115_000, "REGISTRATION", (S[0], "12:02"), "WRONG_CURRENCY", None),
    ("Mbuyi Ntumba Éric", (D8(31), "08:50"), "CDF", 70_000, "REGISTRATION", (D8(31), "15:10"), "DUPLICATE", None),
    ("Nkulu Muteba Serge", (D8(24), "09:30"), "USD", 55, "BOOKS", (D8(24), "14:00"), "OTHER", "Le parent a payé pour un autre enfant"),
    ("Mbuyi Kalala Ruth", (D8(7), "11:28"), "USD", 360, "TUITION", (D8(8), "10:16"), None, None)]


def ident(cle):
    return _ident(f"finances/{cle}")


def ecole(code):
    ici, email = lignes("select s.id, u.email from schools s join app_user u on u.school_id = s.id and u.role = 'DIRECTOR' "
                        f"where s.establishment_code = '{code}' order by u.created_at limit 1")[0]
    annees = {nom[:4]: i for i, nom in lignes(f"select id, name from academic_years where school_id = '{ici}'")}
    return {**connexion(email), "ecole": ici, "code": code, "annee": annees.get("2026"), "avant": annees.get("2025")}


# ── 1. Écoles, comptes, structure ──
def etape_ecoles():
    if base("select count(*) from app_user") != "0":
        raise SystemExit("Jeu déjà en place : repartir d'une base neuve.")
    regler(date(2025, 7, 1), "08:00")
    base("create extension if not exists pgcrypto")
    base("insert into app_user (id, email, password, first_name, last_name, role, school_id, platform_admin, created_by) "
         f"select '{ident('equipe')}', '{EQUIPE}', '{{bcrypt}}' || crypt($p${PASSE}$p$, gen_salt('bf', 10)), 'Grâce', 'Lukusa', "
         "'DIRECTOR', id, true, 'SYSTEM' from schools limit 1")
    base("drop extension pgcrypto")
    equipe = connexion(EQUIPE)
    for code, nom, email in (("GO", "Complexe scolaire Eteelo · Gombe", DIRECTION), ("TE", "École témoin", TEMOIN),
                             ("VI", "École sans frais", VIDE)):
        appel("POST", "/schools", {
            "school": {"name": nom, "country": "RDC", "city": "Kinshasa", "district": "Lukunga", "municipality": "Gombe",
                       "address": "Avenue du TNRA 1", "phone": f"+24381455{len(code + nom):04}",
                       "email": courriel(f"ecole.fin-{code.lower()}")},
            "administrator": {"email": email, "firstName": "Junior", "lastName": "Moke", "password": PASSE}}, equipe)
        base(f"update schools set establishment_code = '{code}' where email = '{courriel(f'ecole.fin-{code.lower()}')}'")
        for annee in ("2025", "2026"):
            structurer(ecole(code), annee)
        print(code, "prête", flush=True)
    qui = ecole("GO")
    for email, prenom, nom, role in ((CAISSE, "Céline", "Ilunga", "ACCOUNTANT"), (COMPTABLE, "Alain", "Bofunda", "ACCOUNTANT"),
                                     (os.environ["TNRA_PREFET_EMAIL"], "Alain", "Mukendi", "ACADEMIC_ADMIN"),
                                     (os.environ["TNRA_ENSEIGNANT_EMAIL"], "Ruth", "Mayala", "TEACHER")):
        appel("POST", "/users", {"email": email, "firstName": prenom, "lastName": nom, "password": PASSE, "role": role}, qui)


def structurer(qui, annee):
    base(f"update academic_years set is_current = false where school_id = '{qui['ecole']}'")
    appel("POST", "/provisioning/apply?dryRun=false", {
        "academicYear": {"name": f"{annee}-{int(annee) + 1}", "startDate": f"{annee}-08-03T00:00:00Z",
                         "endDate": f"{int(annee) + 1}-07-02T23:59:59Z", "current": True},
        "defaultClassroomsPerLevel": 1, "grilleDifferee": True,
        "cycles": [{"catalogCode": c, "name": nom, "levels": [{"catalogCode": k, "name": NIVEAUX[k][0], "classrooms": 1} for k in codes]}
                   for c, (nom, codes) in CYCLES.items()], "fees": []}, qui)
    # La maquette range les humanités sous « Secondaire », comme une école montée avant le catalogue par option.
    an = base(f"select id from academic_years where school_id = '{qui['ecole']}' and name like '{annee}-%'")
    sec, hum = (base(f"select id from school_level_groups where academic_year_id = '{an}' and name = '{x}'") for x in ("Secondaire", "Humanités"))
    base(f"""begin;
update school_levels set level_group_id = '{sec}', display_order = display_order + 8 where level_group_id = '{hum}';
update classrooms set school_level_group_id = '{sec}' where school_level_group_id = '{hum}';
delete from school_level_groups where id = '{hum}';
update classrooms c set name = l.name, capacity = 50 from school_levels l where l.id = c.school_level_id and c.academic_year_id = '{an}';
commit;""")


def salles(annee):
    return {k: (niv, cycle, salle) for k, niv, cycle, salle in lignes(
        "select l.catalog_level_code, l.id, l.level_group_id, c.id from school_levels l join classrooms c on c.school_level_id = l.id "
        f"where c.academic_year_id = '{annee}'")}


# ── 2. Élèves et tuteurs ──
def liste():
    """Les 478 élèves de GO : [{nom, post, prenom, genre, niveau, numero, usd, cdf, tuteur}]."""
    h, eleves, vus = alea("finances", "eleves"), [], set()
    for nom, genre, niveau, numero, usd, cdf in NOMMES:
        n, p, pr = nom.split()
        eleves.append(dict(nom=n, post=p, prenom=pr, genre=genre, niveau=niveau, numero=numero, usd=usd, cdf=cdf, nomme=True))
        vus.add((n, p, pr))
    libres = iter(sorted(set(range(1, 479)) - {e["numero"] for e in eleves}))
    # La première page de la 1ère primaire est celle de la maquette : les autres viennent après « Lukusa Kalala ».
    for niveau, (_, combien) in NIVEAUX.items():
        for i in range(combien - sum(e["niveau"] == niveau for e in eleves[:len(NOMMES)])):
            genre = "FM"[i % 2]
            while True:
                n = (h.choice([x for x in NOMS if niveau != "P1" or x > "Lukz"]), h.choice(POSTS), h.choice(FILLES if genre == "F" else GARCONS))
                if n not in vus and n[0] != n[1]:
                    break
            vus.add(n)
            eleves.append(dict(nom=n[0], post=n[1], prenom=n[2], genre=genre, niveau=niveau, numero=next(libres), usd=None, cdf=None, nomme=False))
    for e in eleves:
        e["id"] = ident(f"GO/eleve/{e['numero']}")
        mere = e["numero"] % 2 == 0
        e["tuteur"] = (e["nom"], POSTS[e["numero"] % len(POSTS)], "Sarah" if mere else "Daniel", f"+24389{e['numero']:07}", mere)
        if e["numero"] == 114:
            e["tuteur"] = ("Banza", "Wembo", "Sarah", "+243845983765", True)
    # Les maquettes montrent des matricules abrégés, sans matricule de l'année. Un élève qu'elles ne nomment pas porte
    # le vrai format du serveur, d'où se compose l'annuel (GO-P5-000123).
    e = next(e for e in eleves if e["niveau"] == "P5" and not e["nomme"])
    e["matricule"] = f"GO-2026-{e['numero']:06}"
    assert len(eleves) == 478
    return eleves


def inscrire(qui, eleves, annee, code, parents=True):
    ici = salles(annee)
    quand = a(OUVERTURE if annee == qui["annee"] else date(2025, 8, 3), "07:30")
    rangees = [(e["id"], ident(f"{code}/{annee}/{e['numero']}"), e["nom"].upper(), e["post"].upper(), e["prenom"].upper(),
                "FEMALE" if e["genre"] == "F" else "MALE", str(date(2022 - CODES.index(e["niveau"]), 1 + e["numero"] % 12, 3 + e["numero"] % 25)),
                *ici[e["niveau"]], e.get("matricule") or f"{code}-26-{e['numero']:04}", f"INS-{code}-{annee[:4]}-{e['numero']:04}") for e in eleves]
    tuteurs = [(ident(f"{code}/parent/{e['numero']}"), e["id"], e["tuteur"][2].upper(), e["tuteur"][0].upper(), e["tuteur"][1].upper(),
                e["tuteur"][3], "MOTHER" if e["tuteur"][4] else "FATHER", f"PF-{code}-{e['numero']:04}") for e in eleves]
    suite = "" if not parents else f"""
create temp table p as select id::uuid, eleve::uuid, prenom, nom, post, tel, lien, numero from (values {valeurs(tuteurs)})
  v(id, eleve, prenom, nom, post, tel, lien, numero);
insert into parents (id, first_name, last_name, surname, identification_number, city, phone_number, school_id)
select id, prenom, nom, post, numero, 'Kinshasa', tel, '{qui['ecole']}' from p;
insert into parent_phones (id, school_id, parent_id, e164, is_primary, position) select gen_random_uuid(), '{qui['ecole']}', id, tel, true, 0 from p;
insert into student_parent (student_id, parent_id) select eleve, id from p;
insert into student_parent_relationship (student_id, parent_id, relationship_type, emergency_contact, primary_guardian)
select eleve, id, lien, true, true from p;"""
    base(f"""begin;
create temp table e as select id::uuid, ins::uuid, nom, post, prenom, genre, ne::date, niv::uuid, gid::uuid, salle::uuid, matricule, code
  from (values {valeurs(rangees)}) v(id, ins, nom, post, prenom, genre, ne, niv, gid, salle, matricule, code);
insert into students (id, created_at, created_by, matriculation_number, first_name, last_name, surname, gender, date_of_birth, birth_place,
  nationality, city, district, municipality, neighborhood, school_level_id, school_level_group_id, school_id)
select id, '{quand}', 'tnra', matricule, prenom, nom, post, genre, ne, 'Kinshasa', 'Congolaise (R.D. Congo)', 'Kinshasa', 'Lukunga', 'Gombe', 'Batetela',
  niv, gid, '{qui['ecole']}' from e on conflict (id) do update set school_level_id = excluded.school_level_id, school_level_group_id = excluded.school_level_group_id;
insert into enrollments (id, student_id, school_level_id, school_level_group_id, academic_year_id, status, enrollment_code, enrollment_date, first_name,
  last_name, surname, date_of_birth, gender, enrollment_type, school_id, created_at, created_by, recorded_at)
select ins, id, niv, gid, '{annee}', 'COMPLETED', code, '{quand[:10]}', prenom, nom, post, ne, genre, 'NEW_ENROLLMENT', '{qui['ecole']}', '{quand}',
  'tnra', '{quand}' from e;
insert into classroom_members (created_at, created_by, student_id, classroom_id, academic_year_id, student_first_name, student_last_name,
  student_middle_name, student_gender, version, status, school_id)
select '{quand}', 'tnra', id, salle, '{annee}', prenom, nom, post, genre, 0, 'ACTIVE', '{qui['ecole']}' from e;
{suite}
update classrooms c set total_count = x.t, female_count = x.f, male_count = x.t - x.f from (select classroom_id, count(*) t,
  count(*) filter (where student_gender = 'FEMALE') f from classroom_members where academic_year_id = '{annee}' and status = 'ACTIVE' group by 1) x
  where x.classroom_id = c.id;
commit;""")


def une_poignee(code):
    return [dict(nom="Invisible", post="Ailleurs", prenom=f"Paul{'abc'[i]}", genre="M", niveau="P4", numero=i + 1, id=ident(f"{code}/eleve/{i}"),
                 tuteur=("Invisible", "Ailleurs", "Marie", f"+24388{ord(code[0])}0000{i}", True)) for i in range(3)]


def etape_eleves():
    regler(OUVERTURE, "06:30")
    qui = ecole("GO")
    inscrire(qui, liste(), qui["annee"], "GO")
    for code in ("TE", "VI"):
        qui = ecole(code)
        inscrire(qui, une_poignee(code), qui["annee"], code)


# ── 3. Barème, taux, caisses ──
def parts(total, combien):
    """« Répartir à parts égales », en centimes, le reste à la dernière."""
    quotient = total * 100 // combien
    return [quotient] * (combien - 1) + [total * 100 - quotient * (combien - 1)]


def etape_bareme():
    regler(OUVERTURE, "06:45")
    for code in ("GO", "TE"):
        qui = ecole(code)
        niveaux = {k: niv for k, (niv, *_x) in salles(qui["annee"]).items()}
        for nom, nature, devise, montants, dates in BAREME:
            r = appel("POST", "/finance/fee-items", {
                "academicYearId": qui["annee"], "name": nom, "feeCode": nature, "currency": devise,
                "levels": [{"schoolLevelId": niveaux[k], "totalInCents": m * 100, "installments": [
                    {"rank": i + 1, "dueDate": str(d), "amountInCents": x} for i, (d, x) in enumerate(zip(dates, parts(m, len(dates))))]}
                    for k in CODES for m in [montants[0 if k[0] == "M" else 1 if k[0] == "P" else 2]]]}, qui)
            print(code, nom, r["retroactive"].get("createdCharges"), "créances", flush=True)
        appel("POST", "/finance/exchange-rates", {"devisePivot": "USD", "deviseRecue": "CDF", "taux": TAUX}, qui)
        for devise, montant in (("USD", 500), ("CDF", 400_000)):
            appel("POST", "/treasury/cash-registers", {"currency": devise, "openingAmountInCents": montant * 100}, qui)


# ── 4. Versements ──
class Compte:
    """Un élève et ce qu'il doit encore, tranche par tranche, en centimes."""

    def __init__(self, e, salle):
        self.e, self.salle, self.creances = e, salle, []

    def reste(self, devise, nature=None):
        return sum(c["reste"] for c in self.creances if c["devise"] == devise and nature in (None, c["nature"]))

    def imputer(self, devise, centimes, nature=None):
        """Les tranches dans l'ordre des échéances ; l'inscription ne se paie en dollars que si on le demande."""
        sortie = []
        for c in self.creances:
            if centimes and c["devise"] == devise and nature in (None, c["nature"]) and c["reste"]:
                x = min(centimes, c["reste"])
                c["reste"] -= x
                centimes -= x
                sortie.append((c, x))
        assert not centimes, (self.e["nom"], self.e["prenom"], devise, nature, centimes)
        return sortie


def comptes(qui, annee, eleves):
    ici = salles(annee)
    par = {e["id"]: Compte(e, None) for e in eleves}
    for eleve, i, tarif, nature, libelle, devise, du, niveau in lignes(
            "select c.student_id, c.id, c.fee_tariff_id, c.fee_code, c.label, c.currency, c.expected_amount_in_cents, l.catalog_level_code "
            f"from student_charges c join school_levels l on l.id = c.school_level_id where c.academic_year_id = '{annee}' "
            "order by c.due_at, c.installment_rank, c.fee_code"):
        if eleve in par:
            par[eleve].salle = ici[niveau][2]
            par[eleve].creances.append(dict(id=i, tarif=tarif, nature=nature, libelle=libelle, devise=devise, reste=int(du)))
    return par


def verser(auteur, annee, compte, cle, quand, recus, imputations, rendu=0, payeur=True, **plus):
    """`recus` : [(devise reçue, centimes, pivot, taux, arrondi)] ; `imputations` : [(créance, centimes)]."""
    e, dus = compte.e, defaultdict(int)
    for c, x in imputations:
        dus[c["devise"]] += x
    nom, post, prenom, tel, _ = e["tuteur"]
    corps = {"payment": {
        "id": ident(f"versement/{cle}"), "studentId": e["id"], "academicYearId": annee, "classroomId": compte.salle,
        "amounts": [{"amountInCents": x, "currency": d} for d, x in dus.items()],
        "tenders": [{"id": ident(f"versement/{cle}/recu/{i}"), "amountInCents": x, "currency": d, "pivotCurrency": p, "rate": t, "roundingInCents": r}
                    for i, (d, x, p, t, r) in enumerate(recus)],
        "method": "CASH", "paidAt": quand, "changeGiven": [{"amountInCents": rendu * 100, "currency": "CDF"}] if rendu else None,
        **({"payerFirstName": prenom, "payerLastName": nom, "payerMiddleName": post, "payerPhoneNumber": tel} if payeur else {}), **plus},
        "allocations": [{"id": ident(f"versement/{cle}/{i}"), "studentChargeId": c["id"], "feeTariffId": c["tarif"], "feeCode": c["nature"],
                         "studentChargeLabel": c["libelle"], "amountInCents": x, "currency": c["devise"]} for i, (c, x) in enumerate(imputations)],
        "authorId": auteur["id"]}
    appel("POST", "/sync/payments", corps, auteur)
    return corps["payment"]["id"]


def recu_en_dollars(compte, dollars):
    return [("USD", dollars * 100, "USD", 1, 0)], compte.imputer("USD", dollars * 100)


def recu_en_francs(compte, francs):
    """D'abord l'inscription, due en francs ; le surplus règle des frais en dollars, au taux du jour."""
    direct = min(francs * 100, compte.reste("CDF"))
    recus, imputations = [], compte.imputer("CDF", direct) if direct else []
    if direct:
        recus.append(("CDF", direct, "CDF", 1, 0))
    if surplus := francs * 100 - direct:
        dollars = (surplus * 2 + TAUX) // (2 * TAUX)
        recus.append(("CDF", surplus, "USD", TAUX, surplus - dollars * TAUX))
        imputations += compte.imputer("USD", dollars)
    return recus, imputations


def jours(debut, fin):
    return [j for j in (debut + timedelta(days=i) for i in range((fin - debut).days + 1)) if j.weekday() != 6]


def plan(devise, reserve):
    """{jour: [montants]} des reçus en espèces laissés au hasard, une fois retirés ceux des élèves nommés."""
    p, h, pas = ESPECES[devise], alea("finances", "plan", devise), 1 if devise == "USD" else 500
    aout = [j for j in jours(OUVERTURE, D8(31)) if j != SAMEDI]
    debut, suite = aout[:3], aout[3:]
    totaux = dict(p["fixes"])
    totaux.update(zip(debut, partager(p["debut"], 3, pas, h)))
    reste = p["total"] - sum(totaux.values())
    poids = [h.uniform(.35, 1.6) for _ in suite]
    parts_ = [int(reste * x / sum(poids)) // pas * pas for x in poids]
    parts_[-1] += reste - sum(parts_)
    totaux.update(zip(suite, parts_))
    recus = dict(zip(S, p["recus_sept"]))
    manque = p["recus"] - sum(recus.values())
    aout.append(SAMEDI)
    en_aout = sum(totaux[j] for j in aout)
    for j in aout:
        recus[j] = max(1, round(manque * totaux[j] / en_aout))
    recus[SAMEDI] += manque - sum(recus[j] for j in aout)
    sortie = {}
    for j in sorted(totaux):
        total, combien = totaux[j] - sum(reserve[j]), recus[j] - len(reserve[j])
        assert total >= combien * pas and (combien > 0 or total == 0), (devise, j, totaux[j], recus[j], reserve[j])
        sortie[j] = partager(total, combien, pas, h) if combien else []
    return sortie


def etape_versements():
    qui, eleves = ecole("GO"), liste()
    par = comptes(qui, qui["annee"], eleves)
    nommes = {f"{c.e['nom']} {c.e['post']} {c.e['prenom']}": c for c in par.values() if c.e["nomme"]}
    auteurs = {"MOKE": qui, "ILUNGA": connexion(CAISSE), "BOFUNDA": connexion(COMPTABLE)}
    h, reserve, gestes = alea("finances", "versements"), {"USD": defaultdict(list), "CDF": defaultdict(list)}, defaultdict(list)
    heure = lambda: f"{h.randrange(8, 14)}:{h.randrange(60):02}"  # noqa: E731

    # Les nommés, « déjà payé » imposé : un reçu par devise, en août. Josué a les siens, à part.
    aout = [j for j in jours(D8(10), D8(28))]
    for rang, (nom, c) in enumerate(nommes.items()):
        if nom.startswith("Banza Kasongo"):
            for j, h_, francs, dollars, qui_ in ((SAMEDI, "07:52", 42_500, 0, "ILUNGA"), (S[2], "11:31", 42_500, 20, "BOFUNDA")):
                recus, imp = [("CDF", francs * 100, "CDF", 1, 0)], c.imputer("CDF", francs * 100)
                reserve["CDF"][j].append(francs)
                if dollars:
                    recus.append(("USD", dollars * 100, "USD", 1, 0))
                    imp += c.imputer("USD", dollars * 100, "ACTIVITY")
                    reserve["USD"][j].append(dollars)
                gestes[j].append((qui_, c, f"josue/{j}", a(j, h_), recus, imp, {}))
            continue
        for devise, montant in (("USD", c.e["usd"]), ("CDF", c.e["cdf"])):
            if montant:
                j = aout[(rang * 5 + (devise == "CDF") * 3) % len(aout)]
                reserve[devise][j].append(montant)
                gestes[j].append(("ILUNGA", c, f"nomme/{c.e['numero']}/{devise}", a(j, heure()),
                                  [(devise, montant * 100, devise, 1, 0)], c.imputer(devise, montant * 100), {}))
    for nom, h_, qui_, devise, montant, imp, rendu in DU_JOUR:
        c, recus, lignes_ = nommes[nom], [], []
        for nature, x in imp:
            lignes_ += c.imputer("CDF" if nature == "REGISTRATION" else "USD", x * 100, nature)
        francs = sum(x for n, x in imp if n == "REGISTRATION")
        if devise == "CDF":
            recus = [("CDF", montant * 100, "CDF", 1, 0)]
        else:
            direct = sum(x for n, x in imp if n != "REGISTRATION")
            if direct:
                recus.append(("USD", direct * 100, "USD", 1, 0))
            if francs:   # frais en francs réglé en dollars : taux inverse, à douze décimales
                donne = montant - direct
                recus.append(("USD", donne * 100, "CDF", round(1 / TAUX, 12), (donne * TAUX - francs - rendu) * 100))
        reserve[devise][JOUR].append(montant)
        gestes[JOUR].append((qui_, c, f"jour/{nom}", a(JOUR, h_), recus, lignes_, {"rendu": rendu, "payeur": nom != "Mbala Mwamba Divine"}))
    # Le mobile money n'entre dans aucune caisse et ne se convertit pas.
    libres = [c for c in par.values() if not c.e["nomme"]]
    h.shuffle(libres)
    mobiles = []
    for devise, (an, n_an, mois, n_mois, jour, n_jour) in MOBILE.items():
        pas, fixes = (1, [x for *_x, x in MOBILES_DU_JOUR]) if devise == "USD" else (500, [])
        for total, combien, quand in ((an - mois, n_an - n_mois, jours(OUVERTURE, D8(31))), (mois - jour, n_mois - n_jour, S[:4]),
                                      (jour - sum(fixes), n_jour - len(fixes), [JOUR])):
            mobiles += [(devise, x, h.choice(quand)) for x in partager(total, combien, pas, h)]
    for i, (nom, h_, operateur, montant) in enumerate(MOBILES_DU_JOUR):
        c = nommes[nom]
        imp = c.imputer("USD", min(montant, 40) * 100, "BOOKS") + (c.imputer("USD", (montant - 40) * 100, "TUITION") if montant > 40 else [])
        gestes[JOUR].append(("MOKE", c, f"mobile/{nom}", a(JOUR, h_), [("USD", montant * 100, "USD", 1, 0)], imp,
                             {"method": "MOBILE_MONEY", "mobileMoneyOperator": operateur, "externalReference": f"MP260905.{i:04}"}))

    def pour(devise, montant):
        """Un élève à qui ce montant reste à payer, celui qui a le moins servi d'abord."""
        for i, c in enumerate(libres):
            if c.reste("USD") + (0 if devise == "USD" else c.reste("CDF") // TAUX) > montant * (100 if devise == "USD" else 100 / TAUX) + 100:
                libres.append(libres.pop(i))
                return c
        raise SystemExit(f"Plus personne ne doit {montant} {devise}")

    for i, (devise, montant, j) in enumerate(mobiles):
        c = next(x for x in libres if x.reste(devise) >= montant * 100) if devise == "USD" else None
        if c is None:   # jamais de conversion : plusieurs inscriptions ne tiennent pas sur un élève, le montant se borne
            c = max(libres, key=lambda x: x.reste("CDF"))
        gestes[j].append(("MOKE", c, f"mobile/{i}", a(j, heure()), [(devise, montant * 100, devise, 1, 0)], c.imputer(devise, montant * 100),
                          {"method": "MOBILE_MONEY", "mobileMoneyOperator": ("MPESA", "ORANGE_MONEY", "AIRTEL_MONEY")[i % 3],
                           "externalReference": f"MM{j:%y%m%d}.{i:04}"}))
        libres.append(libres.pop(libres.index(c)))
    for devise in ("CDF", "USD"):
        for j, montants in plan(devise, reserve[devise]).items():
            for i, montant in enumerate(montants):
                c = pour(devise, montant)
                recus, imp = (recu_en_dollars if devise == "USD" else recu_en_francs)(c, montant)
                gestes[j].append((("MOKE", "ILUNGA", "BOFUNDA")[i % 3], c, f"{devise}/{j}/{i}", a(j, heure()), recus, imp, {"payeur": i % 5 > 0}))

    for j in jours(OUVERTURE, JOUR):
        for nom, (jp, hp), devise, montant, nature, (_ja, _ha), _motif, _texte in ANNULES:
            if jp == j:
                c = nommes[nom]
                gestes[j].append(("ILUNGA", c, f"annule/{nom}", a(jp, hp), [(devise, montant * 100, devise, 1, 0)],
                                  c.imputer(devise, montant * 100, nature), {}))
        regler(j, "16:50" if j == JOUR else "17:30")
        par_eleve = defaultdict(list)       # un élève, un fil : ses versements se suivent
        for g in sorted(gestes[j], key=lambda g: g[3]):
            par_eleve[g[1].e["id"]].append(g)
        ensemble(lambda suite: [verser(auteurs[q], qui["annee"], c, cle, quand, recus, imp, **plus)
                                for q, c, cle, quand, recus, imp, plus in suite], par_eleve.values())
        for nom, _percu, _d, _m, _n, (ja, ha), motif, texte in ANNULES:
            if ja == j:
                geste = ident(f"annulation/{nom}")
                versement = ident(f"versement/annule/{nom}")
                appel("POST", "/sync/payment-corrections", {
                    "id": geste, "paymentId": versement, "reasonCode": motif or "OTHER", "reason": texte or ("à oublier" if not motif else None),
                    "cashMoved": True, "clientCancelledAt": a(ja, ha), "authorId": auteurs["ILUNGA"]["id"]}, auteurs["ILUNGA"])
                if not motif:
                    base(f"update payments set cancellation_reason_code = null, cancellation_reason = null where id = '{versement}'")
    temoin = ecole("TE")
    c = next(iter(comptes(temoin, temoin["annee"], une_poignee("TE")).values()))
    verser(temoin, temoin["annee"], c, "temoin", a(JOUR, "10:00"), *recu_en_dollars(c, 77))


# ── L'an dernier : de quoi comparer, rien d'autre ──
def etape_avant():
    regler(date(2025, 8, 4), "07:00")
    qui = ecole("GO")
    choisis = [e for e in liste() if not e["nomme"] and e["niveau"] not in ("M1", "M2")][:80]
    anciens = [{**e, "niveau": CODES[CODES.index(e["niveau"]) - 1]} for e in choisis]
    inscrire(qui, anciens, qui["avant"], "GO", parents=False)
    niveaux = [niv for niv, *_x in salles(qui["avant"]).values()]
    for nom, nature, devise, montant in (("Frais de scolarité", "TUITION", "USD", 900), ("Frais d'inscription", "REGISTRATION", "CDF", 1_100_000)):
        appel("POST", "/finance/fee-items", {"academicYearId": qui["avant"], "name": nom, "feeCode": nature, "currency": devise, "levels": [
            {"schoolLevelId": n, "installments": [{"rank": 1, "dueDate": "2025-09-01", "amountInCents": montant * 100}]} for n in niveaux]}, qui)
    par, h = list(comptes(qui, qui["avant"], anciens).values()), alea("finances", "avant")
    regler(JOUR.replace(year=2025), "17:00")
    jours_ = jours(date(2025, 8, 4), JOUR.replace(year=2025))
    gestes = []
    for devise, moitie in (("USD", par[:40]), ("CDF", par[40:])):
        for i, (c, x) in enumerate(zip(moitie, partager(AVANT[devise], 40, 1, h))):
            gestes.append((qui, qui["avant"], c, f"avant/{devise}/{i}", a(jours_[i % len(jours_)], "10:15"), [(devise, x * 100, devise, 1, 0)],
                           c.imputer(devise, x * 100)))
    ensemble(verser, gestes)


# ── Les totaux, relus par les routes des écrans ──
def etape_controle():
    regler(JOUR, "16:50")
    qui, ecarts = ecole("GO"), []

    def egal(quoi, vu, voulu):
        print(f"  {'✓' if vu == voulu else '✗'} {quoi} : {vu}", flush=True)
        if vu != voulu:
            ecarts.append(f"{quoi} : {vu} au lieu de {voulu}")

    def caisses(vue):
        return [(t["amountInCents"] // 100, t["receiptCount"]) for t in vue["tills"]]
    vue = appel("GET", "/finance-stats/fees/v2/dashboard?period=schoolYear", qui=qui)
    egal("année, caisses", caisses(vue), [(31_588, 227), (42_374_500, 192)])
    egal("année, mobile money", (vue["mobileMoney"]["count"], sorted(m["amountInCents"] // 100 for m in vue["mobileMoney"]["amounts"])),
         (110, [8_317, 3_408_500]))
    egal("annulés, sans motif", (vue["toProcess"]["cancelledInPeriod"]["count"], vue["toProcess"]["cancelledWithoutReason"]["count"]), (7, 2))
    egal("aujourd'hui", caisses(appel("GET", "/finance-stats/fees/v2/dashboard?period=day", qui=qui)), [(4_016, 29), (7_762_500, 24)])
    egal("mois", caisses(appel("GET", "/finance-stats/fees/v2/dashboard?period=month", qui=qui)), [(9_837, 68), (17_357_000, 61)])
    egal("créances sans tranche", base("select count(*) from student_charges where fee_item_id is null"), "0")
    egal("trop-perçus", base("select count(*) from student_charges where amount_paid_in_cents > expected_amount_in_cents"), "0")
    if ecarts:
        raise SystemExit("\n".join(ecarts))


ETAPES = {"ecoles": etape_ecoles, "avant": etape_avant, "eleves": etape_eleves, "bareme": etape_bareme, "versements": etape_versements,
          "controle": etape_controle}
if __name__ == "__main__":
    for nom in sys.argv[1:] or ETAPES:
        debut = time.time()
        print(f"▸ {nom}", flush=True)
        SESSIONS.clear()        # d'une étape à l'autre, l'horloge saute plus loin que la vie d'un jeton
        ETAPES[nom]()
        print(f"  ({time.time() - debut:.0f} s)", flush=True)
