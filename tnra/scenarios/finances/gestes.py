"""Les gestes communs aux scénarios Finances : ouvrir une page, retrouver un élève du jeu, encaisser au guichet, et
le « second poste », qui passe par l'API."""
import functools
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from datetime import date
from pathlib import Path

TDB, GUICHET, FRAIS = "/finances/finances-dashboard", "/finances/facturations", "/finances/fin-frais"
AUJOURDHUI = date(2026, 9, 5)
VERSEMENT, CORRECTION = r"POST .*/sync/payments$", r"POST .*/sync/payment-corrections$"
STATS, JOURNAL = r"GET .*/finance-stats/fees/v2/dashboard", r"GET .*/finance-stats/fees/v2/payments"


@functools.cache
def jeu():
    """Le jeu de données : ses identifiants fixes et ses appels à l'API."""
    sys.path.insert(0, str(Path(__file__).parents[2] / "jeux"))
    import finances
    return finances


def nomme(nom):
    """L'élève que la maquette nomme : « Banza Kasongo Josué »."""
    return next(e for e in jeu().liste() if f"{e['nom']} {e['post']} {e['prenom']}" == nom)


def annuel():
    """(nom, annuel, classique) de l'élève du jeu au matricule du vrai format : l'annuel suit le code de sa classe."""
    e = next(e for e in jeu().liste() if e.get("matricule"))
    return f"{e['nom']} {e['post']} {e['prenom']}", f"GO-{e['niveau']}-{e['numero']:06}", e["matricule"]


def texte_pdf(octets):
    """Le texte imprimé, sans espaces : la justification en ajoute."""
    r = subprocess.run(["pdftotext", "-", "-"], input=octets, capture_output=True, check=True)
    return re.sub(r"\s+", "", r.stdout.decode())


def salle(classe):
    """(niveau, cycle, classe) de l'année, par le code du niveau."""
    j = jeu()
    return j.salles(j.base(f"select id from academic_years where school_id = {ecole()} and is_current"))[classe]


# ── Textes : l'app sépare les milliers par des espaces insécables ──
def lisse(texte):
    return re.sub(r"[\u00a0\u202f\u2009]", " ", texte).replace("\u2212", "-").replace("’", "'")


def lit(a):
    return [lisse(t) for t in a.textes()]


def vu(a, texte):
    return any(lisse(texte).casefold() in v.casefold() for v in lit(a))


def montre(a, *textes, delai=45):
    """Chaque texte finit par s'afficher ; espaces, apostrophes et casse à plat."""
    for t in textes:
        cherche = (lambda: any(t.search(v) for v in lit(a))) if isinstance(t, re.Pattern) else (lambda: vu(a, t))
        a.attendre(cherche, f"« {getattr(t, 'pattern', t)} »", delai)


def cache(a, *textes):
    for t in textes:
        a.verifie(not vu(a, t), f"« {t} » ne devrait pas s'afficher.")


def toucher(a, texte, n=0, exact=False):
    """Comme `a.toucher`, mais espaces, apostrophes et casse à plat. Un texte entier l'emporte sur un morceau."""
    cible = lisse(texte).casefold()

    def rangs():
        tous = a.textes()
        entiers = [t for t in tous if lisse(t).strip().casefold() == cible]
        return entiers or ([] if exact else [t for t in tous if cible in lisse(t).casefold()])
    vus = a.attendre(rangs, f"« {texte} »")
    voulu = vus[n]
    # Une ligne de tableau sous le bas de l'écran ne remonte pas d'elle-même : on y descend.
    places = [l for l in a.lignes() if l[4].strip() == voulu.strip()]
    if places and all(l[1] > 1040 for l in places):
        a.ordre("scroll", dy=places[0][1] - 600)
        time.sleep(0.4)
    # Le pilote compte les textes de même écriture : on lui rend le rang parmi eux.
    a.toucher(voulu, sum(v == voulu for v in vus[:n if n >= 0 else len(vus) + n]))


def ouvrir(a, page, attendu=None, delai=45, **question):
    """La page relue depuis l'accueil, au format poste."""
    a.fermer()
    a.format("poste")
    a.aller("/home")
    time.sleep(0.4)
    if vu(a, "Abandonner cet encaissement ?"):
        toucher(a, "Abandonner", -1, exact=True)
        time.sleep(0.6)
        a.aller("/home")
    a.aller(page, **question)
    a.charge()
    if attendu:
        montre(a, attendu, delai=delai)


def compte(a, nom):
    """Sur une tablette neuve, la page attend que l'élève descende."""
    ouvrir(a, f"{GUICHET}/compte/{nomme(nom)['id']}", "Où en est", delai=240)


def encaisser(a, nom, cocher="retards"):
    ouvrir(a, f"{GUICHET}/compte/{nomme(nom)['id']}/encaisser", "Que paie le parent ?", **({"cocher": cocher} if cocher else {}))


def demander(a):
    """Le bouton du récapitulatif : « Encaisser » au poste, « Encaisser 120 $ » au téléphone."""
    toucher(a, a.attendre(lambda: [t for t in a.textes() if re.match(r"Encaisser( \d|$)", lisse(t).strip())], "le bouton Encaisser")[-1], -1)


def valider(a, montant=None):
    """« Encaisser », puis la confirmation (qui redit [montant]), jusqu'au paiement écrit."""
    demander(a)
    montre(a, "Confirmer l'encaissement")
    if montant:
        montre(a, f"Encaisser {montant}")
    confirmer(a)


def confirmer(a):
    toucher(a, next(t for t in reversed(a.textes()) if re.match(r"Encaisser \d", lisse(t))), -1)
    montre(a, "Paiement encaissé", delai=60)


def crayon(a, frais):
    """Le crayon d'un frais : sans texte, au bout de sa ligne, à droite de son montant."""
    x, y, w, h, _ = next(l for l in a.lignes() if lisse(l[4]) == frais)
    montants = [l for l in a.lignes() if abs(l[1] - y) < 26 and l[0] > x + w and re.search(r"(\$|FC)$", l[4].strip())]
    b = min(montants, key=lambda l: l[0])
    a.toucher_point(b[0] + b[2] + 54, b[1] + b[3] // 2)
    montre(a, "Modifier le frais", "Appliquer la modification à")


# ── Base ──
def ecole():
    return f"(select school_id from app_user where email = '{os.environ['TNRA_DIRECTION_EMAIL']}')"


def table(a, requete, *noms):
    return [dict(zip(noms, l.split("|"))) for l in a.base(requete).splitlines()]


def versements(a, nom, depuis="2026-09-05 16:49"):
    """Les versements faits au guichet pendant le passage, du plus ancien au plus récent."""
    return table(a, f"""select p.id, coalesce(p.payer_last_name, ''), p.cancelled_at is not null, coalesce(p.cancellation_reason_code, ''),
        (select string_agg(currency || ':' || amount_in_cents, ' ' order by currency) from payment_tenders t where t.payment_id = p.id),
        (select string_agg(currency || ':' || s, ' ' order by currency) from (select currency, sum(amount_in_cents) s from payment_allocations al
          where al.payment_id = p.id group by 1) x)
        from payments p where p.student_id = '{nomme(nom)['id']}' and p.paid_at >= timestamptz '{depuis}+01' order by p.paid_at""",
                 "id", "payeur", "annule", "motif", "percu", "impute")


def attendre_versement(a, nom, combien=1):
    return a.attendre(lambda: (lambda v: v if len(v) >= combien else None)(versements(a, nom)), f"{combien} versement(s) de {nom} au serveur", 60)


def reste(a, nom, devise):
    return int(a.base("select coalesce(sum(expected_amount_in_cents - amount_paid_in_cents), 0) from student_charges where student_id = "
                      f"'{nomme(nom)['id']}' and currency = '{devise}'"))


# ── Second poste ──
def api(methode, chemin, corps=None, role="DIRECTION"):
    """(code, corps) : un refus se lit, il n'arrête rien."""
    j = jeu()
    r = urllib.request.Request(j.appel.__globals__["API"] + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json",
                                        "Authorization": f"Bearer {j.connexion(os.environ[f'TNRA_{role}_EMAIL'])['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=90) as rep:
            brut = rep.read()
            return rep.status, (json.loads(brut) if brut[:1] in (b"{", b"[") else brut)
    except urllib.error.HTTPError as e:
        if e.code == 401:   # le jeton du second poste a expiré
            j.SESSIONS.clear()
            return api(methode, chemin, corps, role)
        brut = e.read()
        return e.code, (json.loads(brut) if brut[:1] == b"{" else {})


def bilan(periode="day"):
    """{devise: (montant, reçus)} des caisses, lues par le second poste."""
    vue = api("GET", f"/finance-stats/fees/v2/dashboard?period={periode}")[1]
    return {t["currency"]: (t["amountInCents"] // 100, t["receiptCount"]) for t in vue["tills"]}


def attendre(a, condition, quoi, delai=60):
    return a.attendre(condition, quoi, delai)


def pause(s=1.0):
    time.sleep(s)
