"""Remplit la base du TNRA pour RH · Paie v2, au lundi 5 octobre 2026, 10 h : septembre est pointé et clos,
aucune paie n'est encore soumise.

Les écoles, les comptes, les 14 agents et leurs pointages sont ceux de RH · Présences (tnra/jeux/rh_presences.py),
fictifs. S'y ajoutent les réglages des paiements et un plafond de déclaration. Tout passe par l'API.

À lancer par `./tnra/horloge/horloge.sh jeu paie`, avec TNRA_DATE="2026-10-05 10:00"."""
import os
from datetime import date

VOULUE = os.environ["TNRA_DATE"]
# Le jeu des présences n'accepte que ses propres dates : on en reprend les étapes, pas la fin.
os.environ["TNRA_DATE"] = "2026-09-30 15:00"
import rh_presences as pres  # noqa: E402

rh = pres.rh
JOUR, HEURE = date.fromisoformat(VOULUE[:10]), VOULUE[11:]
CAISSE = 500_000  # la caisse en dollars s'ouvre ce matin avec 5 000 $
PLAFOND = 100_000  # 1 000 $ de déclarations non encore vérifiées


def regler_les_paiements(qui):
    """La déclaration est ouverte, sous plafond ; tout le reste garde les défauts du serveur."""
    socle = rh.appel("GET", f"/sync/referential?schoolId={qui['ecole']}", jeton=qui["jeton"])
    actuels = socle["payrollSettings"]
    paiements = {**actuels["payments"], "declarationEnabled": True,
                 "declarationLimits": [{"currency": "USD", "limitInCents": PLAFOND}],
                 "manualArrearDeclarationLimits": [{"currency": "USD", "limitInCents": PLAFOND}]}
    gardes = {c: v for c, v in actuels.items() if c not in ("deductionTypes", "version", "workDaysDivisor")}
    rendu = rh.appel("PUT", "/sync/payroll-settings", {"authorId": qui["id"], "settings": {
        **gardes, "payments": paiements, "expectedVersion": actuels["version"],
        "clientUpdatedAt": pres.a(JOUR, "08:00")}}, qui["jeton"])
    assert rendu["settings"]["payments"]["declarationEnabled"], rendu


def verifier(qui):
    livre = rh.appel("GET", "/hr/payrolls/2026-09/dashboard", jeton=qui["jeton"])
    assert livre["status"] in ("NONE", "DRAFT") and livre["circuit"]["attendanceClosedAt"], livre["circuit"]
    for devise in livre["currencies"]:
        print(devise["currency"], "net du mois", devise["forecast"]["netInCents"] / 100,
              "·", len(devise["rows"]), "agents")


def remplir():
    qui, _ = pres.ouvrir()
    fin = date(2026, 9, 30)
    pres.regler(fin, "15:00")
    pres.pointer_du(qui, pres.SEPT, fin, pres.CLES)
    # Les deux oublis du jeu des présences sont rattrapés : le mois se clôt entier.
    for cle in ("tshibangu", "kasongo"):
        pres.pointer(qui, cle, date(2026, 9, 22), {"status": "PRESENT", "arrivalTime": "07:15"}, "08:30")
    pres.regler(fin, "17:00")
    pres.geste(qui, "CLOSE_MONTH", fin, "16:55")
    pres.regler(JOUR, HEURE)
    regler_les_paiements(qui)
    rh.appel("POST", "/treasury/cash-registers", {"currency": "USD", "openingAmountInCents": CAISSE}, qui["jeton"])
    verifier(qui)
    print("RH · Paie de test prêt : septembre clos, rien de payé.")


if __name__ == "__main__":
    remplir()
