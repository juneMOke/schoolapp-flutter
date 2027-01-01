"""Remplit la base du TNRA avec les données des maquettes Dépenses v2, décalées
au jour où on lance le script : mêmes jours de semaine et mêmes montants si on
le lance un samedi (les maquettes sont au samedi 5 septembre 2026).

À lancer une fois, pendant `./tnra/tnra.sh --explorer`, puis recopier la base
en référence (voir le README). Les dépenses passent par l'API ; la paie des
mois passés, que l'API ne laisse pas fabriquer, est écrite en base."""
import json
import os
import struct
import subprocess
import urllib.error
import urllib.request
import uuid
import zlib
from datetime import date, datetime, timedelta, timezone

API = f"http://127.0.0.1:{os.environ['TNRA_PORT_SERVEUR']}/api/v1"
assert "tnra" in os.environ["TNRA_BASE_JEU"]
AUJOURDHUI, MAQUETTE = datetime.now(timezone.utc), date(2026, 9, 5)
NS = uuid.uuid5(uuid.NAMESPACE_URL, "tnra-depenses")


def base(requete):
    r = subprocess.run(
        ["docker", "exec", "-i", os.environ["TNRA_PG_CONTENEUR"], "psql", "-1", "-v", "ON_ERROR_STOP=1", "-U",
         os.environ["TNRA_PG_USER"], "-d", os.environ["TNRA_BASE_JEU"], "-At"],
        input=requete, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"Base : {r.stderr[:600]}\n{requete[:300]}")
    return r.stdout.strip()


def envoi(chemin, donnees, jeton=None, type_="application/json"):
    r = urllib.request.Request(API + chemin, donnees, method="POST", headers={"Content-Type": type_})
    if jeton:
        r.add_header("Authorization", f"Bearer {jeton}")
    try:
        with urllib.request.urlopen(r, timeout=60) as rep:
            return json.loads(rep.read() or b"null")
    except urllib.error.HTTPError as e:
        raise SystemExit(f"POST {chemin} -> {e.code} {e.read().decode()[:600]}")


def ident(cle):
    return str(uuid.uuid5(NS, cle))


def quand(jour, minutes=0):
    """`jour` : (mois, jour) de la maquette, ramené à aujourd'hui."""
    recul = (MAQUETTE - date(2026, *jour)).days
    t = AUJOURDHUI - timedelta(days=recul, minutes=90 - minutes)
    return t.isoformat(timespec="milliseconds").replace("+00:00", "Z")


class Compte:
    def __init__(self, nom):
        self.email = os.environ[f"TNRA_{nom}_EMAIL"]
        passe = os.environ.get(f"TNRA_{nom}_MOT_DE_PASSE") or os.environ["TNRA_MOT_DE_PASSE"]
        s = envoi("/auth/login", json.dumps({"email": self.email, "password": passe}).encode())
        self.jeton = s.get("accessToken") or s["token"]
        self.id, self.ecole = base(f"select id, school_id from app_user where email = '{self.email}'").split("|")

    def post(self, chemin, **corps):
        return envoi(chemin, json.dumps(corps | {"authorId": self.id}).encode(), self.jeton)


def photo():
    """Un faux bon de caisse : du papier et quelques lignes."""
    def bloc(k, d):
        return struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d))
    lignes = b""
    for y in range(400):
        encre = 60 < y < 330 and y % 40 < 8
        lignes += b"\0" + b"".join(b"\x6b\x7b\x8a" if encre and 50 < x < 250 - (y % 3) * 20 else b"\xfd\xfb\xf5"
                                   for x in range(300))
    return (b"\x89PNG\r\n\x1a\n" + bloc(b"IHDR", struct.pack(">IIBBBBB", 300, 400, 8, 2, 0, 0, 0))
            + bloc(b"IDAT", zlib.compress(lignes)) + bloc(b"IEND", b""))


direction, caisse = Compte("DIRECTION"), Compte("CAISSE")
ECOLE = direction.ecole
if base(f"select count(*) from expenses where id = '{ident('Facture REGIDESO')}'") != "0":
    raise SystemExit("Jeu déjà en place.")

# ── La table rase : ce que la recette avait saisi gênerait la comparaison ──
base(f"""
delete from salary_advance_deductions where school_id = '{ECOLE}';
delete from payroll_disbursements where school_id = '{ECOLE}';
delete from salary_advances where school_id = '{ECOLE}';
truncate expenses, expense_messages, expense_vouchers, expense_voucher_contents, expense_attachments,
  expense_attachment_contents, expense_recurrences, expense_recurrence_skips cascade;
update app_user set last_name = 'Ilunga', first_name = 'Céline' where email = '{caisse.email}';
""")
types = dict(l.split("|") for l in base(f"select code, id from expense_types where school_id = '{ECOLE}'").splitlines())

# ── Le personnel : les onze agents des ordres, et un douzième en préparation ──
# (nom, post-nom, prénom, fonction, mode, détail du mode, net de novembre)
AGENTS = [
    ("Bokele", "Engambe", "Josiane", "Secrétaire", "MOBILE_MONEY", "ORANGE_MONEY", 29730),
    ("Ngoyi", "Kabeya", "Marthe", "Économe", "CASH", None, 47800),
    ("Nsimba", "Luzolo", "Béatrice", "Comptable", "BANK", "TMB", 39730),
    ("Kasongo", "Banza", "Patrick", "Enseignant", "CASH", None, 35660),
    ("Mayala", "Nzuzi", "Ruth", "Enseignante", "CASH", None, 26200),
    ("Kalala", "Mutombo", "Didier", "Enseignant", "CASH", None, 24730),
    ("Kanku", "Tshiala", "Olivier", "Enseignant", "CASH", None, 22600),
    ("Mwamba", "Ilunga", "Clarisse", "Enseignante", "MOBILE_MONEY", "MPESA", 18500),
    ("Mbala", "Kito", "Serge", "Surveillant", "MOBILE_MONEY", "AIRTEL_MONEY", 17640),
    ("Tshibangu", "Mukendi", "Alain", "Enseignant", "BANK", "Rawbank", 12130),
    ("Lukusa", "Ntumba", "Sarah", "Enseignante", "BANK", "Rawbank", 11000),
    ("Kiala", "Mvuemba", "Hervé", "Gardien", "CASH", None, 20000),
]
assert sum(a[6] for a in AGENTS[:11]) == 285720



def copie(table, modele, **champs):
    """Une ligne de plus, bâtie sur une ligne existante."""
    j = json.dumps(champs, ensure_ascii=False).replace("'", "''")
    base(f"insert into {table} select (jsonb_populate_record(null::{table}, to_jsonb(m) || '{j}'::jsonb)).* "
         f"from (select * from {table} where {modele} limit 1) m on conflict do nothing")


connus = base(f"select id from staff_members where school_id = '{ECOLE}' order by staff_number").splitlines()
agents = []
for i, (nom, post, prenom, fonction, mode, detail, net) in enumerate(AGENTS):
    if i < len(connus):
        a = connus[i]
    else:
        a = ident(f"agent-{i}")
        copie("staff_members", f"id = '{connus[0]}'", id=a, staff_number=f"TNRA-{i:03}", phone_number=None, email=None)
    agents.append(a)
    base(f"update staff_members set last_name='{nom}', middle_name='{post}', first_name='{prenom}', "
         f"job_title='{fonction}', server_updated_at=now() where id='{a}'")
    base(f"delete from staff_pay_profiles where staff_member_id = '{a}'")
    profil = dict(staffMemberId=a, dependentChildren=0, preferredMode=mode, clientUpdatedAt=quand((9, 5)))
    if mode == "MOBILE_MONEY":
        profil |= dict(operator=detail, payoutPhone=f"+2438190233{45 + i}")
    if mode == "BANK":
        profil |= dict(bankName=detail, bankAccount=f"00012345{i:02}")
    caisse.post("/sync/staff-pay-profiles", profile=profil)
modele_contrat = base(f"select id from staff_contracts where school_id='{ECOLE}' and corrected_at is null limit 1")
base(f"update staff_contracts set effective_from = '2026-08-01', ends_on = null, server_updated_at = now() "
     f"where school_id = '{ECOLE}' and corrected_at is null")
for i, a in enumerate(agents):
    brut = round(AGENTS[i][6] * 1.08)
    if i < len(connus):
        base(f"update staff_contracts set amount_in_cents = {brut} where staff_member_id = '{a}' and corrected_at is null")
    else:
        copie("staff_contracts", f"id = '{modele_contrat}'", id=ident(f"contrat-{i}"), staff_member_id=a, amount_in_cents=brut,
              effective_from="2026-12-01" if i == 11 else "2026-08-01")

# ── Les ordres : le mois courant en préparation, quatre mois validés ──
premier = AUJOURDHUI.date().replace(day=1)


def mois(n):
    m = premier.year * 12 + premier.month - 1 - n
    return date(m // 12, m % 12 + 1, 1)


ligne_modele = base(f"select l.id from payroll_lines l join payrolls p on p.id = l.payroll_id "
                    f"where p.school_id = '{ECOLE}' and p.status = 'VALIDATED' limit 1")
paie_modele = base(f"select id from payrolls where school_id = '{ECOLE}' and status = 'VALIDATED' limit 1")
base(f"create table if not exists tnra_ligne as select * from payroll_lines where id = '{ligne_modele}';"
     f"create table if not exists tnra_paie as select * from payrolls where id = '{paie_modele}';")
base(f"""
delete from payroll_arrear_priorities where school_id = '{ECOLE}';
delete from payroll_gestures where school_id = '{ECOLE}';
delete from payroll_line_deductions where school_id = '{ECOLE}';
delete from payroll_deductions where school_id = '{ECOLE}';
delete from payroll_variables where school_id = '{ECOLE}';
delete from payroll_lines where school_id = '{ECOLE}';
delete from payrolls where school_id = '{ECOLE}';
""")
# (recul, net total, brut total, part versée, l'agent qu'on n'a pas payé)
ORDRES = [(1, 285720, 308800, 60, None), (2, 282270, 310350, 100, 0), (3, 284670, 312750, 100, None), (4, 281720, 309800, 100, None)]
for recul, net_total, brut_total, part, impaye in ORDRES:
    m, paie, geste = mois(recul), ident(f"paie-{recul}"), ident(f"validation-{recul}")
    fin = datetime(m.year, m.month, 26, 9, 12, tzinfo=timezone.utc).isoformat()
    base(
        "insert into payrolls select (jsonb_populate_record(null::payrolls, to_jsonb(t) || '" + json.dumps(dict(
            id=paie, month=str(m), status="VALIDATED", submitted_at=fin, validated_at=fin, validation_gesture_id=geste,
            submitted_by=caisse.email, validated_by=direction.email, return_reason=None, payout_percent=part,
            payout_reason="Trésorerie" if part < 100 else None)) + "'::jsonb)).* from tnra_paie t")
    nets = [a[6] for a in AGENTS[:11]]
    nets[1] += net_total - sum(nets)
    reste_brut = brut_total - sum(nets) - (5000 if recul >= 2 else 0)
    for i, net in enumerate(nets):
        ipr = reste_brut // 11 + (reste_brut % 11 if i == 0 else 0)
        avance = 5000 if i == 1 and recul >= 2 else 0
        du = net * part // 100
        base("insert into payroll_lines select (jsonb_populate_record(null::payroll_lines, to_jsonb(t) || '" + json.dumps(dict(
            id=ident(f"ligne-{recul}-{i}"), payroll_id=paie, staff_member_id=agents[i], currency="USD",
            base_in_cents=net + ipr + avance, gross_in_cents=net + ipr + avance, overtime_minutes=0, overtime_in_cents=0, allowance_in_cents=0,
            dependent_children=0, advance_in_cents=avance, net_in_cents=net, absence_in_cents=0, ipr_in_cents=ipr,
            cnss_in_cents=0, childcare_in_cents=0, custom_deductions_in_cents=0, payout_percent=part, fixed_payout_in_cents=None,
            to_pay_in_cents=du, deferred_in_cents=net - du, payslip_document_id=None)) + "'::jsonb)).* from tnra_ligne t")
        if i == impaye:
            continue
        verse = 7135 if (recul, i) == (1, 0) else du
        mode, detail = AGENTS[i][4:6]
        jour = datetime(m.year, m.month, 28, 9, i, tzinfo=timezone.utc).isoformat()
        champs = dict(id=ident(f"versement-{recul}-{i}"), school_id=ECOLE, payroll_id=paie, staff_member_id=agents[i],
                      validation_gesture_id=geste, amount_in_cents=verse, currency="USD", mode=mode, signed_register=mode == "CASH",
                      operator=detail if mode == "MOBILE_MONEY" else None,
                      payout_phone=f"+2438190233{45 + i}" if mode == "MOBILE_MONEY" else None,
                      bank_name=detail if mode == "BANK" else None, bank_account=f"00012345{i:02}" if mode == "BANK" else None,
                      reference=None if mode == "CASH" else f"TX4310{recul}8{i:02}", paid_at=jour, server_updated_at=jour,
                      created_at=jour, created_by=caisse.email, version=0)
        base("insert into payroll_disbursements select (jsonb_populate_record(null::payroll_disbursements, '"
             + json.dumps(champs) + "'::jsonb)).*")
base("drop table tnra_ligne; drop table tnra_paie")

# ── Les avances de l'onglet « Avances et caisse » ──
def avance(cle, agent, cents, motif, mode, jour, fois=1):
    j = quand(jour)
    base("insert into salary_advances select (jsonb_populate_record(null::salary_advances, '" + json.dumps(dict(
        id=ident(cle), school_id=ECOLE, staff_member_id=agents[agent], amount_in_cents=cents, currency="USD", installments=fois,
        first_month=j[:8] + "01", reason=motif, mode=mode, granted_on=j[:10], client_recorded_at=j, server_updated_at=j,
        created_at=j, created_by=caisse.email, version=0, debt_acknowledged=True,
        reference=None if mode == "CASH" else "TX43100001")) + "'::jsonb)).*")


avance("av-kalala", 5, 6000, "MEDICAL", "MOBILE_MONEY", (8, 12))
avance("av-mayala", 4, 10000, "SCHOOLING", "CASH", (9, 5))
avance("av-kasongo", 3, 3000, "TRANSPORT", "CASH", (9, 5))
avance("av-ngoyi", 1, 15000, "RENT", "MOBILE_MONEY", (5, 3), 3)
base(f"update salary_advances set first_month = '{mois(4)}', granted_on = '{mois(4)}' where id = '{ident('av-ngoyi')}'")
for rang, recul in enumerate((4, 3, 2), 1):
    base("insert into salary_advance_deductions select (jsonb_populate_record(null::salary_advance_deductions, '" + json.dumps(dict(
        id=ident(f"retenue-{recul}"), school_id=ECOLE, advance_id=ident("av-ngoyi"), payroll_id=ident(f"paie-{recul}"),
        staff_member_id=agents[1], rank=rang, due_in_cents=5000, taken_in_cents=5000, carried_in_cents=0,
        created_at=quand((9, 5)), created_by="SYSTEM")) + "'::jsonb)).*")


# ── Les dépenses, jour par jour ──
def depense(cle, type_, titre, cents, devise, jour, fournisseur, source="CASH", par=caisse, texte="Besoin courant de l’école.",
            minutes=0, **plus):
    return dict(id=ident(cle), typeId=types[type_], title=titre, description=texte, amountInCents=cents, currency=devise,
                expenseDate=quand(jour)[:10], supplier=fournisseur, fundingSource=source, clientUpdatedAt=quand(jour, minutes), **plus)


def geste(compte, cle, chemin, jour, texte=None, **plus):
    geste.n += 1
    compte.post(f"/sync/expenses/{ident(cle)}/{chemin}", decidedAt=quand(jour, 20 + geste.n % 40),
                message=dict(id=ident(f"geste-{geste.n}"), body=texte), **plus)


geste.n = 0


def demande(type_, titre, cents, devise, jour, fournisseur, etat="attente", source="CASH", relances=0, cle=None, **plus):
    cle = cle or titre
    caisse.post("/sync/expenses", expense=depense(cle, type_, titre, cents, devise, jour, fournisseur, source, **plus))
    if etat in ("approuvee", "payee"):
        geste(direction, cle, "decision", jour, action="APPROVE")
    if etat == "refusee":
        geste(direction, cle, "decision", jour, "Déjà couverte par une autre demande.", action="REFUSE")
    if etat == "payee":
        geste(direction, cle, "payment", jour, fundingSource=source)
    for _ in range(relances):
        geste(caisse, cle, "reminder", (9, 4), "Une réponse, s’il vous plaît ?")


def declaration(type_, titre, cents, devise, jour, fournisseur, visa=None):
    d = dict(expense=depense(titre, type_, titre, cents, devise, jour, fournisseur), disbursedAt=quand(jour, 5),
             message=dict(id=ident(f"accord-{titre}"), body="Accord donné de vive voix."), authorId=caisse.id)
    f = "----tnra"
    corps = b"".join(
        f'--{f}\r\nContent-Disposition: form-data; name="{n}"{nom}\r\nContent-Type: {t}\r\n\r\n'.encode() + o + b"\r\n"
        for n, nom, t, o in (("declaration", "", "application/json", json.dumps(d).encode()),
                             ("voucher", '; filename="bon.png"', "image/png", photo()))) + f"--{f}--\r\n".encode()
    envoi("/sync/expenses/declarations", corps, caisse.jeton, "multipart/form-data; boundary=" + f)
    if visa:
        geste(direction, titre, visa, jour, "Montant plus élevé que convenu." if visa == "flag" else None)


USD, CDF = "USD", "CDF"
D = [
    # samedi 5 septembre : 11 dépenses, 4 en attente, engagé 420 000 FC + 1 650 $
    ("INTERNET", "Abonnement fibre — trimestre", 42000, USD, (9, 5), "Vodacom", "approuvee"),
    ("FOURNITURES", "Cahiers et craies — 2e trimestre", 15000000, CDF, (9, 5), "Librairie Papyrus", "approuvee"),
    ("ELECTRICITE", "Facture SNEL octobre", 27000000, CDF, (9, 5), "SNEL", "approuvee"),
    ("MATERIEL", "Ventilateurs salles 3e et 4e", 38000, USD, (9, 5), "Quincaillerie du Centre", "approuvee"),
    ("ENTRETIEN", "Réparation toiture bloc A", 60000, USD, (9, 5), "Atelier Kintambo", "approuvee"),
    ("ENTRETIEN", "Réparation toiture bloc B", 25000, USD, (9, 5), "Atelier Kintambo", "approuvee"),
    ("ENTRETIEN", "Peinture salle de classe", 12000, USD, (9, 5), "Atelier Kintambo"),
    ("ENTRETIEN", "Réparation portail", 9500, USD, (9, 5), "Atelier Kintambo"),
    ("DIVERS", "Timbres et photocopies", 3550000, CDF, (9, 5), "Bureau Plus"),
    # vendredi 4 : 1 déclarée, 1 approuvée 128 $, 1 en attente
    ("FOURNITURES", "Manuels de lecture", 12800, USD, (9, 4), "Librairie Papyrus", "approuvee"),
    ("ELECTRICITE", "Facture REGIDESO août", 21000000, CDF, (9, 4), "REGIDESO"),
    # jeudi 3 : 150 $ approuvés, 2 en attente, 1 refusée
    ("SECURITE", "Gardiennage de nuit", 15000, USD, (9, 3), "Sécurité Plus", "approuvee"),
    ("DIVERS", "Petites fournitures du bureau", 9600000, CDF, (9, 3), "Bureau Plus"),
    ("INTERNET", "Recharge du secrétariat", 14500, USD, (9, 3), "Airtel"),
    ("CARBURANT", "Course en ville", 4500000, CDF, (9, 3), "Station Engen", "refusee"),
    # mercredi 2 : 2 déclarées, 2 en attente
    ("MATERIEL", "Tableau blanc", 14800, USD, (9, 2), "Quincaillerie du Centre"),
    ("INTERNET", "Crédit téléphonique", 19000000, CDF, (9, 2), "Vodacom"),
    ("SECURITE", "Uniforme du gardien", 11300, USD, (9, 1), "Sécurité Plus"),
    ("CARBURANT", "Carburant du générateur", 10600000, CDF, (8, 31), "Station Engen"),
    ("INTERNET", "Réparation du routeur", 8800, USD, (8, 31), "Vodacom"),
    ("SECURITE", "Gardiennage — août", 14600, USD, (8, 29), "Sécurité Plus", "payee"),
    ("ELECTRICITE", "Compteur SNEL", 31050000, CDF, (8, 29), "Régie du Centre"),
    ("ENTRETIEN", "Plomberie des sanitaires", 34900, USD, (8, 29), "Atelier Kintambo"),
    ("MATERIEL", "Bancs de la cour", 50000, USD, (8, 29), "Atelier Kintambo"),
    ("FOURNITURES", "Registres de classe", 7700, USD, (8, 28), "Bureau Plus", "attente", "MOBILE_MONEY", 1),
    ("ENTRETIEN", "Serrures du bloc C", 14200, USD, (8, 28), "Atelier Kintambo", "attente", "CASH", 1),
    ("FOURNITURES", "Papier pour les examens", 12600, USD, (8, 27), "Bureau Plus", "attente", "CASH", 1),
    ("CARBURANT", "Location du bus", 20250000, CDF, (8, 26), "Transco", "attente", "CASH", 1),
    ("CARBURANT", "Taxi des enseignants", 10000000, CDF, (8, 26), "Transco", "attente", "CASH", 1),
    ("INTERNET", "Forfait du préfet", 12000, USD, (8, 25), "Airtel", "attente", "CASH", 1),
    ("ENTRETIEN", "Vitres cassées", 11900, USD, (8, 24), "Atelier Kintambo", "attente", "CASH", 1),
    ("SECURITE", "Torches et piles", 9000, USD, (8, 24), "Sécurité Plus", "attente", "CASH", 1),
    ("CARBURANT", "Carburant bus scolaire", 15500000, CDF, (8, 19), "Station Engen"),
    ("DIVERS", "Impression des affiches", 6050000, CDF, (8, 22), "Bureau Plus", "approuvee"),
    ("ENTRETIEN", "Rideaux de la salle", 14600, USD, (8, 20), "Atelier Kintambo", "approuvee"),
    ("MATERIEL", "Chaises du réfectoire", 45000, USD, (8, 21), "Atelier Kintambo", "refusee"),
    # Payées d'août : 1 847 000 FC et 1 820 $ sur les jours restants
    ("ELECTRICITE", "Facture SNEL août", 31000000, CDF, (8, 21), "Régie du Centre", "payee", "BANK"),
    ("FOURNITURES", "Craies et registres", 23000, USD, (8, 20), "Librairie Papyrus", "payee", "BANK"),
    ("FOURNITURES", "Manuels du maître", 31000, USD, (8, 18), "Librairie Papyrus", "payee", "BANK"),
    ("CARBURANT", "Déplacement à la sous-division", 9000000, CDF, (8, 18), "Transco", "payee"),
    ("EVENEMENTS", "Fête de la rentrée", 38000000, CDF, (8, 17), "Traiteur Mama Lisette", "payee", "MOBILE_MONEY"),
    ("MATERIEL", "Armoire du secrétariat", 27000, USD, (8, 14), "Atelier Kintambo", "payee"),
    ("ENTRETIEN", "Peinture du bloc A", 26500, USD, (8, 12), "Atelier Kintambo", "payee", "MOBILE_MONEY"),
    ("SECURITE", "Gardiennage — juillet", 15000, USD, (8, 11), "Sécurité Plus", "payee"),
    ("EVENEMENTS", "Réunion des parents", 22000000, CDF, (8, 10), "Traiteur Mama Lisette", "payee"),
    ("FOURNITURES", "Papier et encre", 19500, USD, (8, 8), "Bureau Plus", "payee", "BANK"),
    ("INTERNET", "Fibre — août", 12000, USD, (8, 7), "Vodacom", "payee", "MOBILE_MONEY"),
    ("CARBURANT", "Carburant du mois", 11850000, CDF, (8, 6), "Station Engen", "payee"),
    ("FOURNITURES", "Cahiers de textes", 28000, USD, (8, 5), "Librairie Papyrus", "payee"),
]
caisse.post("/sync/expenses", expense=depense("Transport de fournitures", "CARBURANT", "Transport de fournitures", 8050000, CDF,
                                              (8, 13), "Transco"))
geste(caisse, "Transport de fournitures", "reminder", (9, 4), "Une réponse, s’il vous plaît ?")
declaration("ELECTRICITE", "Facture SNEL", 34200000, CDF, (9, 4), "Station Engen")
declaration("DIVERS", "Produits d’entretien", 7250000, CDF, (9, 2), "Bureau Plus")
declaration("CARBURANT", "Course de la direction", 9000000, CDF, (9, 2), "Transco")
declaration("DIVERS", "Petite caisse — divers", 3050000, CDF, (8, 31), "Bureau Plus")
declaration("DIVERS", "Collation du personnel", 6300000, CDF, (8, 15), "Traiteur Mama Lisette", "visa")
declaration("CARBURANT", "Transport des bulletins", 7200000, CDF, (8, 15), "Transco", "visa")
declaration("DIVERS", "Photocopies urgentes", 16500000, CDF, (8, 10), "Bureau Plus", "flag")
for d in D:
    demande(*d)
# La récurrente : mensuelle, prochaine échéance dans dix jours.
echeance = AUJOURDHUI.date() + timedelta(days=10)
avant = echeance.replace(day=1) - timedelta(days=1)
jour = MAQUETTE - (AUJOURDHUI.date() - avant.replace(day=min(echeance.day, avant.day)))
demande("ELECTRICITE", "Facture REGIDESO", 42850000, CDF, (jour.month, jour.day), "REGIDESO", "payee", recurrenceFrequency="MONTHLY")
# Les deux avances au personnel, hors totaux.
demande("STAFF_ADVANCE", "Avance sur salaire — Mwamba Ilunga Clarisse", 8000, USD, (9, 5), "Mwamba Ilunga Clarisse", source="MOBILE_MONEY",
        minutes=30, staffAdvance=dict(staffMemberId=agents[7], nature="ADVANCE", installments=1, reason="MEDICAL"))
demande("STAFF_ADVANCE", "Prêt au personnel · 3 mois — Kiala Mvuemba Hervé", 18000, USD, (9, 5), "Kiala Mvuemba Hervé", "approuvee",
        minutes=40, staffAdvance=dict(staffMemberId=agents[11], nature="LOAN", installments=3, reason="RENT"))
# L'an dernier, en pointillé.
for i, (fc, usd) in enumerate(((410, 164), (440, 192), (220, 256), (440, 250), (445, 200), (345, 330), (355, 200), (350, 180), (370, 250),
                               (300, 170), (260, 210), (410, 230))):
    m = (7 + i) % 12 + 1
    j = date(2025 if m >= 8 else 2026, m, 12)
    for devise, montant, type_ in ((CDF, fc * 1000000, "ELECTRICITE"), (USD, usd * 1000, "FOURNITURES")):
        t = datetime(j.year, j.month, j.day, 9, tzinfo=timezone.utc).isoformat().replace("+00:00", "Z")
        cle = f"an-dernier-{i}-{devise}"
        caisse.post("/sync/expenses", expense=depense(cle, type_, "Charges du mois", montant, devise, (9, 5), "SNEL")
                    | dict(expenseDate=str(j), clientUpdatedAt=t))
        for n, (chemin, plus) in enumerate((("decision", dict(action="APPROVE")), ("payment", dict(fundingSource="CASH")))):
            direction.post(f"/sync/expenses/{ident(cle)}/{chemin}", decidedAt=t[:11] + f"1{n}:00:00Z",
                           message=dict(id=ident(f"{cle}-{chemin}"), body=None), **plus)
print("Dépenses de test prêtes :", base(f"select count(*) || ' dépenses' from expenses where school_id = '{ECOLE}'"))
