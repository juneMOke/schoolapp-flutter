"""Remplit la base du TNRA d'une boutique proche des maquettes : tailles,
ruptures, stock bas, articles à remettre, ventes dans les deux monnaies.

À lancer une fois, pendant `./tnra/tnra.sh --explorer`, puis recopier la base
en référence (voir le README). N'écrit que par l'API du serveur du TNRA."""
import json
import os
import subprocess
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timedelta, timezone

API = f"http://127.0.0.1:{os.environ['TNRA_PORT_SERVEUR']}/api/v1"
assert "tnra" in os.environ["TNRA_BASE_JEU"]


def base(requete):
    return subprocess.run(
        ["docker", "exec", os.environ["TNRA_PG_CONTENEUR"], "psql", "-U", os.environ["TNRA_PG_USER"],
         "-d", os.environ["TNRA_BASE_JEU"], "-Atc", requete],
        capture_output=True, text=True, check=True).stdout.strip()


def appel(methode, chemin, corps, jeton=None):
    r = urllib.request.Request(API + chemin, json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json"})
    if jeton:
        r.add_header("Authorization", f"Bearer {jeton}")
    try:
        with urllib.request.urlopen(r, timeout=60) as rep:
            return json.loads(rep.read() or b"null")
    except urllib.error.HTTPError as e:
        raise SystemExit(f"{methode} {chemin} -> {e.code} {e.read().decode()[:600]}")


def heure(jours=0, minutes=0):
    t = datetime.now(timezone.utc) - timedelta(days=jours, minutes=minutes)
    return t.isoformat(timespec="milliseconds").replace("+00:00", "Z")


email = os.environ["TNRA_DIRECTION_EMAIL"]
passe = os.environ.get("TNRA_DIRECTION_MOT_DE_PASSE") or os.environ["TNRA_MOT_DE_PASSE"]
session = appel("POST", "/auth/login", {"email": email, "password": passe})
jeton = session.get("accessToken") or session["token"]
moi, ecole = base(f"select id, school_id from app_user where email = '{email}'").split("|")
annee = base(f"select id from academic_years where school_id = '{ecole}' and is_current")
niveaux = [l.split("|") for l in base(
    "select l.school_level_id, l.price_in_cents from boutique_article_level_prices l "
    "join boutique_articles a on a.id = l.article_id "
    f"where a.label = 'Achat Lacoste' and a.academic_year_id = '{annee}'").splitlines()]
eleves = [l.split("|") for l in base(
    "select distinct on (school_level_id) student_id, school_level_id from enrollments "
    f"where academic_year_id = '{annee}' and school_level_id is not null order by school_level_id, id").splitlines()]
prix_de = {n: int(p) for n, p in niveaux}
eleves = [(e, n) for e, n in eleves if n in prix_de][:8]


def neuf(cle):
    """Un identifiant stable : rejouer le script ne crée aucun doublon."""
    neuf.n += 1
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"tnra-boutique/{ecole}/{cle}/{neuf.n}"))


neuf.n = 0


def article(label, famille, tailles, seuil, prix=None, grille=None, suivi=True, devise="USD"):
    deja = base(f"select id from boutique_articles where academic_year_id = '{annee}' and label = '{label}' and active")
    return deja or appel("POST", "/boutique/articles", {
        "academicYearId": annee, "label": label, "family": famille, "currency": devise, "active": True,
        "pricingMode": "PRIX_PAR_NIVEAU" if grille else "PRIX_UNIQUE", "unitPriceInCents": prix,
        "levelPrices": [{"schoolLevelId": n, "priceInCents": grille(p)} for n, p in prix_de.items()] if grille else None,
        "stockTracked": suivi, "sizeScheme": tailles, "alertThreshold": seuil}, jeton)["id"]


def gestes(liste):
    r = appel("POST", "/sync/boutique/stock-gestures", {"authorId": moi, "sentAt": heure(), "gestures": liste}, jeton)
    mauvais = [x for x in r["results"] if x.get("status") not in ("APPLIED", "DUPLICATE")]
    if mauvais:
        raise SystemExit(f"Gestes refusés : {mauvais}")


def depart(art, compte):
    return {"id": neuf("boutique"), "kind": "OPENING", "articleId": art, "recordedAt": heure(20),
            "sizes": [{"size": t, "counted": n} for t, n in compte.items()]}


def recu(art, compte, jours, fournisseur):
    return {"id": neuf("boutique"), "kind": "RECEPTION", "articleId": art, "recordedAt": heure(jours),
            "supplier": fournisseur, "sizes": [{"size": t, "quantity": n} for t, n in compte.items()]}


def vente(jours, lignes, devise="USD", payeur=None):
    """`lignes` : [(article, élève ou None, taille, quantité, prix, remis)]."""
    total = sum(q * p for _, _, _, q, p, _ in lignes)
    percu = [{"amountInCents": total, "currency": "USD"}]
    if devise == "CDF":
        exact = total * TAUX
        arrondi = round(exact / 50000) * 50000
        percu = [{"amountInCents": arrondi, "currency": "CDF", "rate": TAUX, "pivotCurrency": "USD",
                  "roundingInCents": arrondi - exact}]
    corps = {"sale": {"id": neuf("boutique"), "academicYearId": annee, "saleContract": 2,
                      "amounts": [{"amountInCents": total, "currency": "USD"}], "tenders": percu,
                      "soldAt": heure(jours, 7), "sentAt": heure(), **(payeur or {})},
             "authorId": moi,
             "lines": [{"id": neuf("boutique"), "articleId": a, "beneficiaryStudentId": e and e[0],
                        "schoolLevelId": e and e[1], "size": t, "quantity": q, "unitPriceInCents": p,
                        "lineTotalInCents": q * p, "currency": "USD", "deliveredQuantity": r}
                       for a, e, t, q, p, r in lignes]}
    appel("POST", "/sync/boutique/sales", corps, jeton)


TAUX = int(float(os.environ.get("TNRA_TAUX", "2300")))
AGES = ["AGE_4", "AGE_6", "AGE_8", "AGE_10", "AGE_12", "AGE_14", "AGE_16"]

polo = article("Polo Lacoste", "UNIFORME", "AGE", 3, grille=lambda p: p)
chemise = article("Chemise blanche", "UNIFORME", "AGE", 3, grille=lambda p: p - 200)
ecusson = article("Écusson brodé", "UNIFORME", "NONE", 10, prix=1000)
sport = article("Tenue de sport (survêtement)", "UNIFORME", "LETTER", 3, grille=lambda p: p + 700)
carnet = article("Carnet de liaison", "FOURNITURES", "NONE", 10, prix=500)
# Le seul prix en francs : payé en dollars, il fait rendre des francs.
article("Badge de l’école", "FOURNITURES", "NONE", 0, prix=1_200_000, suivi=False, devise="CDF")
# Un seul exemplaire : en vendre deux en laisse un à remettre.
cravate = article("Cravate de l’école", "UNIFORME", "NONE", 1, prix=300)
article("Duplicata de bulletin", "ACTES", "NONE", 0, prix=400, suivi=False)

STOCK_FAIT = base(f"select count(*) from boutique_stock_levels l join boutique_articles a "
                  f"on a.product_id = l.product_id where a.id = '{polo}'") != "0"


def gestes_une_fois(liste):
    if not STOCK_FAIT:
        gestes(liste)


gestes_une_fois([depart(polo, dict(zip(AGES, (2, 3, 11, 6, 9, 13, 4)))),
        depart(chemise, dict(zip(AGES, (2, 3, 16, 6, 17, 8, 4)))),
        depart(ecusson, {None: 30}), depart(sport, {"S": 1, "M": 12, "L": 7, "XL": 7}),
        depart(carnet, {None: 15}), depart(cravate, {None: 1})])
gestes_une_fois([recu(polo, {"AGE_12": 8}, 6, "Atelier Mama Lisette"), recu(carnet, {None: 20}, 3, "Papeterie du Centre")])

e = eleves
nomme = {"payerFirstName": "Chantal", "payerLastName": "Mwepu", "payerMiddleName": "Kalonji"}


def p(a, el, ecart=0):
    return prix_de[el[1]] + ecart


vente(12, [(polo, e[0], "AGE_4", 2, p(polo, e[0]), 2)], payeur=nomme)
vente(10, [(polo, e[1], "AGE_4", 2, p(polo, e[1]), 0), (ecusson, e[1], None, 1, 1000, 1)])
vente(9, [(sport, e[2], "S", 3, p(sport, e[2], 700), 1)], "CDF", nomme)
vente(4, [(carnet, None, None, 2, 500, 2), (ecusson, e[3], None, 1, 1000, 1)], "CDF")
vente(3, [(polo, e[4], "AGE_6", 2, p(polo, e[4]), 2), (carnet, e[4], None, 1, 500, 1)])
vente(2, [(chemise, e[5], "AGE_8", 2, p(chemise, e[5], -200), 2)], "CDF")
vente(1, [(polo, e[6], "AGE_16", 1, p(polo, e[6]), 1), (sport, e[6], "M", 1, p(sport, e[6], 700), 1)], payeur=nomme)
vente(0, [(ecusson, e[7], None, 2, 1000, 2)])
vente(0, [(carnet, None, None, 3, 500, 3)], "CDF")
print("Boutique de test prête.")
