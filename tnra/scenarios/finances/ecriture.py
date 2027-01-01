"""Finances en écriture, tablette et serveur : encaisser, annuler, corriger, le réseau qui lâche, la caisse close et le
barème qui change. Chaque scénario a son élève ; tous partent de la même base, dans l'ordre."""
import json
import re
import time
import uuid

from scenarios import scenario
from scenarios.finances.gestes import (AUJOURDHUI, CORRECTION, FRAIS, GUICHET, TDB, VERSEMENT, annuel, api, attendre_versement, bilan, compte, crayon, demander,
                                       ecole, encaisser, jeu, lisse, lit, montre, nomme, ouvrir, reste, salle, table, texte_pdf, toucher, valider,
                                       versements, vu)

JOSUE, KANKU, KALALA = "Banza Kasongo Josué", "Kabongo Kanku Michel", "Kabongo Kalala Serge"
PATRICK, SARAH, NATHALIE = "Kasenda Kalala Patrick", "Kasenda Nsimba Sarah", "Kayembe Nsimba Nathalie"
EMMANUEL, MICHEL, LUKUSA = "Kalonji Wembo Emmanuel", "Kayembe Wembo Michel", "Lukusa Kalala Patrick"
ERIC, GRACE, ESTHER = "Kapinga Bakonga Éric", "Ilunga Ntumba Grâce", "Kabongo Bakonga Esther"


def _un_de_plus(a, avant, devise, montant):
    """La caisse du serveur a pris ce montant, sur un reçu de plus."""
    voulu = (avant[devise][0] + montant, avant[devise][1] + 1)
    a.attendre(lambda: bilan()[devise] == voulu, f"la caisse {devise} à {voulu} (vue : {bilan()[devise]})", 30)


def _fermer(a):
    """L'aperçu du ticket s'ouvre seul après l'encaissement."""
    time.sleep(1.5)
    a.fermer()


def _quitter(a):
    """La croix du bandeau : un dessin sans texte, à gauche de l'élève."""
    x, y, w, h, _ = next(l for l in a.lignes() if lisse(l[4]).startswith("Encaisser un paiement"))
    a.toucher_point(x - 90, y + 24)


# ── Encaisser ──
@scenario("régler les retards en dollars : caisse, compte et reçu au serveur", "finances-encaisser", "caisse", ecrit=True, ordre=10)
def en1(a):
    avant = bilan()
    compte(a, JOSUE)     # le chemin du guichet : sur une tablette neuve, le compte attend la première descente
    encaisser(a, JOSUE)
    valider(a, "120 $")
    v, = attendre_versement(a, JOSUE)
    a.verifie((v["percu"], v["impute"], v["annule"]) == ("USD:12000", "USD:12000", "f"), str(v))
    a.verifie(reste(a, JOSUE, "USD") == 16_000, "Le reste au serveur n'est pas 160 $.")
    _un_de_plus(a, avant, "USD", 120)
    a.verifie(a.base(f"select count(distinct student_charge_id) from payment_allocations where payment_id = '{v['id']}'") == "2",
              "La scolarité échue et les fournitures : deux créances attendues.")
    montre(a, re.compile(r"GO-RC-2627-\d{6}"))
    time.sleep(1.5)     # l'aperçu du ticket s'ouvre seul
    a.maquette("encaissement-21", "Encaissement/21", souris=(3, 3))
    ticket = " ".join(lit(a))
    a.verifie("Frais de scolarité" in ticket and "Minerval" not in ticket, "Le ticket ne nomme pas le frais comme l'école.")
    a.format("poste")
    a.fermer()
    compte(a, JOSUE)
    montre(a, "160 $", "Toutes les échéances passées sont réglées.")


@scenario("le ticket et le reçu portent le matricule de l'année, seul", "finances-encaisser", "caisse", ecrit=True, ordre=10.5)
def en1b(a):
    nom, numero, classique = annuel()
    compte(a, nom)
    montre(a, numero)
    encaisser(a, nom, cocher=None)
    toucher(a, "Frais de scolarité")
    a.taper("5", champ=0)
    valider(a, "5 $")
    v, = attendre_versement(a, nom)
    montre(a, re.compile(r"GO-RC-2627-\d{6}"))
    montre(a, numero)     # l'aperçu du ticket s'ouvre seul
    ticket = " ".join(lit(a))
    a.verifie("Matricule" in ticket and classique not in ticket, f"Le ticket porte encore {classique}.")
    _fermer(a)
    recu = a.attendre(lambda: a.base(f"select coalesce(receipt_id::text, '') from payments where id = '{v['id']}'"), "le reçu scellé", 60)
    code, pdf = api("GET", f"/editique/documents/{recu}")
    a.verifie(code == 200, f"Le reçu scellé ne se relit pas : {code}")
    a.verifie(numero in texte_pdf(pdf) and classique not in texte_pdf(pdf), f"Le reçu scellé ne porte pas {numero} seul.")


@scenario("un frais en dollars payé en francs : arrondi à 500, au taux du jour", "finances-encaisser", "caisse", ecrit=True, ordre=11)
def en2(a):
    avant = bilan()
    encaisser(a, PATRICK, cocher=None)
    toucher(a, "Fournitures scolaires")
    toucher(a, "FC · Francs")
    # Il reste 20 $ : 57 000 FC tout rond ; en taper 10, soit 28 500 FC.
    montre(a, "57 000 FC")
    a.taper("10", champ=0)
    valider(a, "28 500 FC")
    v, = attendre_versement(a, PATRICK)
    a.verifie((v["percu"], v["impute"]) == ("CDF:2850000", "USD:1000"), str(v))
    _un_de_plus(a, avant, "CDF", 28_500)
    _fermer(a)


@scenario("un frais en francs payé en dollars : dollar supérieur, monnaie rendue en francs", "finances-encaisser", "caisse", ecrit=True, ordre=12)
def en3(a):
    """76 000 FC à 2 850 : 26,67 $, donc 27 $ reçus, 76 950 FC ; 950 FC de trop, 1 000 FC rendus (500 le plus proche)."""
    avant = bilan()
    encaisser(a, KANKU, cocher=None)
    toucher(a, "Frais d'inscription")
    toucher(a, "$ · Dollars")
    montre(a, "À rendre au parent", "1 000 FC")
    valider(a, "27 $")
    v, = attendre_versement(a, KANKU)
    a.verifie((v["percu"], v["impute"]) == ("USD:2700", "CDF:7600000"), str(v))
    rendu = a.base(f"select change_given_currency || ':' || change_given_in_cents from payments where id = '{v['id']}'")
    a.verifie(rendu == "CDF:100000", f"La monnaie rendue n'est pas au serveur : {rendu}")
    _un_de_plus(a, avant, "USD", 27)
    a.verifie(reste(a, KANKU, "CDF") == 0, "L'inscription n'est pas soldée.")
    _fermer(a)


@scenario("un acompte se répartit sur les tranches, la plus ancienne d'abord", "finances-encaisser", "caisse", ecrit=True, ordre=13)
def en4(a):
    encaisser(a, SARAH, cocher=None)
    toucher(a, "Frais de scolarité")
    a.taper("100", champ=0)
    valider(a, "100 $")
    v, = attendre_versement(a, SARAH)
    tranches = a.base("select string_agg(al.amount_in_cents::text, ',' order by c.installment_rank) from payment_allocations al join student_charges c "
                      f"on c.id = al.student_charge_id where al.payment_id = '{v['id']}'")
    a.verifie(tranches == "8000,2000", f"Tranches : {tranches}")
    _fermer(a)


@scenario("un nouveau payeur part avec le versement", "finances-encaisser", "caisse", ecrit=True, ordre=14)
def en5(a):
    encaisser(a, NATHALIE)
    toucher(a, "Aucun payeur · facultatif")
    toucher(a, "Nouveau payeur")
    montre(a, "Choisir ce payeur")
    n = len(a.champs())
    for rang, texte in enumerate(("Mwamba", "Kalala", "Rachel", "812345678")):
        a.taper(texte, champ=n - 4 + rang)
    toucher(a, "Choisir ce payeur")
    valider(a)
    v, = attendre_versement(a, NATHALIE)
    a.verifie(v["payeur"].upper() == "MWAMBA", f"Payeur au serveur : {v}")
    _fermer(a)


@scenario("abandonner n'encaisse rien", "finances-encaisser", "caisse", ecrit=True, ordre=15)
def en6(a):
    encaisser(a, EMMANUEL)
    _quitter(a)
    montre(a, "Abandonner cet encaissement ?", "Rien n'a été encaissé.")
    toucher(a, "Continuer l'encaissement")
    montre(a, "Que paie le parent ?")
    _quitter(a)
    toucher(a, "Abandonner", -1, exact=True)
    montre(a, "Où en est")
    a.verifie(not versements(a, EMMANUEL) and a.session()["attente"] == 0, "Un versement est parti, ou attend.")


# ── Réseau ──
@scenario("encaisser sans réseau : le versement attend, puis part une seule fois", "finances-reseau", "caisse", ecrit=True, ordre=16)
def re1(a):
    avant = bilan()
    encaisser(a, MICHEL)
    a.relais.couper()
    try:
        valider(a, "80 $")
        _fermer(a)
        a.verifie(a.session()["attente"] >= 1, "Rien n'attend de partir.")
        a.verifie(not versements(a, MICHEL), "Le versement est passé, réseau coupé.")
        compte(a, MICHEL)
        montre(a, "160 $")
    finally:
        a.relais.retablir()
    ouvrir(a, GUICHET, "Encaisser un parent")
    attendre_versement(a, MICHEL)
    a.attendre(lambda: a.session()["attente"] == 0, "la file vide", 60)
    a.verifie(len(versements(a, MICHEL)) == 1, "Le versement est en double.")
    _un_de_plus(a, avant, "USD", 80)


@scenario("la réponse perdue ne fait pas deux reçus", "finances-reseau", "caisse", ecrit=True, ordre=17)
def re2(a):
    avant = bilan()
    encaisser(a, LUKUSA, cocher=None)
    toucher(a, "Frais d'inscription")
    rang = a.relais.rang()
    a.relais.perdre_reponse(VERSEMENT)
    valider(a)
    _fermer(a)
    a.attendre(lambda: len(a.relais.passages(VERSEMENT, rang)) >= 2, "le rejeu du versement", 90)
    a.attendre(lambda: a.session()["attente"] == 0, "la file vide", 60)
    a.verifie(len(versements(a, LUKUSA)) == 1, "Deux versements au serveur.")
    _un_de_plus(a, avant, "CDF", 85_000)
    compte(a, LUKUSA)
    a.verifie(a.base(f"select count(*) from payments where student_id = '{nomme(LUKUSA)['id']}' and paid_at::date = '2026-09-05'") == "1", "Doublon.")


@scenario("deux postes encaissent le même frais : rien n'est perdu, l'école est prévenue", "finances-reseau", "caisse", ecrit=True, ordre=18)
def re3(a):
    j, qui = jeu(), None
    encaisser(a, ERIC, cocher=None)
    toucher(a, "Frais d'inscription")
    montre(a, "56 000 FC")
    qui = j.ecole("GO")
    c = j.comptes(qui, qui["annee"], [nomme(ERIC)])[nomme(ERIC)["id"]]
    for creance in c.creances:
        paye = int(a.base(f"select amount_paid_in_cents from student_charges where id = '{creance['id']}'"))
        creance["reste"] -= paye
    # Le serveur ne rapproche que des versements à moins de trente minutes : l'autre poste encaisse à l'heure du dernier reçu.
    heure = a.base(f"select to_char(max(paid_at) at time zone 'Africa/Kinshasa', 'HH24:MI') from payments where school_id = {ecole()}")
    j.verser(qui, qui["annee"], c, "tnra/autre-poste", j.a(AUJOURDHUI, heure), [("CDF", 5_600_000, "CDF", 1, 0)], c.imputer("CDF", 5_600_000))
    # La tablette n'en sait encore rien : elle encaisse aussi. L'argent est réel, les deux reçus existent.
    valider(a, "56 000 FC")
    _fermer(a)
    a.attendre(lambda: len(versements(a, ERIC, "2026-09-05 16:40")) == 2, "les deux versements au serveur", 60)
    croises = a.base(f"select count(*) from payments p join payments q on q.possible_duplicate_of = p.id and p.possible_duplicate_of = q.id "
                     f"where p.student_id = '{nomme(ERIC)['id']}'")
    a.verifie(croises == "2", "Les deux versements ne sont pas signalés comme doublons.")
    montre(a, "Trop-perçu à arbitrer", "56 000 FC reçus en trop", delai=60)
    a.verifie(not any("overpaid" in t for t in a.textes()), "Phrase du serveur à l'écran.")
    toucher(a, "Traité", exact=True)
    a.attendre(lambda: not vu(a, "Trop-perçu à arbitrer"), "l'alerte traitée", 10)


# ── Annuler, corriger ──
def _fiche(a, nom, **question):
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", recherche=" ".join(nom.split()[:2]), **question)
    toucher(a, " ".join(nom.split()[:2]))
    montre(a, "Détail du paiement", "Répartition par frais")


@scenario("annuler un versement : motif et argent rendu obligatoires, compte recrédité", "finances-corriger", "direction", ecrit=True, ordre=20)
def an1(a):
    nom, avant = "Ngoy Wembo Merveille", bilan()
    du = reste(a, nom, "CDF")
    _fiche(a, nom)
    toucher(a, "Annuler le versement")
    montre(a, "Pourquoi annuler ce versement ?", "L'argent est-il rendu au parent ?")
    toucher(a, "Erreur de montant")
    toucher(a, "Oui, l'argent est rendu")
    toucher(a, "Annuler le versement", -1)
    a.attendre(lambda: a.base(f"select cancellation_reason_code || '|' || cancellation_cash_moved from payments where student_id = "
                              f"'{nomme(nom)['id']}'") == "WRONG_AMOUNT|true", "l'annulation au serveur", 60)
    a.attendre(lambda: reste(a, nom, "CDF") == du + 8_500_000, "le compte recrédité au serveur", 20)
    a.attendre(lambda: bilan()["CDF"] == (avant["CDF"][0] - 85_000, avant["CDF"][1] - 1), "la caisse sans ce reçu", 20)
    time.sleep(1.5)
    a.fermer()
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", statut="annules")
    montre(a, "NGOY WEMBO", "3 reçus")
    compte(a, nom)
    montre(a, "Annulé")


@scenario("« Autre » exige une précision", "finances-corriger", "direction", ecrit=True, ordre=21)
def an2(a):
    nom = "Mbala Mwamba Divine"
    _fiche(a, nom)
    toucher(a, "Annuler le versement")
    toucher(a, "Autre", exact=True)
    toucher(a, "Non, rien n'est rendu")
    toucher(a, "Annuler le versement", -1)
    time.sleep(1)
    a.verifie(a.base(f"select count(*) from payments where student_id = '{nomme(nom)['id']}' and cancelled_at is not null") == "0",
              "Annulé sans préciser le motif.")
    a.taper("Le parent a payé pour un autre enfant", champ=len(a.champs()) - 1)
    toucher(a, "Annuler le versement", -1)
    a.attendre(lambda: a.base("select cancellation_reason_code || '|' || cancellation_reason || '|' || cancellation_cash_moved from payments where "
                              f"student_id = '{nomme(nom)['id']}'") == "OTHER|Le parent a payé pour un autre enfant|false", "l'annulation au serveur", 60)
    time.sleep(1.5)
    a.fermer()


@scenario("corriger : l'ancien reçu n'est annulé qu'avec le nouveau", "finances-corriger", "direction", ecrit=True, ordre=22)
def co1(a):
    nom = "Tshala Mwamba Divine"
    _fiche(a, nom)
    toucher(a, "Corriger", exact=True)
    montre(a, "Qu'est-ce qui est faux ?")
    toucher(a, "Erreur de montant")
    toucher(a, "Annuler et ressaisir")
    montre(a, "Versement d'origine · sera annulé", "Que paie le parent ?")
    a.verifie(a.base(f"select count(*) from payments where student_id = '{nomme(nom)['id']}' and cancelled_at is not null") == "0",
              "L'origine est annulée avant la confirmation.")
    a.taper("42000", champ=0)
    montre(a, "42 000 FC")
    toucher(a, "Annuler et remplacer", -1)
    montre(a, "Remplacer par 42 000 FC ?")
    toucher(a, "Annuler et remplacer", -1)
    montre(a, "Versement corrigé", delai=60)
    a.attendre(lambda: a.base("select string_agg(t.amount_in_cents || ':' || (p.cancelled_at is not null), ',' order by t.amount_in_cents) from payments p "
                              f"join payment_tenders t on t.payment_id = p.id where p.student_id = '{nomme(nom)['id']}'")
               in ("2400000:true,4200000:false", "2400000.000000000000:true,4200000.000000000000:false"), "l'ancien annulé et le nouveau écrit", 60)
    _fermer(a)


# ── Barème ──
def _bareme(a, niveau="P4"):
    niv, cycle, _ = salle(niveau)
    ouvrir(a, FRAIS, "Échéancier de l'année", cycle=cycle, classe=niv)


@scenario("un frais neuf facture aussitôt les élèves déjà inscrits", "finances-bareme", "direction", ecrit=True, ordre=30)
def ba1(a):
    _bareme(a, "P1")
    toucher(a, "Nouveau frais")
    montre(a, "Pour quels niveaux ?")
    n = len(a.champs())
    a.taper("Frais d'examen", champ=0)
    a.taper("30", champ=1)
    a.taper("30", champ=n - 1)
    toucher(a, "Créer le frais")
    montre(a, "Chaque échéance doit avoir une date.")
    a.verifie(a.base("select count(*) from fee_items where name = 'Frais d''examen'") == "0", "Un frais sans date est passé.")
    # Le 15 septembre, dans la fenêtre du champ.
    toucher(a, "jj/mm/aaaa", -1)
    montre(a, "Sélectionner une date")
    a.taper("15/09/2026", champ=len(a.champs()) - 1)
    toucher(a, "OK", exact=True)
    montre(a, "15/09/2026")
    toucher(a, "Créer le frais")
    montre(a, "« Frais d'examen » est créé.", delai=60)
    niveau = salle("P1")[0]
    inscrits = a.base(f"select count(distinct student_id) from student_charges where school_level_id = '{niveau}' and fee_code = 'TUITION'")
    a.verifie(int(inscrits) > 0, "Personne en 1ère primaire.")
    factures = a.base("select count(distinct c.student_id) || ':' || min(c.expected_amount_in_cents) || ':' || max(c.expected_amount_in_cents) from "
                      f"student_charges c join fee_items f on f.id = c.fee_item_id where f.name = 'Frais d''examen' and c.school_level_id = '{niveau}'")
    a.verifie(factures == f"{inscrits}:3000:3000", f"Facturés : {factures}, pour {inscrits} inscrits.")
    # Et la tablette le voit au compte d'un élève de la classe.
    a.attendre(lambda: compte(a, JOSUE) or vu(a, "Frais d'examen"), "le frais neuf au compte de l'élève", 60)


@scenario("baisser une tranche : le trop-payé avance sur la suivante", "finances-bareme", "direction", ecrit=True, ordre=31)
def ba2(a):
    """Scolarité de 2ème primaire : 80 $ par tranche, 60 $ ensuite. Serge a payé 300 $ en tout."""
    payes = _payes_du_niveau(a, "P2")
    _bareme(a, "P2")
    crayon(a, "Frais de scolarité")
    a.taper("180", champ=1)
    toucher(a, "Répartir à parts égales")
    montre(a, "Échéances = total (180 $)")
    toucher(a, "Enregistrer", -1)
    montre(a, "« Frais de scolarité » est enregistré.", delai=60)
    a.verifie(a.base("select count(distinct expected_amount_in_cents), min(expected_amount_in_cents) from student_charges c join school_levels l on "
                     f"l.id = c.school_level_id where c.fee_code = 'TUITION' and l.id = '{salle('P2')[0]}'") == "1|6000", "Les tranches ne sont pas à 60 $.")
    a.verifie(_payes_du_niveau(a, "P2") == payes, "De l'argent s'est perdu dans la modification.")
    a.verifie(a.base("select count(*) from student_charges where amount_paid_in_cents > expected_amount_in_cents and "
                     f"school_level_id = '{salle('P2')[0]}'") == "0", "Une créance est trop payée.")
    autres = a.base("select count(*) from student_charges c where c.fee_code = 'TUITION' and expected_amount_in_cents = 8000 and "
                    f"c.school_level_id = '{salle('P1')[0]}'")
    a.verifie(autres == "120", f"La 1ère primaire a bougé : {autres} tranches à 80 $.")


def _payes_du_niveau(a, niveau):
    """Payé plus remboursements dus : rien ne se perd."""
    n = salle(niveau)[0]
    return a.base("select (select sum(amount_paid_in_cents) from student_charges where currency = 'USD' and school_level_id = "
                  f"'{n}') + coalesce((select sum(r.amount_in_cents) from refund_dues r join enrollments e on e.student_id = r.student_id "
                  f"where e.school_level_id = '{n}' and r.currency = 'USD'), 0)")


@scenario("la somme des tranches doit égaler le total, et le serveur garde l'ancien barème", "finances-bareme", "direction", ecrit=True, ordre=32)
def ba3(a):
    _bareme(a)
    crayon(a, "Frais de scolarité")
    a.taper("100", champ=2)
    toucher(a, "Enregistrer", -1)
    montre(a, "La somme des échéances (260 $) doit égaler le total (240 $).")
    a.verifie(a.base(f"select count(*) from student_charges where fee_code = 'TUITION' and school_level_id = '{salle('P4')[0]}' and "
                     "expected_amount_in_cents <> 8000") == "0", "Le barème a bougé.")
    a.fermer()


@scenario("supprimer un frais facturé retire ce qui n'est pas payé", "finances-bareme", "direction", ecrit=True, ordre=33)
def ba4(a):
    niveau = salle("M3")[0]
    _bareme(a, "M3")
    crayon(a, "Activités parascolaires")
    toucher(a, "Supprimer ce frais")
    montre(a, "Supprimer « Activités parascolaires » de 3ème maternelle ?")
    toucher(a, "Supprimer", -1, exact=True)
    montre(a, "est retiré de 3ème maternelle", delai=60)
    vivantes = a.base("select count(*) from student_charges where fee_code = 'ACTIVITY' and amount_paid_in_cents < expected_amount_in_cents and "
                      f"school_level_id = '{niveau}'")
    a.verifie(vivantes == "0", f"{vivantes} tranche(s) non payées restent facturées.")
    _bareme(a, "M3")
    # « Comparer les classes », plus bas, le montre encore pour les deux autres classes : on lit la tuile de la classe.
    montre(a, "3 frais · 5 échéances")


# ── Caisse close ──
@scenario("la caisse close retient tout nouvel encaissement", "finances-encaisser", "caisse", ecrit=True, ordre=40)
def cc1(a):
    jour = api("GET", f"/treasury/days/{AUJOURDHUI}")[1]
    r = next(x for x in jour["registers"] if x["register"]["currency"] == "USD")
    code, corps = api("POST", f"/treasury/days/{AUJOURDHUI}/closures", {
        "id": str(uuid.uuid4()), "registerId": r["register"]["id"], "matches": True, "shownExpectedInCents": r["expectedInCents"]})
    a.verifie(code in (200, 201), f"Clôture : {code} {corps}")
    combien = a.base(f"select count(*) from payments where school_id = {ecole()}")
    # La clôture descend avec la synchronisation, toutes les cinq minutes : se reconnecter la demande aussitôt.
    rang = a.relais.rang()
    a.deconnexion()
    a.connexion("caisse")
    a.attendre(lambda: any(p[2] == 200 for p in a.relais.passages(r"GET .*/sync/treasury/closures", rang)), "la descente de la clôture", 60)
    time.sleep(2)
    encaisser(a, GRACE)
    demander(a)
    time.sleep(2)
    if vu(a, "Confirmer l'encaissement"):
        toucher(a, next(t for t in reversed(a.textes()) if lisse(t).startswith("Encaisser")), -1)
    montre(a, re.compile("clôturée|close", re.I))
    a.verifie(a.base(f"select count(*) from payments where school_id = {ecole()}") == combien, "Un versement est passé, caisse close.")
    a.fermer()
    _quitter(a)  # une saisie en cours retient l'app : sans cela, le scénario suivant ne peut pas se déconnecter
    toucher(a, "Abandonner", -1, exact=True)
    montre(a, "Où en est")
