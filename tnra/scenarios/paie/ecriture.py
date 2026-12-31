"""RH · Paie v2 en écriture : un paiement de bout en bout, joué dans l'ordre dans la vraie application."""
import json
import time

from scenarios import scenario
from scenarios.paie.gestes import (arrive, brouillon_ailleurs, etat_du_mois, montre, montre_montant, ouvrir_paiement,
                                   paiement)

_suivi = {}


@scenario("S1 · l'économe soumet un paiement à 60 % : le mois part chez la direction", "paie-paiements", "econome", ecrit=True, ordre=10)
def s1_soumettre(a):
    ident, lignes = brouillon_ailleurs(a, 60)
    _suivi.update(id=ident, agents=len(lignes))
    total = sum(l["items"][0]["amountInCents"] for l in lignes)
    ouvrir_paiement(a, ident)
    montre(a, "Brouillon")
    montre_montant(a, total)
    a.capture("paiement-brouillon")
    a.toucher("Soumettre")
    p = arrive(a, ident, "SUBMITTED")
    a.verifie(p["total"] == total, f"Total {p['total']} au lieu de {total}.")
    a.verifie(etat_du_mois(a) == "SUBMITTED", f"Le mois est {etat_du_mois(a)}.")
    montre(a, "En attente de validation")


@scenario("S1 · la direction valide : le calcul de septembre se verrouille", "paie-paiements", "direction", ecrit=True, ordre=11)
def s1_valider(a):
    ouvrir_paiement(a, _suivi["id"])
    montre(a, "En attente de validation")
    a.capture("paiement-a-valider")
    a.toucher("Valider")
    p = arrive(a, _suivi["id"], "APPROVED")
    a.verifie(etat_du_mois(a) == "VALIDATED", f"Le mois est {etat_du_mois(a)}.")
    a.verifie(p["verse"] == 0, "Rien ne doit être versé.")
    montre(a, "les versements peuvent être enregistrés")


@scenario("S1 · l'économe verse à tous, contre signature : le paiement est versé", "paie-paiements", "econome", ecrit=True, ordre=12)
def s1_verser(a):
    ouvrir_paiement(a, _suivi["id"])
    montre(a, "les versements peuvent être enregistrés")
    a.toucher("Enregistrer les versements")
    montre(a, "A signé")
    a.capture("versements")
    a.toucher("Tous ont signé")
    a.toucher("Verser à")
    p = arrive(a, _suivi["id"], "PAID", 120)
    a.verifie(p["verse"] == p["total"], f"Versé {p['verse']} sur {p['total']}.")
    n = int(a.base(f"select count(*) from payroll_disbursements where payment_id = '{_suivi['id']}' and cancelled_at is null"))
    a.verifie(n == _suivi["agents"], f"{n} versement(s) pour {_suivi['agents']} agents.")
    a.fermer()
    ouvrir_paiement(a, _suivi["id"])
    montre(a, "Tous les versements sont enregistrés")
    a.capture("paiement-verse")


@scenario("S16 · le tableau de bord suit la décision : 60 % payés, le reste différé", "paie-tableau-de-bord", "direction", ecrit=True, ordre=13)
def s16_tableau(a):
    from scenarios.paie.gestes import livre
    section = livre()["currencies"][0]
    net, progres = section["forecast"]["netInCents"], section["progress"]
    a.verifie(progres["paidInCents"] + progres["deferredInCents"] + progres["unpaidInCents"] == net, json.dumps(progres))
    a.verifie(progres["paidInCents"] == paiement(a, f"id = '{_suivi['id']}'")["verse"], "Payé ≠ versé.")
    a.verifie(progres["unpaidInCents"] == 0, f"Non payé : {progres['unpaidInCents']}.")
    a.aller("/home/paie-tableau-de-bord", mois="2026-09")
    a.charge()
    for montant in (net, progres["paidInCents"], progres["deferredInCents"]):
        montre_montant(a, montant)
    a.capture("tableau-apres-60")
