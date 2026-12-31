"""Ce que les scénarios de la paie partagent : l'API d'une autre tablette, la base, les montants."""
import json
import os
import re
import urllib.error
import urllib.request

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
