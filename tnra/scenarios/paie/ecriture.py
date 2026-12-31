"""RH · Paie v2 en écriture : un paiement de bout en bout, joué dans l'ordre dans la vraie application."""
import json
import time

from scenarios import scenario
from scenarios.paie.gestes import (CAISSE, PAIEMENTS, arrive, brouillon_ailleurs, caisse, etat_du_mois, livre, montre, montre_montant,
                                   ouvrir_paiement, paiement, toucher_lisse)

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
    a.verifie(caisse() == CAISSE - p["verse"], f"La caisse tient {caisse()} au lieu de {CAISSE - p['verse']}.")
    a.fermer()
    ouvrir_paiement(a, _suivi["id"])
    montre(a, "Tous les versements sont enregistrés")
    a.capture("paiement-verse")


@scenario("S16 · le tableau de bord suit la décision : 60 % payés, le reste différé", "paie-tableau-de-bord", "direction", ecrit=True, ordre=13)
def s16_tableau(a):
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


def _dernier(a, sauf):
    exclus = ", ".join(f"'{i}'" for i in sauf) or "''"
    return paiement(a, f"id::text not in ({exclus})")


@scenario("S2 · 2e tranche par l'assistant : 50 % de ce qui reste, soit 20 % du salaire", "paie-paiements", "econome", ecrit=True, ordre=20)
def s2_deuxieme_tranche(a):
    reste = livre()["currencies"][0]["progress"]
    reste = reste["deferredInCents"] + reste["unpaidInCents"]
    a.aller(PAIEMENTS, assistant="salaires", mois="2026-09")
    montre(a, "Nouveau paiement de salaires", "Mois de salaire")
    a.capture("assistant-periode")
    a.toucher("Calcul", -1)
    montre(a, "Net calculé pour septembre 2026")
    a.capture("assistant-calcul")
    a.toucher("Montants à verser", -1)
    montre(a, "Part à verser")
    toucher_lisse(a, "50 %")
    a.capture("assistant-montants")
    a.toucher("Espèces & envoi", -1)
    montre(a, "Comment ce paiement est-il approuvé ?")
    a.toucher("Demander la validation")
    a.capture("assistant-envoi")
    a.toucher("Soumettre à la direction")
    a.attendre(lambda: (_dernier(a, [_suivi["id"]]) or {}).get("status") == "SUBMITTED", "le 2e paiement au serveur", 60)
    p = _dernier(a, [_suivi["id"]])
    a.verifie(abs(p["total"] - reste // 2) <= _suivi["agents"], f"{p['total']} au lieu d'environ {reste // 2}.")
    _suivi["deux"] = p["id"]


@scenario("S4 · la direction refuse avec un motif, l'économe corrige et soumet à nouveau", "paie-paiements", "direction", ecrit=True, ordre=21)
def s4_refuser(a):
    ouvrir_paiement(a, _suivi["deux"])
    a.toucher("Refuser")
    montre(a, "Refuser le paiement")
    a.taper("Trésorerie insuffisante cette semaine", champ=0)
    a.capture("refus")
    a.toucher("Refuser", -1)
    arrive(a, _suivi["deux"], "REJECTED")
    a.verifie(etat_du_mois(a) == "VALIDATED", "Le calcul de septembre doit rester verrouillé.")


@scenario("S4 · corriger le refusé : il redevient brouillon, garde son numéro et repart", "paie-paiements", "econome", ecrit=True, ordre=22)
def s4_corriger(a):
    avant = paiement(a, f"id = '{_suivi['deux']}'")["reference"]
    ouvrir_paiement(a, _suivi["deux"])
    montre(a, "Refusé par la direction", "Trésorerie insuffisante cette semaine")
    a.capture("paiement-refuse")
    a.toucher("Corriger")
    arrive(a, _suivi["deux"], "DRAFT")
    ouvrir_paiement(a, _suivi["deux"])
    a.toucher("Soumettre")
    p = arrive(a, _suivi["deux"], "SUBMITTED")
    a.verifie(p["reference"] == avant, f"{p['reference']} au lieu de {avant}.")


@scenario("S7 · la direction valide la 2e tranche depuis Dépenses ▸ Validations", "depenses-validations", "direction", ecrit=True, ordre=23)
def s7_valider_depuis_depenses(a):
    a.aller("/home/depenses-validations")
    a.charge()
    montre(a, "Paiements de salaires à valider", "PAI-202610-02")
    a.capture("depenses-validations")
    a.toucher("Ouvrir le paiement")
    montre(a, "Retour aux paiements", "Accueil")  # le menu reste autour
    a.aller("/home/depenses-validations")
    a.charge()
    montre(a, "PAI-202610-02")
    a.toucher("Valider")
    arrive(a, _suivi["deux"], "APPROVED")


@scenario("S14 · hors ligne : la moitié des agents payés, l'envoi part au retour du réseau, puis clôture du reste", "paie-paiements", "econome", ecrit=True, ordre=24)
def s14_hors_ligne(a):
    ident = _suivi["deux"]
    ouvrir_paiement(a, ident)
    montre(a, "les versements peuvent être enregistrés")
    a.relais.couper()
    a.toucher("Enregistrer les versements")
    montre(a, "Tous ont signé")
    montants = sorted(l for l in a.lignes() if l[0] > 900 and l[4].rstrip().endswith("$") and l[1] > 330)[:]
    for _, y, _, h, _ in sorted(montants, key=lambda l: l[1])[:2]:
        a.toucher_point(397, y + h // 2)
    a.capture("versements-deux-agents")
    a.toucher("Verser à 2 agents")
    time.sleep(3)
    a.verifie(paiement(a, f"id = '{ident}'")["verse"] == 0, "Le serveur ne doit encore rien savoir.")
    a.relais.retablir()
    a.attendre(lambda: paiement(a, f"id = '{ident}'")["verse"] > 0, "les versements au serveur", 120)
    time.sleep(3)
    n = int(a.base(f"select count(*) from payroll_disbursements where payment_id = '{ident}' and cancelled_at is null"))
    a.verifie(n == 2, f"{n} versement(s) au lieu de 2.")
    a.fermer()
    ouvrir_paiement(a, ident)
    a.toucher("Clôturer")
    montre(a, "Clôturer le paiement")
    a.taper("Caisse vide, on finira la semaine prochaine", champ=0)
    a.toucher("Clôturer", -1)
    arrive(a, ident, "CLOSED")


@scenario("S9 · déclarer avec l'accord du promoteur, agents déjà payés : versé, à vérifier", "paie-paiements", "econome", ecrit=True, ordre=30)
def s9_declarer(a):
    avant = [_suivi["id"], _suivi["deux"]]
    _suivi["caisse"] = caisse()
    a.aller(PAIEMENTS, assistant="salaires", mois="2026-09")
    montre(a, "Nouveau paiement de salaires", "Mois de salaire")
    a.toucher("Calcul", -1)
    montre(a, "Net calculé pour septembre 2026")
    a.toucher("Montants à verser", -1)
    montre(a, "Part à verser")
    toucher_lisse(a, "50 %")
    a.toucher("Espèces & envoi", -1)
    montre(a, "Comment ce paiement est-il approuvé ?")
    a.toucher("Déclarer avec l'accord du promoteur")
    montre(a, "Comment l'accord a-t-il été donné ?")
    a.toucher("Par WhatsApp")
    a.toucher("Oui, déjà payés")
    a.toucher("Tous ont signé")
    a.capture("assistant-declaration")
    a.toucher("Déclarer le paiement versé")
    a.attendre(lambda: (_dernier(a, avant) or {}).get("status") == "PAID", "la déclaration au serveur", 90)
    p = _dernier(a, avant)
    a.verifie(p["circuit"] == "DECLARATION" and p["review"] == "TO_REVIEW" and p["verse"] == p["total"], json.dumps(p))
    a.verifie(caisse() == _suivi["caisse"] - p["verse"], f"La caisse tient {caisse()} après {p['verse']} versés.")
    _suivi["trois"] = p["id"]


@scenario("S10 · la direction signale la déclaration", "paie-paiements", "direction", ecrit=True, ordre=31)
def s10_signaler(a):
    ouvrir_paiement(a, _suivi["trois"])
    montre(a, "à vérifier par la direction")
    a.capture("declaration-a-verifier")
    a.toucher("Signaler")
    montre(a, "Signaler le paiement")
    a.toucher("Montant différent de l'accord")
    a.toucher("Signaler", -1)
    a.attendre(lambda: paiement(a, f"id = '{_suivi['trois']}'")["review"] == "FLAGGED", "le signalement au serveur", 60)


@scenario("S10 · l'économe annule la déclaration signalée : versements défaits, mois toujours verrouillé", "paie-paiements", "econome", ecrit=True, ordre=32)
def s10_annuler(a):
    ouvrir_paiement(a, _suivi["trois"])
    montre(a, "Déclaration signalée par la direction")
    a.toucher("Annuler la déclaration")
    montre(a, "versements retirés des fiches de paie")
    a.capture("annuler-declaration")
    a.toucher("Annuler la déclaration", -1)
    p = arrive(a, _suivi["trois"], "CANCELLED")
    a.verifie(p["verse"] == 0, f"Encore {p['verse']} versés.")
    a.verifie(caisse() == _suivi["caisse"], f"La caisse tient {caisse()} au lieu de {_suivi['caisse']}.")
    a.verifie(etat_du_mois(a) == "VALIDATED", "Le mois doit rester verrouillé.")


@scenario("M1 · l'économe crée un arriéré à la main pour un agent : il attend la direction", "paie-arrieres", "econome", ecrit=True, ordre=40)
def m1_creer_arriere(a):
    a.aller(PAIEMENTS, assistant="arriere-manuel")
    montre(a, "À qui l'école doit-elle cet arriéré ?")
    a.toucher("NSIMBA LUZOLO", -1)
    a.toucher("Nature & montant", -1)
    montre(a, "Nature de l'arriéré")
    a.toucher("Rappel / régularisation")
    champ = len(a.champs()) - 2  # montant, puis motif : les derniers, au-dessus de la page
    a.taper("45", champ=champ)
    montre(a, "45,00 $")
    a.taper("Prime de rentrée oubliée", champ=champ + 1)
    a.capture("arriere-nature")
    a.toucher("Approbation", -1)
    montre(a, "Comment cet arriéré est-il approuvé ?")
    a.toucher("Demander la validation")
    a.capture("arriere-envoi")
    a.toucher("Soumettre l'arriéré")
    a.attendre(lambda: a.base("select count(*) from payroll_manual_arrears where status = 'SUBMITTED'") == "1", "l'arriéré au serveur", 60)
    montre(a, "Arriérés créés à la main", "Accueil")
    a.capture("arriere-soumis")


@scenario("M2 · la direction approuve l'arriéré : il est dû", "paie-arrieres", "direction", ecrit=True, ordre=41)
def m2_approuver_arriere(a):
    a.aller("/home/paie-arrieres")
    a.charge()
    montre(a, "Arriérés créés à la main", "Régularisation")
    a.toucher("Régularisation", -1)
    montre(a, "Prime de rentrée oubliée")
    a.capture("arriere-fenetre")
    a.toucher("Approuver", -1)
    a.toucher("Approuver l'arriéré", -1)
    a.attendre(lambda: a.base("select count(*) from payroll_manual_arrears where status = 'APPROVED'") == "1", "l'approbation au serveur", 60)


@scenario("S11 · payer les arriérés d'un agent : septembre et l'arriéré créé à la main, un seul paiement", "paie-paiements", "econome", ecrit=True, ordre=42)
def s11_payer_arrieres(a):
    avant = [_suivi["id"], _suivi["deux"], _suivi["trois"]]
    tenu = caisse()
    a.aller(PAIEMENTS, assistant="arrieres")
    montre(a, "Nouveau paiement d'arriérés", "Dette salariale")
    a.capture("arrieres-agents")
    # Tous cochés d'office : 1 284 $ passent le plafond de 1 000 $, la déclaration se bloque.
    a.toucher("Espèces & envoi", -1)
    a.toucher("Déclarer avec l'accord du promoteur")
    a.toucher("Donné de vive voix")
    a.toucher("Déclarer le paiement", -1)
    time.sleep(3)
    a.verifie(_dernier(a, avant) is None, "Une déclaration au-dessus du plafond est partie.")
    a.capture("arrieres-plafond")
    a.aller(PAIEMENTS)
    a.fermer()
    agent = a.base("select id from staff_members where upper(last_name) = 'NSIMBA' limit 1")
    a.aller(PAIEMENTS, assistant="arrieres", agent=agent)
    montre(a, "Nouveau paiement d'arriérés", "141,00 $")
    a.toucher("Espèces & envoi", -1)
    montre(a, "Comment ce paiement est-il approuvé ?")
    a.toucher("Déclarer avec l'accord du promoteur")
    a.toucher("Donné de vive voix")
    a.toucher("Oui, déjà payés")
    a.toucher("Tous ont signé")
    a.capture("arrieres-envoi")
    a.toucher("Déclarer le paiement versé")
    a.attendre(lambda: (_dernier(a, avant) or {}).get("status") == "PAID", "le paiement d'arriérés au serveur", 90)
    p = _dernier(a, avant)
    _suivi["quatre"] = p["id"]
    a.verifie(caisse() == tenu - p["verse"], f"La caisse tient {caisse()} après {p['verse']}.")
    sources = a.base("select string_agg(distinct i.source, ',' order by i.source) from payroll_payment_items i "
                     f"where i.payment_id = '{p['id']}'")
    a.verifie(sources == "MANUAL,PAYROLL", f"Sources : {sources}.")


@scenario("S10 · la direction déclare conforme", "paie-paiements", "direction", ecrit=True, ordre=43)
def s10_conforme(a):
    ouvrir_paiement(a, _suivi["quatre"])
    montre(a, "à vérifier par la direction")
    a.toucher("Conforme")
    a.attendre(lambda: paiement(a, f"id = '{_suivi['quatre']}'")["review"] == "CONFORM", "la vérification au serveur", 60)


@scenario("Lecture · les écrans après le circuit, à trois formats", "paie-tableau-de-bord", "econome", ecrit=True, ordre=50)
def lecture_apres(a):
    for nom, page, *suite in (("tableau", "tableau-de-bord"), ("paiements", "paiements"), ("dossiers", "dossiers"),
                              ("arrieres", "arrieres"), ("avances", "avances"), ("configuration", "configuration")):
        for forme in ("poste", "tablette", "telephone"):
            a.format(forme)
            a.aller(f"/home/paie-{page}")
            a.charge()
            a.aucune_erreur()
            a.capture(f"fin-{nom}-{forme}")
    a.format("poste")
