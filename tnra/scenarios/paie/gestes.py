"""Ce que les scénarios de la paie partagent : l'API d'une autre tablette, la base, les montants."""
import json
import os
import re
import time
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timedelta, timezone

API = f"http://127.0.0.1:{os.environ.get('TNRA_PORT_SERVEUR', '8090')}/api/v1"
MOIS = "2026-09"
_jetons = {}


def api(methode, chemin, corps=None, qui="DIRECTION"):
    """Un autre appareil : la même API que l'app, sous un autre compte. Rend (code, corps)."""
    if qui not in _jetons:
        code, s = _brut("POST", "/auth/login", {"email": os.environ[f"TNRA_{qui}_EMAIL"],
                                                "password": os.environ["TNRA_MOT_DE_PASSE"]})
        assert code == 200, (code, s)
        _jetons[qui] = s.get("accessToken") or s["token"]
    return _brut(methode, chemin, corps, _jetons[qui])


def _brut(methode, chemin, corps=None, jeton=None):
    r = urllib.request.Request(API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json"})
    if jeton:
        r.add_header("Authorization", f"Bearer {jeton}")
    try:
        with urllib.request.urlopen(r, timeout=60) as rep:
            return rep.status, json.loads(rep.read() or b"null")
    except urllib.error.HTTPError as e:
        brut = e.read()
        try:
            return e.code, json.loads(brut)
        except ValueError:
            return e.code, brut.decode(errors="replace")


def livre(mois=MOIS):
    code, corps = api("GET", f"/hr/payrolls/{mois}/dashboard")
    assert code == 200, (code, corps)
    return corps


def argent(centimes, devise="USD"):
    """« 1 234,56 $ », espaces normalisées ; « 1 234 $ » si le montant est rond : les deux écritures sont admises."""
    entier, reste = divmod(centimes, 100)
    groupe = f"{entier:,}".replace(",", " ")
    signe = "$" if devise == "USD" else "FC"
    return {f"{groupe},{reste:02d} {signe}"} | ({f"{groupe} {signe}"} if reste == 0 else set())


def lisse(texte):
    return re.sub(r"[\s\u00a0\u202f]+", " ", texte)


def lit(a):
    return [lisse(t) for t in a.textes()]


def montre_montant(a, centimes, devise="USD"):
    voulus = argent(centimes, devise)
    a.attendre(lambda: any(v in t for t in lit(a) for v in voulus), f"le montant {sorted(voulus)[0]}")


def paiement(a, condition="true"):
    """Le dernier paiement en base : référence, état, circuit, vérification, total, versé."""
    l = a.base("select id, reference, status, circuit, coalesce(review_status, ''), total_amount_in_cents, "
               f"total_paid_in_cents from payroll_payments where deleted_at is null and {condition} "
               "order by created_at desc limit 1")
    if not l:
        return None
    cles = ("id", "reference", "status", "circuit", "review", "total", "verse")
    d = dict(zip(cles, l.split("|")))
    return {**d, "total": int(d["total"]), "verse": int(d["verse"])}


def etat_du_mois(a, mois=MOIS):
    return a.base(f"select p.status from payrolls p join app_user u on u.school_id = p.school_id "
                  f"where u.email = '{os.environ['TNRA_DIRECTION_EMAIL']}' and p.month = '{mois}-01'")


PAIEMENTS = "/home/paie-paiements"


def heure():
    """L'heure simulée du serveur : celle que porte un geste."""
    with urllib.request.urlopen(API.replace("/api/v1", "/actuator/health"), timeout=30) as rep:
        t = datetime.strptime(rep.headers["Date"], "%a, %d %b %Y %H:%M:%S %Z").replace(tzinfo=timezone.utc)
    return (t - timedelta(seconds=2)).strftime("%Y-%m-%dT%H:%M:%S.000Z")


def auteur(a, qui):
    return a.base(f"select id from app_user where email = '{os.environ[f'TNRA_{qui}_EMAIL']}'")


def brouillon_ailleurs(a, part=60, agents=None):
    """Un brouillon de salaires fait sur une autre tablette de l'économe. Rend son identifiant et ses lignes."""
    code, livre_ = api("GET", f"/hr/payrolls/{MOIS}/preview", qui="ECONOME")
    assert code == 200, (code, livre_)
    lignes = [l for l in livre_["lines"] if l["currency"] == "USD" and l["netInCents"] > 0
              and (agents is None or l["staffMemberId"] in agents)]
    ident = str(uuid.uuid4())
    # Au centime inférieur, comme le serveur (§3.2).
    corps = {"id": ident, "kind": "SALARIES", "month": MOIS, "currency": "USD", "sharePercent": part,
             "roundingStepInCents": 1, "clientUpdatedAt": heure(), "lines": [
                 {"staffMemberId": l["staffMemberId"], "adjusted": False, "plannedMode": "CASH", "items": [
                     {"source": "PAYROLL", "month": MOIS, "dueInCents": l["netInCents"],
                      "amountInCents": l["netInCents"] * part // 100}]} for l in lignes]}
    code, rendu = api("POST", "/sync/payroll-payments", {"payment": corps, "authorId": auteur(a, "ECONOME")}, "ECONOME")
    assert code == 200, (code, rendu)
    return ident, corps["lines"]


def ouvrir_paiement(a, ident):
    a.aller(PAIEMENTS, paiement=ident)
    a.charge()


def montre(a, *textes, delai=45):
    for t in textes:
        cherche = lisse(t).replace("’", "'").casefold()
        a.attendre(lambda: any(cherche in v.replace("’", "'").casefold() for v in lit(a)), f"« {t} »", delai)


def arrive(a, ident, etat, delai=60):
    """Le paiement atteint cet état au serveur."""
    a.attendre(lambda: (paiement(a, f"id = '{ident}'") or {}).get("status") == etat, f"le paiement {etat} au serveur", delai)
    return paiement(a, f"id = '{ident}'")


def toucher_lisse(a, texte):
    """Touche un texte exact dont les espaces peuvent être insécables."""
    montre(a, texte)
    a.toucher(next(t for t in a.textes() if lisse(t).strip() == texte))


CAISSE = 500_000  # l'ouverture de la caisse en dollars, posée par le jeu


def caisse(devise="USD"):
    """Ce que tient la caisse, d'après la Trésorerie."""
    code, vue = api("GET", "/treasury/overview")
    assert code == 200, (code, vue)
    return next(r["balanceInCents"] for r in vue["registers"] if r["register"]["currency"] == devise)
