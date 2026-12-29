"""Remplit la base du TNRA Inscriptions v2, au samedi 5 septembre 2026, 15 h 45 : celle des maquettes.

Trois écoles. GO, « Complexe scolaire Eteelo · Gombe » : 468 inscrits, anciens déclarés au guichet (case
cochée). GM, la même école réinscrivant par le module : 404 attendus de 2025-2026. VI : aucune inscription.

Par l'API : écoles, comptes, structure, tarifs, réductions, les élèves nommés du jour (GO), leurs versements,
les désactivations. En base, parce que l'API scelle un PDF par ligne : les autres élèves des deux années, avec
leurs tuteurs, leurs manques et leurs créances. Le script relit les totaux par les routes des écrans et
s'arrête au premier écart.

À lancer sur une base NEUVE, par tnra/horloge/horloge.sh jeu inscriptions. Étapes : ecoles, eleves, gestes, controle."""
import os
import sys
import time
from datetime import date, timedelta

from multi_ecole import (EQUIPE, PASSE, a, alea, appel, base, connexion, courriel, ident, lignes, maintenant, regler,
                         valeurs)

JOUR = date(2026, 9, 5)
VENDREDI = date(2026, 9, 4)
DIRECTION, SECRETAIRE = os.environ["TNRA_DIRECTION_EMAIL"], os.environ["TNRA_SECRETAIRE_EMAIL"]
SECRETAIRE_2 = courriel("secretaire2.ins")
DIRECTION_GM, DIRECTION_VI = os.environ["TNRA_REINSCRIPTION_EMAIL"], os.environ["TNRA_VIDE_EMAIL"]
CAISSE = os.environ["TNRA_COMPTABILITE_EMAIL"]

# niveau : libellé, filles, garçons, nouveaux, à compléter, sans tuteur ; puis l'an dernier : réinscrits,
# à relancer, ajournés. 2ème à 6ème primaire : chiffres choisis, les maquettes n'en montrent que le total.
NIVEAUX = {
    "M1": ("1ère maternelle", 9, 19, 28, 3, 2, 24, 3, 0), "M2": ("2ème maternelle", 12, 16, 4, 2, 1, 23, 2, 0),
    "M3": ("3ème maternelle", 14, 14, 5, 2, 1, 29, 0, 0),
    "P1": ("1ère primaire", 19, 20, 10, 4, 1, 27, 9, 0), "P2": ("2ème primaire", 19, 17, 9, 4, 2, 27, 7, 0),
    "P3": ("3ème primaire", 19, 18, 10, 3, 1, 20, 12, 0), "P4": ("4ème primaire", 16, 15, 11, 4, 2, 24, 7, 0),
    "P5": ("5ème primaire", 17, 16, 9, 3, 1, 25, 6, 0), "P6": ("6ème primaire", 17, 17, 9, 3, 2, 35, 0, 0),
    "CTEB7": ("7ème EB", 26, 22, 13, 6, 3, 33, 7, 3), "CTEB8": ("8ème EB", 25, 20, 12, 5, 1, 33, 5, 3),
    "HG-SCI-1": ("1ère humanités", 19, 25, 11, 3, 2, 31, 6, 3), "HG-SCI-2": ("2ème humanités", 23, 14, 6, 4, 2, 0, 0, 0)}
CODES = list(NIVEAUX)
CYCLES = {"MAT": ("Maternelle", CODES[:3]), "PRIM": ("Primaire", CODES[3:9]), "CTEB": ("Secondaire", CODES[9:11]),
          "HG-SCI": ("Humanités", CODES[11:])}
FRAIS = [("REGISTRATION", "INS", "Frais d’inscription", (60, 75, 90)), ("TUITION", "MIN", "Minerval (année)", (520, 680, 840)),
         ("DEVELOPMENT", "FCT", "Frais de fonctionnement", (90, 110, 130)), ("INSURANCE", "ASS", "Assurance scolaire", (25, 25, 25)),
         ("UNIFORM", "TEN", "Tenue scolaire", (45, 55, 60)), ("BOOKS", "FOU", "Fournitures & manuels", (70, 95, 110))]
SEMAINE = {date(2026, 8, 31): 11, date(2026, 9, 1): 4, date(2026, 9, 2): 6, date(2026, 9, 3): 8, VENDREDI: 15, JOUR: 13}
MANQUES = {"tuteur": 21, "adresse": 36, "annee": 13, "prenom": 7}
ILUNGA, DESACTIVES, ARRIERES = 34, 13, {"M": (5, 640), "P": (19, 2_440), "S": (19, 2_800)}

NOMS = ("Tshala Lukusa Mputu Ntumba Mbala Kalonji Banza Kapinga Bofunda Nkulu Mwadi Kayembe Kabongo Mbuyi Kasongo Mujinga "
        "Ngoy Kasenda Mutombo Kabeya Tshibangu Mukendi Kitenge Lokwa").split()
POSTS = "Nsimba Kalala Kanku Tshiala Muteba Mbuyi Lwanga Mwamba Wembo Ntumba Kasongo Kabeya Luzolo Tshibola".split()
GARCONS = "Emmanuel Daniel Benjamin Jonathan Josué Patrick Serge Samuel Trésor Gloire Exaucé Junior David Nathan".split()
FILLES = "Merveille Chantal Sarah Ruth Divine Nathalie Esther Grâce Rachel Naomie Dorcas Déborah Bénie Céline".split()
ADRESSES = [("Mont-Amba", "Matete", "Lubefu"), ("Lukunga", "Barumbu", "Bitshaku-Tshaku"), ("Tshangu", "Maluku", "Kimpoko")]


def n(nom, post, prenom, genre, niveau, ne, jour, heure, tuteur=None, tel=None, lien="FATHER", manque="", adresse=0):
    return dict(nom=nom, post=post, prenom=prenom, genre="FEMALE" if genre == "F" else "MALE", niveau=niveau, ne=ne, jour=jour,
                heure=heure, tuteur=tuteur, tel=tel, lien=lien, manque=set(manque.split()), adresse=adresse)


# Les élèves nommés par les maquettes : ceux du jour, dans l'ordre de « Dernières inscriptions », puis vendredi.
NOMMES = [
    n("Ilunga", "Nsimba", "Benoît", "M", "M1", "2023-06-02", JOUR, "15:45", "Ilunga Nsimba Joseph", "823594368", "MOTHER"),
    n("Tshala", "Nsimba", "Bénédicte", "F", "M1", "2023-06-14", JOUR, "15:44", manque="tuteur adresse"),
    n("Ilunga", "Kalala", "Merveille", "F", "P3", "2017-07-07", JOUR, "15:15", "Ilunga Kasongo Marie", "836024212", "MOTHER"),
    n("Lukusa", "Kanku", "Merveille", "F", "HG-SCI-2", "2010-12-08", JOUR, "15:14", manque="tuteur adresse annee"),
    n("Mputu", "Tshiala", "Emmanuel", "M", "CTEB8", "2012-09-25", JOUR, "14:45", "Mputu Ntumba Marie", "824283984", "MOTHER"),
    n("Tshala", "Muteba", "Chantal", "F", "P6", "2013-10-06", JOUR, "13:15", manque="tuteur adresse"),
    n("Mputu", "Muteba", "Chantal", "F", "M1", "2021-10-26", JOUR, "12:45", "Mputu Kanku Joseph", "834234360"),
    n("Ntumba", "Mbuyi", "Sarah", "F", "P4", "2017-02-02", JOUR, "12:15", "Ntumba Kalala Joseph", "813474119"),
    n("Mbala", "Lwanga", "Éric", "M", "M1", "2022-01-05", JOUR, "10:45", "Mbala Wembo Marie", "833604367", "MOTHER"),
    n("Kalonji", "Mwamba", "Daniel", "M", "HG-SCI-1", "2011-11-03", JOUR, "10:15", "Kalonji Tshiala Marie", "872703879", "MOTHER"),
    n("Banza", "Muteba", "Merveille", "F", "P2", "2018-11-03", JOUR, "09:45", "Banza Tshiala Marie", "844144236", "MOTHER"),
    n("Kapinga", "Mbuyi", "Chantal", "F", "M1", "2023-02-10", JOUR, "08:45", "Kapinga Kalala Joseph", "874274359"),
    n("Bofunda", "Lwanga", "Grâce", "F", "P2", "2019-02-22", JOUR, "07:45", "Bofunda Kalala Joseph", "814114236"),
    n("Bofunda", "Mbuyi", "Ruth", "F", "P6", "2015-02-06", VENDREDI, "09:45", "Bofunda Kalala Joseph", "815634092", adresse=2),
    n("Mputu", "Wembo", "Ruth", "F", "M1", "2022-01-17", VENDREDI, "14:30", "Mputu Wembo Marie", "894204360", "MOTHER", "adresse"),
    n("Tshala", "Ntumba", "Benjamin", "M", "M1", "2022-09-17", VENDREDI, "15:40", "Tshala Ntumba Marie", "883924363", "MOTHER"),
    n("Nkulu", "Muteba", "Espoir", "F", "HG-SCI-1", "2011-11-07", VENDREDI, "15:30", "Nkulu Tshiala Marie", "872343883", "MOTHER"),
    n("Mwadi", "Mbuyi", "Jonathan", "M", "CTEB7", "2013-09-05", VENDREDI, "15:20", "Mwadi Ntumba Marie", "882724003", "MOTHER"),
    n("Kayembe", "Kalala", "Josué", "M", "HG-SCI-1", "2012-06-10", VENDREDI, "14:15", "Kayembe Nsimba Joseph", "882353883"),
    n("Tshimanga", "Mbombo", "Espérance", "F", "P6", "2014-03-12", date(2026, 8, 20), "10:00", "Tshimanga Mbombo Marie", "812005544",
      "MOTHER")]
PAR_L_API = 14          # les treize du jour et Ruth
# De l'an dernier, pas encore revenus : la liste « À relancer » et la recherche « Déjà chez nous ».
ATTENDUS = [("Kalonji", "Muteba", "Jonathan", "M", "M1"), ("Ilunga", "Muteba", "Josué", "M", "M1"), ("Mputu", "Tshiala", "Nathalie", "F", "M1"),
            ("Ngoy", "Muteba", "Divine", "F", "M2"), ("Kasenda", "Kasongo", "Patrick", "M", "M2"), ("Mujinga", "Lwanga", "Sarah", "F", "P1"),
            ("Tshala", "Lwanga", "Chantal", "F", "P1"), ("Mbuyi", "Wembo", "Serge", "M", "P1"), ("Kapinga", "Ntumba", "Merveille", "F", "P1"),
            ("Ntumba", "Mbuyi", "Patrick", "M", "P1"), ("Ilunga", "Tshiala", "Patrick", "M", "CTEB8"), ("Ilunga", "Kanku", "Emmanuel", "M", "CTEB7"),
            ("Ilunga", "Lwanga", "Sarah", "F", "P5")]


def ecole(code):
    """La direction de l'école, avec l'année en cours et celle d'avant."""
    ici, email = lignes(f"select s.id, u.email from schools s join app_user u on u.school_id = s.id and u.role = 'DIRECTOR' "
                        f"where s.establishment_code = '{code}' order by u.created_at limit 1")[0]
    annees = {nom[:4]: i for i, nom in lignes(f"select id, name from academic_years where school_id = '{ici}'")}
    return {**connexion(email), "ecole": ici, "code": code, "annee": annees.get("2026"), "avant": annees.get("2025")}


# ── 1. Écoles, comptes, structure, tarifs ──
def etape_ecoles():
    if base("select count(*) from app_user") != "0":
        raise SystemExit("Jeu déjà en place : repartir d'une base neuve.")
    regler(date(2026, 7, 1), "08:00")
    base("create extension if not exists pgcrypto")
    base("insert into app_user (id, email, password, first_name, last_name, role, school_id, platform_admin, created_by) "
         f"select '{ident('equipe')}', '{EQUIPE}', '{{bcrypt}}' || crypt($p${PASSE}$p$, gen_salt('bf', 10)), 'Grâce', 'Lukusa', "
         "'DIRECTOR', id, true, 'SYSTEM' from schools limit 1")
    base("drop extension pgcrypto")
    equipe = connexion(EQUIPE)
    for code, nom, email, prenom, patronyme in (
            ("GO", "Complexe scolaire Eteelo · Gombe", DIRECTION, "Junior", "Moke"),
            ("GM", "Complexe scolaire Eteelo · Gombe (module)", DIRECTION_GM, "Junior", "Moke"),
            ("VI", "École sans élève", DIRECTION_VI, "Junior", "Moke")):
        appel("POST", "/schools", {
            "school": {"name": nom, "country": "RDC", "city": "Kinshasa", "district": "Lukunga", "municipality": "Gombe",
                       "address": "Avenue du TNRA 1", "phone": f"+24381455{len(code + nom):04}", "email": courriel(f"ecole.{code.lower()}")},
            "administrator": {"email": email, "firstName": prenom, "lastName": patronyme, "password": PASSE}}, equipe)
        base(f"update schools set establishment_code = '{code}' where email = '{courriel(f'ecole.{code.lower()}')}'")
        qui = ecole(code)
        for annee in ("2025", "2026"):
            structurer(qui, annee)
        appel("POST", "/finance/reductions", {"reductions": [
            {"code": "ENFANT_PERSONNEL", "label": "Enfant du personnel", "active": True, "lines": lignes_reduites(50)},
            {"code": "FAMILLE_NOMBREUSE", "label": "Famille nombreuse", "active": True, "lines": lignes_reduites(10)}]}, qui)
        if code == "GM":
            appel("PUT", f"/schools/{qui['ecole']}/former-student-source", {"source": "REENROLLMENT_MODULE"}, equipe)
        print(code, "prête", flush=True)
    qui = ecole("GO")
    for email, prenom, nom, role in ((SECRETAIRE, "Céline", "Ilunga", "SECRETARY"), (SECRETAIRE_2, "Alain", "Bofunda", "SECRETARY"),
                                     (CAISSE, "Josiane", "Bokele", "ACCOUNTANT"),
                                     (os.environ["TNRA_PREFET_EMAIL"], "Alain", "Mukendi", "ACADEMIC_ADMIN"),
                                     (os.environ["TNRA_ENSEIGNANT_EMAIL"], "Ruth", "Mayala", "TEACHER")):
        appel("POST", "/users", {"email": email, "firstName": prenom, "lastName": nom, "password": PASSE, "role": role}, qui)


def lignes_reduites(taux):
    return [{"feeCode": f, "percentage": taux} for f, *_ in FRAIS if f != "REGISTRATION"]


def structurer(qui, annee):
    frais = []
    for f, code, libelle, montants in FRAIS if annee == "2026" else FRAIS[1:2]:
        for lettre, portee, montant in zip("MPS", (["MAT"], ["PRIM"], ["CTEB", "HG-SCI"]), montants):
            for cycle in portee:
                frais.append({"feeCode": f, "code": f"{code}-{lettre}{cycle[0]}", "label": libelle, "currency": "USD",
                              "amountInCents": montant * 100, "dueAt": f"{annee}-10-15T00:00:00Z",
                              "appliesTo": {"scope": "CYCLES", "cycleCatalogCodes": [cycle]}})
    base(f"update academic_years set is_current = false where school_id = '{qui['ecole']}'")   # sinon 500 : une seule année en cours
    appel("POST", "/provisioning/apply?dryRun=false", {
        "academicYear": {"name": f"{annee}-{int(annee) + 1}", "startDate": f"{annee}-09-01T00:00:00Z",
                         "endDate": f"{int(annee) + 1}-07-02T23:59:59Z", "current": True},
        "defaultClassroomsPerLevel": 1, "grilleDifferee": True,
        "cycles": [{"catalogCode": c, "name": nom, "levels": [{"catalogCode": k, "name": NIVEAUX[k][0], "classrooms": 1} for k in codes]}
                   for c, (nom, codes) in CYCLES.items()], "fees": frais}, qui)
    # La maquette range les humanités sous « Secondaire », comme une école montée avant le catalogue par option.
    an = base(f"select id from academic_years where school_id = '{qui['ecole']}' and name like '{annee}-%'")
    sec, hum = (base(f"select id from school_level_groups where academic_year_id = '{an}' and name = '{x}'") for x in ("Secondaire", "Humanités"))
    base(f"""begin;
update school_levels set level_group_id = '{sec}', display_order = display_order + 8 where level_group_id = '{hum}';
update classrooms set school_level_group_id = '{sec}' where school_level_group_id = '{hum}';
update fee_tariffs set school_level_group_id = '{sec}' where school_level_group_id = '{hum}';
delete from school_level_groups where id = '{hum}';
update classrooms c set name = l.name, capacity = 50 from school_levels l where l.id = c.school_level_id and c.academic_year_id = '{an}';
commit;""")


# ── 2. Élèves ──
def liste(code):
    """Les 468 inscrits, tirés des totaux par classe : dictionnaires aux clés de NOMMES, plus `ancien`."""
    h, eleves = alea("eleves", "GO"), [dict(e, ancien=False) for e in NOMMES]
    jours = [j for j, combien in SEMAINE.items() for _ in range(combien - sum(e["jour"] == j for e in NOMMES))]
    h.shuffle(jours)
    for niveau, (_, filles, garcons, nouveaux, *_reste) in NIVEAUX.items():
        ici = [e for e in eleves if e["niveau"] == niveau]
        genres = ["F"] * (filles - sum(e["genre"] == "FEMALE" for e in ici)) + ["M"] * (garcons - sum(e["genre"] == "MALE" for e in ici))
        h.shuffle(genres)
        reste = nouveaux - len(ici)
        for i, genre in enumerate(genres):
            ancien = i >= reste
            ne = date(2023 - CODES.index(niveau), 1, 1) + timedelta(days=h.randrange(240))
            jour = None if ancien else (jours.pop() if jours and h.random() < .75 else None)
            jour = jour or date(2026, 7, 6) + timedelta(days=h.randrange(50))
            if jour.weekday() == 6:
                jour -= timedelta(days=1)
            e = n(h.choice(NOMS), h.choice(POSTS), h.choice(FILLES if genre == "F" else GARCONS), genre, niveau, str(ne), jour,
                  f"{h.randrange(8, 15)}:{h.randrange(60):02}", adresse=h.randrange(3))
            eleves.append({**e, "ancien": ancien})
    libres = [e for e in eleves if not e["ancien"] and e["jour"] < date(2026, 8, 31)][1:]
    for e, jour in zip(libres, jours):       # ce que le tirage n'a pas placé dans la semaine
        e["jour"] = jour
    autres = eleves[len(NOMMES):]
    for e in h.sample(autres, ILUNGA - sum(e["nom"] == "Ilunga" for e in eleves)):
        e["nom"] = "Ilunga"
    # Les manques : d'abord les sans-tuteur de chaque classe, puis les autres dossiers à compléter.
    sans, sauf = [e for e in eleves if "tuteur" in e["manque"]], [e for e in eleves if e["manque"] and "tuteur" not in e["manque"]]
    for niveau, (_, _, _, _, incomplets, orphelins, *_reste) in NIVEAUX.items():
        dispo = [e for e in autres if e["niveau"] == niveau and e["jour"] < VENDREDI]
        h.shuffle(dispo)
        for groupe, combien in ((sans, orphelins), (sauf, incomplets - orphelins)):
            for _ in range(combien - sum(e["niveau"] == niveau for e in groupe)):
                e = dispo.pop()
                e["manque"] = {"tuteur"} if groupe is sans else set()
                groupe.append(e)
    vides = [e for e in sauf if not e["manque"]]
    for e in vides[:3]:
        e["manque"] = {"prenom"}
    for e in vides[3:5]:
        e["manque"] = {"annee"}
    for e in vides[5:]:
        e["manque"] = {"adresse"}
    tardifs = [e for e in sans if e not in eleves[:len(NOMMES)]]
    for cle, cible, pool in (("adresse", 36, tardifs), ("prenom", 7, tardifs[::-1]), ("annee", 13, tardifs[3:] + vides[5:])):
        for e in pool:
            if sum(cle in x["manque"] for x in eleves) >= cible:
                break
            e["manque"].add(cle)
    assert {k: sum(k in e["manque"] for e in eleves) for k in MANQUES} == MANQUES, "manques"
    assert len(eleves) == 468
    vus = set()
    for rang, e in enumerate(eleves):
        e["rang"] = rang
        e["id"], e["ins"] = ident(f"{code}/ins/eleve/{rang}"), ident(f"{code}/ins/inscription/{rang}")
        while (cle := (e["nom"], e["post"], e["prenom"])) in vus:       # aucun homonyme : une recherche désigne un élève
            e["post"], e["prenom"] = h.choice(POSTS), h.choice(FILLES if e["genre"] == "FEMALE" else GARCONS)
        vus.add(cle)
    return eleves


def attendus(code, eleves):
    """[(élève, inscription, nom, post, prénom, genre, né, niveau d'avant, issue)] de 2025-2026."""
    h, sortie = alea("avant", "GO"), []
    for i, niveau in enumerate(CODES[:-1]):
        revenus = [e for e in eleves if e["ancien"] and e["niveau"] == CODES[i + 1]]
        assert len(revenus) == NIVEAUX[niveau][6], (niveau, len(revenus))
        sortie += [(e["id"], ident(f"{code}/avant/{e['rang']}"), e["nom"], e["post"], e["prenom"], e["genre"], e["ne"], niveau, None) for e in revenus]
        nommes = [x for x in ATTENDUS if x[4] == niveau]
        relancer, ajournes = NIVEAUX[niveau][7:9]
        for j in range(relancer + ajournes):
            nom, post, prenom, genre = nommes[j][:4] if j < len(nommes) else (
                h.choice(NOMS), h.choice(POSTS), h.choice(FILLES if j % 2 else GARCONS), "F" if j % 2 else "M")
            cle = f"{code}/absent/{niveau}/{j}"
            sortie.append((ident(cle), ident(cle + "/avant"), nom, post, prenom, "FEMALE" if genre == "F" else "MALE",
                           str(date(2022 - i, 1, 1) + timedelta(days=h.randrange(240))), niveau, "ADJOURNED" if j >= relancer else None))
    return sortie


def salles(annee):
    return {k: (niv, cycle, salle) for k, niv, cycle, salle in lignes(
        "select l.catalog_level_code, l.id, l.level_group_id, c.id from school_levels l join classrooms c on c.school_level_id = l.id "
        f"where c.academic_year_id = '{annee}'")}


def tuteur_de(code, e):
    """(prénom, nom, post-nom, téléphone, lien) ; un numéro n'appartient qu'à un parent, toutes écoles confondues."""
    if e["tuteur"]:
        nom, post, prenom = e["tuteur"].split()
        return prenom, nom, post, "+243" + (e["tel"] if code == "GO" else "99" + e["tel"][2:]), e["lien"]
    pere = e["rang"] % 2
    return ("Joseph" if pere else "Marie", e["nom"], POSTS[e["rang"] % len(POSTS)], f"+24389{'01'[code == 'GO']}{e['rang']:06}",
            "FATHER" if pere else "MOTHER")


def en_masse(qui, eleves, inserer_eleves=True):
    ici, code = salles(qui["annee"]), qui["code"]
    rangees, parents = [], []
    for e in eleves:
        m, niv = e["manque"], ici[e["niveau"]]
        district, commune, quartier = (None, None, None) if "adresse" in m else ADRESSES[e["adresse"]]
        premiere = e["niveau"] == "M1" and "annee" not in m
        avant = None if premiere or "annee" in m else e["niveau"]
        rangees.append((e["id"], e["ins"], e["nom"].upper(), e["post"].upper(), None if "prenom" in m else e["prenom"].upper(), e["genre"],
                        e["ne"], *niv, f"{code}-26-{1000 + e['rang']:04}", f"INS-{code}-{e['rang']:04}", str(e["jour"]), a(e["jour"], e["heure"]),
                        district, commune, quartier, premiere, "C.S. La Grâce" if avant and not e["ancien"] else
                        "Complexe scolaire Eteelo · Gombe" if avant else None, NIVEAUX[CODES[max(0, CODES.index(e["niveau"]) - 1)]][0] if avant else None,
                        55 + e["rang"] % 35 if avant else None, 1 + e["rang"] % 30 if avant else None, e["ancien"]))
        if "tuteur" not in m:
            prenom, nom, post, tel, lien = tuteur_de(code, e)
            parents.append((ident(f"{code}/parent/{e['rang']}"), e["id"], prenom.upper(), nom.upper(), post.upper(), tel, lien,
                            f"P-{code}-{e['rang']:04}"))
    base(f"""begin;
create temp table e as select id::uuid, ins::uuid, nom, post, prenom, genre, ne::date, niv::uuid, gid::uuid, salle::uuid, matricule, code,
  le::date, quand::timestamptz, district, commune, quartier, premiere::boolean, ecole, classe, taux::float, place::int, ancien::boolean
  from (values {valeurs([[str(v).lower() if isinstance(v, bool) else v for v in r] for r in rangees])})
  v(id, ins, nom, post, prenom, genre, ne, niv, gid, salle, matricule, code, le, quand, district, commune, quartier, premiere, ecole, classe, taux, place, ancien);
insert into students (id, created_at, created_by, matriculation_number, first_name, last_name, surname, gender, date_of_birth, birth_place,
  nationality, city, district, municipality, neighborhood, school_level_id, school_level_group_id, school_id)
select id, quand, 'tnra', matricule, prenom, nom, post, genre, ne, 'Kinshasa', 'Congolaise (R.D. Congo)', 'Kinshasa', district, commune, quartier, niv, gid,
  '{qui['ecole']}' from e;
insert into enrollments (id, student_id, school_level_id, school_level_group_id, academic_year_id, status, enrollment_code, enrollment_date, first_name,
  last_name, surname, date_of_birth, gender, enrollment_type, school_id, created_at, created_by, recorded_at, first_schooling, former_student,
  previous_school_name, previous_school_level, previous_academic_year, previous_rate, previous_rank, validated_previous_year)
select ins, id, niv, gid, '{qui['annee']}', 'COMPLETED', code, le, prenom, nom, post, ne, genre, 'NEW_ENROLLMENT', '{qui['ecole']}', quand, 'tnra', quand,
  premiere, ancien, ecole, classe, case when ecole is not null then '2025-2026' end, taux, place, case when ecole is not null then true end from e;
insert into classroom_members (created_at, created_by, student_id, classroom_id, academic_year_id, student_first_name, student_last_name,
  student_middle_name, student_gender, version, status, school_id)
select quand, 'tnra', id, salle, '{qui['annee']}', prenom, nom, post, genre, 0, 'ACTIVE', '{qui['ecole']}' from e;
insert into student_charges (student_id, academic_year_id, school_level_id, school_level_group_id, fee_code, fee_tariff_id, expected_amount_in_cents,
  gross_amount_in_cents, amount_paid_in_cents, currency, status, created_at, created_by, version, label, due_at, school_id)
select e.id, '{qui['annee']}', niv, gid, t.fee_code, t.id, t.amount_in_cents, t.amount_in_cents, 0, t.currency, 'DUE', quand, 'tnra', 0, t.label, t.due_at,
  '{qui['ecole']}' from e join fee_tariffs t on t.school_level_id = e.niv;
create temp table p as select id::uuid, eleve::uuid, prenom, nom, post, tel, lien, numero from (values {valeurs(parents)})
  v(id, eleve, prenom, nom, post, tel, lien, numero);
insert into parents (id, first_name, last_name, surname, identification_number, city, phone_number, school_id)
select id, prenom, nom, post, numero, 'Kinshasa', tel, '{qui['ecole']}' from p;
insert into parent_phones (id, school_id, parent_id, e164, is_primary, position) select gen_random_uuid(), '{qui['ecole']}', id, tel, true, 0 from p;
insert into student_parent (student_id, parent_id) select eleve, id from p;
insert into student_parent_relationship (student_id, parent_id, relationship_type, emergency_contact, primary_guardian)
select eleve, id, lien, true, true from p;
{compter(qui['annee'])}
commit;""")


def parents_connus(eleves):
    """Les deux parents que l'étape Tuteurs de la maquette reconnaît : Joseph (deux élèves, deux numéros) et Marie."""
    un, deux, trois = ([e["rang"] for e in eleves if e["rang"] >= 100 and not e["manque"]])[:3]
    joseph, double, marie = (ident(f"GO/parent/{r}") for r in (un, deux, trois))
    base(f"""begin;
update student_parent_relationship set parent_id = '{joseph}' where parent_id = '{double}';
update student_parent set parent_id = '{joseph}' where parent_id = '{double}';
delete from parent_phones where parent_id = '{double}';
delete from parents where id = '{double}';
update parents set last_name = 'KABONGO', surname = 'MWAMBA', first_name = 'JOSEPH', identification_number = 'P-1042', phone_number = '+243812345678'
  where id = '{joseph}';
update parent_phones set e164 = '+243812345678' where parent_id = '{joseph}';
insert into parent_phones (id, school_id, parent_id, e164, is_primary, position)
select gen_random_uuid(), school_id, id, '+243998765432', false, 1 from parents where id = '{joseph}';
update parents set last_name = 'KASONGO', surname = 'ILUNGA', first_name = 'MARIE', identification_number = 'P-1120', phone_number = '+243826641907'
  where id = '{marie}';
update parent_phones set e164 = '+243826641907' where parent_id = '{marie}';
commit;""")


def compter(annee):
    return f"""update classrooms c set total_count = x.t, female_count = x.f, male_count = x.t - x.f from (select classroom_id, count(*) t,
  count(*) filter (where student_gender = 'FEMALE') f from classroom_members where academic_year_id = '{annee}' and status = 'ACTIVE' group by 1) x
  where x.classroom_id = c.id;"""


def an_dernier(qui, cohorte):
    ici, code = salles(qui["avant"]), qui["code"]
    rangees = [(i, ins, nom.upper(), post.upper(), prenom.upper(), genre, ne, *ici[niveau], f"{code}-25-{k:04}", f"INS25-{code}-{k:04}", issue)
               for k, (i, ins, nom, post, prenom, genre, ne, niveau, issue) in enumerate(cohorte)]
    dettes, h = [], alea("arrieres")
    revenus = {lettre: [] for lettre in ARRIERES}
    inscrits = {i for i, in lignes(f"select student_id from enrollments where academic_year_id = '{qui['annee']}'")}
    for (i, *_, niveau, _i), r in zip(cohorte, rangees):
        if i in inscrits:
            cible = CODES[CODES.index(niveau) + 1]          # l'arriéré se lit dans la classe de cette année
            revenus["M" if cible[0] == "M" else "P" if cible[0] == "P" else "S"].append((i, *r[7:9]))
    for lettre, (combien, total) in ARRIERES.items():
        parts = [total // combien // 5 * 5] * combien
        parts[0] += total - sum(parts)
        dettes += [(*x, part * 100) for x, part in zip(h.sample(revenus[lettre], combien), parts)]
    base(f"""begin;
create temp table e as select id::uuid, ins::uuid, nom, post, prenom, genre, ne::date, niv::uuid, gid::uuid, salle::uuid, matricule, code, issue
  from (values {valeurs(rangees)}) v(id, ins, nom, post, prenom, genre, ne, niv, gid, salle, matricule, code, issue);
insert into students (id, created_at, created_by, matriculation_number, first_name, last_name, surname, gender, date_of_birth, birth_place, nationality,
  city, district, municipality, neighborhood, school_level_id, school_level_group_id, school_id)
select id, '2025-09-02', 'tnra', matricule, prenom, nom, post, genre, ne, 'Kinshasa', 'Congolaise (R.D. Congo)', 'Kinshasa', 'Mont-Amba', 'Matete', 'Lubefu',
  niv, gid, '{qui['ecole']}' from e on conflict (id) do nothing;
insert into enrollments (id, student_id, school_level_id, school_level_group_id, academic_year_id, status, enrollment_code, enrollment_date, first_name,
  last_name, surname, date_of_birth, gender, enrollment_type, school_id, created_at, created_by, year_outcome, year_outcome_recorded_at)
select ins, id, niv, gid, '{qui['avant']}', 'COMPLETED', code, '2025-09-02', prenom, nom, post, ne, genre, 'NEW_ENROLLMENT', '{qui['ecole']}',
  '2025-09-02', 'tnra', issue, case when issue is not null then timestamptz '2026-07-01' end from e;
insert into classroom_members (created_at, created_by, student_id, classroom_id, academic_year_id, student_first_name, student_last_name,
  student_middle_name, student_gender, version, status, school_id)
select '2025-09-02', 'tnra', id, salle, '{qui['avant']}', prenom, nom, post, genre, 0, 'ACTIVE', '{qui['ecole']}' from e;
insert into student_charges (student_id, academic_year_id, school_level_id, school_level_group_id, fee_code, expected_amount_in_cents,
  gross_amount_in_cents, amount_paid_in_cents, currency, status, created_at, created_by, version, label, due_at, school_id)
select id::uuid, '{qui['avant']}', niv::uuid, gid::uuid, 'TUITION', du, du, 0, 'USD', 'DUE', '2025-09-02', 'tnra', 0, 'Minerval (année)', '2025-10-15',
  '{qui['ecole']}' from (values {valeurs(dettes)}) v(id, niv, gid, du);
{compter(qui['avant'])}
commit;""")


def inscrire(qui, auteur, e):
    """Un élève nommé, comme la tablette le pousse, au nom de qui tient le guichet."""
    niv, cycle, salle = salles(qui["annee"])[e["niveau"]]
    premiere, m = e["niveau"] == "M1", e["manque"]
    avant = {} if premiere or "annee" in m else {
        "previousSchoolName": "C.S. La Grâce", "previousAcademicYear": "2025-2026", "previousRate": 73.0, "previousRank": 16,
        "previousSchoolLevel": NIVEAUX[CODES[CODES.index(e["niveau"]) - 1]][0], "validatedPreviousYear": True}
    district, commune, quartier = (None, None, None) if "adresse" in m else ADRESSES[e["adresse"]]
    commun = {"firstName": e["prenom"].upper(), "lastName": e["nom"].upper(), "surname": e["post"].upper(), "dateOfBirth": e["ne"],
              "gender": e["genre"]}
    parents = []
    if "tuteur" not in m:
        prenom, nom, post, tel, lien = tuteur_de("GO", e)
        parents = [{"id": ident(f"GO/parent/{e['rang']}"), "firstName": prenom.upper(), "lastName": nom.upper(), "surname": post.upper(),
                    "phoneNumber": tel, "phones": [{"number": tel, "primary": True}], "relationshipType": lien, "emergencyContact": True,
                    "primaryGuardian": True}]
    appel("POST", "/sync/enrollments", {
        "authorId": auteur["id"], "parents": parents, "clientUpdatedAt": a(e["jour"], e["heure"]),
        "enrollment": {"id": e["ins"], "studentId": e["id"], "schoolLevelId": niv, "schoolLevelGroupId": cycle, "academicYearId": qui["annee"],
                       "enrollmentType": "NEW_ENROLLMENT", "status": "COMPLETED", "enrollmentDate": str(e["jour"]), "formerStudent": False,
                       "firstSchooling": premiere, "recordedAt": a(e["jour"], e["heure"]), **avant, **commun},
        "student": {"id": e["id"], "birthPlace": "Kinshasa", "nationality": "Congolaise (R.D. Congo)", "city": "Kinshasa", "district": district,
                    "municipality": commune, "neighborhood": quartier, "schoolLevelId": niv, "schoolLevelGroupId": cycle, **commun}}, auteur)
    if not lignes(f"select 1 from classroom_members where student_id = '{e['id']}' and academic_year_id = '{qui['annee']}'"):
        appel("POST", f"/classrooms/{salle}/members", {"enrollmentId": e["ins"]}, qui)


def etape_eleves():
    regler(VENDREDI, "16:00")
    for code in ("GO", "GM"):
        qui, eleves = ecole(code), liste(code)
        en_masse(qui, eleves[PAR_L_API:] if code == "GO" else eleves)
        if code == "GM":
            an_dernier(qui, attendus(code, eleves))
        print(code, len(eleves), "élèves", flush=True)
    # GO, sans le module : l'année d'avant n'existe que pour « Déjà chez nous ».
    qui, eleves = ecole("GO"), liste("GO")
    an_dernier(qui, attendus("GO", eleves))
    parents_connus(eleves)
    inscrire(qui, qui, eleves[13])
    regler(JOUR, "15:45")
    for e in reversed(eleves[:13]):
        inscrire(qui, connexion(SECRETAIRE_2 if e["rang"] == 0 else SECRETAIRE), e)


# ── 3. Versements des élèves nommés, désactivations ──
def verser(caisse, qui, e, montants):
    creances = {f: (i, tarif, libelle) for f, i, tarif, libelle in lignes(
        f"select fee_code, id, fee_tariff_id, label from student_charges where student_id = '{e['id']}' and academic_year_id = '{qui['annee']}'")}
    cle, total = f"GO/versement/{e['rang']}", sum(montants.values())
    appel("POST", "/sync/payments", {
        "payment": {"id": ident(cle), "studentId": e["id"], "academicYearId": qui["annee"], "classroomId": salles(qui["annee"])[e["niveau"]][2],
                    "amounts": [{"amountInCents": total * 100, "currency": "USD"}], "method": "CASH", "paidAt": a(e["jour"], e["heure"])},
        "allocations": [{"id": ident(f"{cle}/{f}"), "studentChargeId": creances[f][0], "feeTariffId": creances[f][1], "feeCode": f,
                         "studentChargeLabel": creances[f][2], "amountInCents": montant * 100, "currency": "USD"} for f, montant in montants.items()],
        "authorId": caisse["id"]}, caisse)


def etape_gestes():
    regler(JOUR, "15:46")
    qui, eleves, caisse = ecole("GO"), liste("GO"), connexion(CAISSE)
    maternelle = {"REGISTRATION": 60, "TUITION": 173, "DEVELOPMENT": 90, "INSURANCE": 25, "UNIFORM": 45, "BOOKS": 70}
    verser(caisse, qui, eleves[0], maternelle)
    verser(caisse, qui, eleves[1], maternelle)
    verser(caisse, qui, eleves[13], {"REGISTRATION": 75, "TUITION": 227, "DEVELOPMENT": 55, "INSURANCE": 25, "UNIFORM": 55, "BOOKS": 95})
    for code in ("GO", "GM"):
        qui, eleves = ecole(code), liste(code)
        partis = [eleves[13], eleves[19]] + alea("departs").sample([e for e in eleves[20:] if not e["manque"]], DESACTIVES - 2)
        for e in partis:
            esperance = e["rang"] == 19
            appel("POST", "/sync/enrollment-suspensions", {"authorId": qui["id"], "suspension": {
                "id": ident(f"{code}/depart/{e['rang']}"), "enrollmentId": e["ins"], "reason": "MEDICAL" if esperance else "FAMILY",
                "suspendedAt": a(date(2026, 9, 2), "10:00") if e["rang"] != 13 else a(JOUR, "09:00")}}, qui)


# ── 4. Les totaux, relus par les routes des écrans ──
def etape_controle():
    regler(JOUR, "15:47")
    ecarts = []

    def egal(quoi, vu, voulu):
        if vu != voulu:
            ecarts.append(f"{quoi} : {vu} au lieu de {voulu}")
    for code in ("GO", "GM"):
        qui = ecole(code)
        vue = appel("GET", "/enrollment-stats/overview", qui=qui)
        t, p = vue["headcount"], vue["toProcess"]
        egal(f"{code} effectif", [t[k] for k in ("total", "girls", "boys", "newStudents", "formerStudents", "addedToday", "addedThisWeek",
                                                "incompleteDossiers", "completePercent", "deactivated")],
             [468, 235, 233, 137, 331, 13, 57, 46, 90, DESACTIVES])
        egal(f"{code} manques", [m["count"] for m in p["missing"]][:4], list(MANQUES.values()))
        rythme = appel("GET", "/enrollment-stats/rhythm?period=WEEK", qui=qui)
        egal(f"{code} semaine", [x["newStudents"] + x["formerStudents"] for x in rythme["buckets"]][:6], list(SEMAINE.values()))
        egal(f"{code} dernières", [x["lastName"] for x in rythme["latest"]][:5], [e["nom"].upper() for e in NOMMES[:5]])
    egal("GM arriérés", (p["arrears"]["students"], p["arrears"]["totalsByCurrency"][0]["amountInCents"]), (43, 588_000))
    vue = appel("GET", "/enrollment-stats/reenrollment", qui=qui)
    egal("GM réinscription", [vue["counts"][k] for k in ("expected", "reenrolled", "pending", "adjourned")] + [vue["ratePercent"], vue["daysToDeadline"]],
         [404, 331, 64, 9, 82, 10])
    egal("VI effectif", appel("GET", "/enrollment-stats/overview", qui=ecole("VI"))["headcount"]["total"], 0)
    if ecarts:
        raise SystemExit("\n".join(ecarts))
    print("  totaux conformes aux maquettes", flush=True)


ETAPES = {"ecoles": etape_ecoles, "eleves": etape_eleves, "gestes": etape_gestes, "controle": etape_controle}
if __name__ == "__main__":
    for nom in sys.argv[1:] or ETAPES:
        debut = time.time()
        print(f"▸ {nom}", flush=True)
        ETAPES[nom]()
        print(f"  ({time.time() - debut:.0f} s)", flush=True)
