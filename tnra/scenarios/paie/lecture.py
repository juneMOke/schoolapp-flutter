"""RH · Paie v2 en lecture : ce que l'écran montre est ce que le serveur calcule."""
from scenarios import scenario
from scenarios.paie.gestes import livre, montre_montant

TABLEAU = "/home/paie-tableau-de-bord"


@scenario("le tableau de bord s'ouvre sur septembre, pointage clos", "paie-tableau-de-bord", "direction", ordre=1)
def tb1(a):
    a.aller(TABLEAU, mois="2026-09")
    a.charge()
    a.voit("Paie")
    montre_montant(a, livre("2026-09")["currencies"][0]["forecast"]["netInCents"])
