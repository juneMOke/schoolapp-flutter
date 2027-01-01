"""Trésorerie en écriture. Une seule journée, jouée dans l'ordre : l'ajustement,
les paiements arrivés après la clôture, la clôture disputée, la réouverture,
puis le lendemain et le dimanche. Chaque geste se relit dans la base."""
import json
import re
import threading
import time
import urllib.request
import uuid
from datetime import date

from scenarios import scenario
from scenarios.tresorerie.gestes import (AUJOURDHUI, CDF, CLORE, CLOTURE, CONFIG, TABLEAU, USD, a_la_date, api, argent,
                                         cache, caisse_id, clore_ailleurs, clotures, demander, ecole,
                                         encaisser_ailleurs, jeu, journee, lisse, lit, montre, nombre, ouvrir,
                                         texte_pdf)

HIER = date(2026, 10, 21)
OUI, NON = "Oui, c'est juste", "Non, il y a une différence"


def _toast_passe(a, texte):
    """L'accusé couvre le bas de la page : un appui trop tôt tomberait dessus."""
    a.attendre(lambda: not any(texte in t for t in lit(a)), "la fin de l'accusé", 20)
    a.aucune_erreur()


def _ajuster(a, montant, motif):
    ouvrir(a, CONFIG, "Configuration des caisses")
    a.toucher("Ajuster le montant détenu")
    montre(a, "Montant réellement détenu")
    a.taper(montant, champ=0)
    a.taper(motif, champ=1)


@scenario("ajuster +80 : un mouvement numéroté, le passé intact", "tresorerie-configuration", "promoteur", ecrit=True, ordre=20)
def cf4(a):
    avant, passe = journee(USD)["expectedInCents"], journee(USD, HIER)
    _ajuster(a, "4900", "abc")
    a.toucher("Enregistrer l'ajustement")
    time.sleep(1)
    a.verifie(nombre(a, "cash_adjustments", "true") == 0, "Un motif de trois lettres est passé.")
    a.taper("Recomptage de la caisse", champ=1)
    a.toucher("Enregistrer l'ajustement")
    montre(a, "Montant de Caisse USD ajusté", re.compile(r"ETL-AJ-2627-\d+"))
    a.attendre(lambda: journee(USD)["expectedInCents"] == avant + 8000, "le nouveau montant au serveur")
    a.verifie(nombre(a, "cash_adjustments", "true") == 1, "Un ajustement attendu.")
    a.verifie(nombre(a, "cash_movements", "source = 'ADJUSTMENT' and amount_in_cents = 8000") == 1, "Une ligne attendue.")
    a.verifie(journee(USD, HIER) == passe, "La journée d'hier a changé.")
    montre(a, "4 900,00 $")
    for image in ("15", "18"):
        a.maquette(f"Configuration-{image}", f"Configuration/{image}")
    a.format("poste")


@scenario("ajuster : le montant change pendant la saisie", "tresorerie-configuration", "promoteur", ecrit=True, ordre=21)
def cf5(a):
    _ajuster(a, "5000", "Recomptage du soir")
    encaisser_ailleurs(USD, 10, "tnra-pendant-ajustement")
    a.toucher("Enregistrer l'ajustement")
    montre(a, "Le montant actuel a changé entre-temps : il est passé de 4 900,00 $ à 4 910,00 $")
    a.verifie(nombre(a, "cash_adjustments", "true") == 1, "L'ajustement est passé sur un montant périmé.")
    a.fermer()


@scenario("les paiements arrivés après la clôture : les deux réponses", "tresorerie-cloture", "caissiere", ecrit=True, ordre=22)
def cl10_cl11(a):
    encaisser_ailleurs(USD, 12, "tnra-apres-cloture", jour=HIER, heure="18:30")
    for devise, reponse, titre in ((USD, "Déjà en caisse hier", "Déjà en caisse hier : il n'est pas compté une seconde fois."),
                                   (CDF, "Arrivé aujourd'hui", "Arrivé aujourd'hui : il compte dans la journée.")):
        j = journee(devise)
        a.verifie(j["pendingAfterClosureCount"] == 1, f"{devise} : {j['pendingAfterClosureCount']} question(s).")
        code, refus = api("POST", f"/treasury/days/{AUJOURDHUI}/closures", {
            "id": str(uuid.uuid4()), "registerId": j["register"]["id"], "matches": True,
            "shownExpectedInCents": j["expectedInCents"]})
        a.verifie(code == 409 and "AFTER_CLOSURE_UNCONFIRMED" in json.dumps(refus), f"Clôture sans réponse : {code} {refus}")
        ouvrir(a, CLOTURE, "Journée en cours")
        a.toucher("Voir et confirmer")
        a.charge()
        a.toucher(reponse)
        montre(a, titre)
        a.attendre(lambda: journee(devise)["pendingAfterClosureCount"] == 0, "la réponse au serveur")
        ligne = a.base("select m.id, m.amount_in_cents, c.already_counted, c.id from cash_after_closure_confirmations c "
                       "join cash_movements m on m.id = c.movement_id join cash_registers r on r.id = m.register_id "
                       f"where r.school_id = {ecole()} and r.currency = '{devise}'").split("|")
        compense = nombre(a, "cash_movements", f"nature = 'AFTER_CLOSURE_OFFSET' and undoes_movement_id = '{ligne[0]}' "
                                               f"and direction = 'OUT' and cash_day = '{AUJOURDHUI}'")
        deja = devise == USD
        a.verifie((ligne[2] == "t") == deja and compense == int(deja), f"{devise} : {ligne}, {compense} compensation(s).")
        a.verifie(journee(devise)["expectedInCents"] == j["expectedInCents"] - (int(ligne[1]) if deja else 0), "Le reste ne suit pas.")
        rejeu = api("POST", f"/treasury/movements/{ligne[0]}/after-closure-confirmation", {"id": ligne[3], "alreadyCounted": deja})[0]
        autre = api("POST", f"/treasury/movements/{ligne[0]}/after-closure-confirmation",
                    {"id": str(uuid.uuid4()), "alreadyCounted": not deja})
        a.verifie(rejeu == 200 and autre[0] == 409 and "AFTER_CLOSURE_ALREADY_CONFIRMED" in json.dumps(autre[1]),
                  f"Rejeu {rejeu}, autre réponse {autre}")
        _toast_passe(a, titre)


@scenario("un encaissement arrive pendant la question, puis « Oui »", "tresorerie-cloture", "caissiere", ecrit=True, ordre=23)
def cl7_cl4(a):
    ecarts = nombre(a, "cash_movements", f"source = 'CLOSING_GAP' and cash_day = '{AUJOURDHUI}'")
    demander(a, USD)
    avant = journee(USD)["expectedInCents"]
    encaisser_ailleurs(USD, 15, "tnra-pendant-cloture", heure="13:45")
    a.toucher(OUI)
    a.toucher("Clôturer la caisse", -1)
    montre(a, f"le reste attendu est passé de {argent(avant, USD)} à {argent(avant + 1500, USD)}")
    a.verifie(not clotures(a, USD), "Une clôture est passée sur un reste périmé.")
    a.toucher(OUI)
    a.toucher("Clôturer la caisse", -1)
    montre(a, "Caisse USD clôturée", f"Reste confirmé : {argent(avant + 1500, USD)}")
    c, = clotures(a, USD)
    a.verifie(c["gap_in_cents"] == 0 and c["expected_in_cents"] == avant + 1500 and c["matches"], str(c))
    a.verifie(nombre(a, "cash_movements", f"source = 'CLOSING_GAP' and cash_day = '{AUJOURDHUI}'") == ecarts, "Une ligne d'écart.")
    ouvrir(a, TABLEAU, "1 / 2")


def _encaisser(a, rang, devise):
    """L'encaissement d'un élève, ouvert avec ses retards, un seul frais gardé."""
    eleve = jeu().ident(f"{jeu().connexion(jeu().PROMOTEUR)['ecole']}/eleve/{rang}")
    a.fermer()
    a.format("poste")
    a.aller(f"/finances/facturations/compte/{eleve}")
    a.charge()
    a.aller(f"/finances/facturations/compte/{eleve}/encaisser")
    a.charge()
    montre(a, "Cochez au moins un frais")
    # Le premier reste à payer dans la devise voulue (pas le récapitulatif, à droite).
    lignes = sorted(a.lignes(), key=lambda l: l[1])
    fin = re.compile(r"[\d ]+(,\d\d)? \$" if devise == USD else r"[\d ]+ FC")
    montant = next(l for l in lignes if 300 < l[0] < 1090 and fin.fullmatch(lisse(l[4])))
    a.toucher_point(montant[0] + montant[2] // 2, montant[1] + montant[3] // 2)
    a.charge()


def _confirmer(a):
    a.toucher(a.voit(re.compile(r"^Encaisser( \d.*)?$")), -1)
    montre(a, "Confirmer l'encaissement")
    a.toucher(a.voit(re.compile(r"^Encaisser \d")), -1)


def _encaisse(a):
    """Payé, et la confirmation refermée d'elle-même : la fermer de force dans
    la seconde où elle tient ferait partir la page avec elle."""
    montre(a, "Paiement encaissé")
    a.attendre(lambda: not any("confirmer l'encaissement" in v.casefold() for v in lit(a)), "la confirmation refermée", 20)


@scenario("caisse en dollars close : l'app retient les dollars, prend les francs", "tresorerie-cloture", "caissiere", ecrit=True, ordre=24.5)
def cl20(a):
    envois = r"POST .*/sync/payments"
    deja, avant = len(a.relais.appels(envois)), journee(CDF)["inflowsCount"]
    _encaisser(a, 12, USD)
    _confirmer(a)
    montre(a, "La caisse USD est clôturée pour aujourd'hui")
    a.verifie(len(a.relais.appels(envois)) == deja, "Un encaissement retenu est parti au serveur.")
    a.fermer()
    # Quitter la saisie demande confirmation : la page garde ses frais cochés.
    a.aller("/home")
    a.toucher("Abandonner", -1)
    a.attendre(lambda: a.adresse() == "/home", "l'abandon de l'encaissement")
    _encaisser(a, 13, CDF)
    _confirmer(a)
    _encaisse(a)
    a.attendre(lambda: journee(CDF)["inflowsCount"] == avant + 1, "l'encaissement en francs au serveur", 90)
    # Le mobile money n'entre dans aucune caisse : il passe, caisse close ou non.
    lignes = nombre(a, "cash_movements", "true")
    encaisser_ailleurs(USD, 7, "tnra-mobile", rang=14, method="MOBILE_MONEY", externalReference="MP261022.1400.C1",
                       mobileMoneyOperator="MPESA")
    a.verifie(nombre(a, "cash_movements", "true") == lignes, "Le mobile money est entré dans une caisse.")
    a.fermer()


@scenario("clôture retenue : un encaissement pas encore envoyé", "tresorerie-cloture", "caissiere", ecrit=True, ordre=24.6)
def cl12_envois(a):
    recus = journee(CDF)["inflowsCount"]
    a.relais.repondre(503, r"POST .*/sync/payments", fois=50)
    try:
        _encaisser(a, 15, CDF)
        _confirmer(a)
        _encaisse(a)
        a.fermer()
        ouvrir(a, CLOTURE, "1 mouvement pas encore envoyé au serveur")
        deja = len(a.relais.appels(CLORE))
        a.toucher("Clôturer la caisse")
        time.sleep(1)
        cache(a, "LE POINT DE LA JOURNÉE")
        a.verifie(len(a.relais.appels(CLORE)) == deja, "Une clôture est partie avec un envoi en attente.")
        a.menu(deplie=False)  # comme la maquette : les deux caisses côte à côte
        for image in ("16", "22"):
            a.maquette(f"Cloture-Caisse-{image}", f"Cloture-Caisse/{image}")
        a.format("poste")
        a.menu(deplie=True)
    finally:
        a.relais.retablir()
    # Le réseau revient : l'envoi part, la clôture se débloque.
    a.attendre(lambda: journee(CDF)["inflowsCount"] == recus + 1, "l'encaissement au serveur", 150)
    ouvrir(a, CLOTURE)
    a.attendre(lambda: not any("pas encore envoyé" in t for t in lit(a)), "la clôture débloquée", 60)


@scenario("caisse close : l'ajustement attend demain", "tresorerie-configuration", "promoteur", ecrit=True, ordre=24)
def cf6(a):
    ouvrir(a, CONFIG, "ajustement possible demain")
    code, refus = api("POST", f"/treasury/cash-registers/{caisse_id(USD)}/adjustments", {
        "id": str(uuid.uuid4()), "shownExpectedInCents": journee(USD)["expectedInCents"], "newAmountInCents": 100,
        "reason": "Après clôture"}, "PROMOTEUR")
    a.verifie(code == 409, f"Ajuster une caisse close : {code} {refus}")


@scenario("quelqu'un d'autre a clôturé pendant la question", "tresorerie-cloture", "caissiere", ecrit=True, ordre=25)
def cl8(a):
    demander(a, CDF)
    clore_ailleurs(CDF)
    a.toucher(OUI)
    a.toucher("Clôturer la caisse", -1)
    montre(a, "Caisse déjà clôturée", "Une autre personne l'a clôturée à")
    c = clotures(a, CDF)
    a.verifie(len(c) == 1 and c[0]["closed_by_role"] == "DIRECTOR", f"{len(c)} clôture(s) : {c}")
    a.attendre(lambda: _archives(a) == (1, 0), "l'archive du rapport du jour", 60)
    a.fermer()


def _archives(a):
    """(vivantes, annulées) pour le rapport journalier du jour."""
    ou = f"report_id = 'RJ-{AUJOURDHUI:%Y%m%d}' and cancelled_at is "
    return nombre(a, "cash_report_archives", ou + "null"), nombre(a, "cash_report_archives", ou + "not null")


@scenario("rouvrir avec un motif : l'archive est annulée", "tresorerie-cloture", "promoteur", ecrit=True, ordre=26)
def cl14_cl15(a):
    jeton = a.base(f"select verification_token from cash_report_archives where school_id = {ecole()} "
                   f"and report_id = 'RJ-{AUJOURDHUI:%Y%m%d}'")
    id_ = clotures(a, CDF)[0]["id"]
    ouvrir(a, CLOTURE, "Journée clôturée")
    a.toucher("Rouvrir la journée", 1)
    montre(a, "Rouvrir la journée de Caisse CDF")
    a.taper("Paiement saisi sur la mauvaise caisse", champ=a.champs().index("") if "" in a.champs() else 0)
    a.toucher("Rouvrir la journée", -1)
    montre(a, "Caisse CDF rouverte", "Le rapport du jour redevient provisoire")
    c = next(c for c in clotures(a, CDF, vivantes=False) if c["id"] == id_)
    a.verifie(c["reopened_at"] and c["reopen_reason"] == "Paiement saisi sur la mauvaise caisse", str(c))
    a.attendre(lambda: _archives(a) == (0, 1), "l'archive annulée")
    with urllib.request.urlopen(jeu().API.replace("/api/v1", f"/d/{jeton}"), timeout=30) as r:
        page = lisse(r.read().decode())
    a.verifie(re.search(r"document annulé", page, re.I), "La page du QR ne dit pas « Document annulé ».")
    meme = api("POST", f"/treasury/closures/{id_}/reopening", {"id": c["reopening_id"], "reason": c["reopen_reason"]}, "PROMOTEUR")[0]
    autre = api("POST", f"/treasury/closures/{id_}/reopening", {"id": str(uuid.uuid4()), "reason": "Encore une fois"}, "PROMOTEUR")
    a.verifie(meme == 200 and autre[0] == 409 and "CLOSURE_ALREADY_REOPENED" in json.dumps(autre[1]), f"{meme} {autre}")
    passee = clotures(a, USD, HIER)[0]["id"]
    code, refus = api("POST", f"/treasury/closures/{passee}/reopening", {"id": str(uuid.uuid4()), "reason": "Trop tard"}, "PROMOTEUR")
    a.verifie(code == 422 and "REOPEN_NOT_TODAY" in json.dumps(refus), f"{code} {refus}")


@scenario("« Non », un écart justifié ; réponse perdue, puis rapport définitif", "tresorerie-cloture", "caissiere", ecrit=True, ordre=27)
def cl5_cl9_cl13(a):
    j = journee(CDF)
    reste = j["expectedInCents"]
    demander(a, CDF)
    a.toucher(NON)
    champ = len(a.champs()) - 2
    a.taper(str(reste // 100), champ=champ)
    montre(a, "C'est exactement le reste attendu", "Choisir « Oui »")
    a.taper(str(reste // 100 - 2000), champ=champ)
    montre(a, "il manque 2 000 FC")
    a.taper("abcd", champ=champ + 1)
    deja = len(a.relais.appels(CLORE))
    a.toucher("Clôturer avec cet écart", -1)
    time.sleep(1.5)
    a.verifie(len(a.relais.appels(CLORE)) == deja, "Quatre lettres ont suffi à justifier l'écart.")
    a.taper("Erreur de rendu de monnaie", champ=champ + 1)
    a.relais.perdre_reponse(CLORE)
    lus = len(a.relais.pdf)
    a.toucher("Clôturer avec cet écart", -1)
    a.attendre(lambda: len(clotures(a, CDF)) == 1, "la clôture au serveur")
    time.sleep(2)
    if not any("Caisse CDF clôturée" in t for t in lit(a)):
        a.toucher("Clôturer avec cet écart", -1)  # rejouer : même identifiant
    montre(a, "Caisse CDF clôturée")
    envois = [json.loads(v[2])["id"] for v in a.relais.appels(CLORE)[deja:]]
    a.verifie(len(set(envois)) == 1, f"Le rejeu a changé d'identifiant : {envois}")
    c, = clotures(a, CDF)
    a.verifie(c["gap_in_cents"] == -200_000 and c["justification"] == "Erreur de rendu de monnaie", str(c))
    a.verifie(nombre(a, "cash_movements", f"source = 'CLOSING_GAP' and nature = 'ENTRY' and cash_day = '{AUJOURDHUI}' "
                                          "and amount_in_cents = 200000") == 1, "Une seule ligne d'écart attendue.")
    # La dernière caisse close : le rapport définitif s'ouvre seul.
    a.attendre(lambda: any(f"RJ-{AUJOURDHUI:%Y%m%d}" in p for p, _, _ in a.relais.pdf[lus:]), "le rapport ouvert seul", 120)
    texte = texte_pdf(next(o for p, o, _ in reversed(a.relais.pdf[lus:]) if f"RJ-{AUJOURDHUI:%Y%m%d}" in p))
    a.verifie("chiffres provisoires" not in texte and "Erreur de rendu de monnaie" in texte, "Le rapport n'est pas le définitif.")
    a.attendre(lambda: _archives(a) == (1, 1), "l'archive neuve", 60)
    a.maquette("Cloture-Caisse-13", "Cloture-Caisse/13")
    # Fermé avant de changer de format : `printing` redessine le PDF à chaque
    # largeur, et signale une erreur s'il est fermé pendant ce rendu.
    a.fermer()
    a.format("poste")
    ouvrir(a, CLOTURE, "Journée clôturée")
    montre(a, "avec un écart justifié", "« Erreur de rendu de monnaie »", "Définitif")


@scenario("deux postes ferment chacun une caisse au même moment", "tresorerie-cloture", "promoteur", ecrit=True, ordre=28)
def cl21(a):
    inverse = f"source = 'CLOSING_GAP' and nature = 'CANCELLATION' and cash_day = '{AUJOURDHUI}'"
    deja = nombre(a, "cash_movements", inverse)
    for devise in (USD, CDF):
        code, corps = api("POST", f"/treasury/closures/{clotures(a, devise)[0]['id']}/reopening",
                          {"id": str(uuid.uuid4()), "reason": "Deux postes à la fois"}, "PROMOTEUR")
        a.verifie(code == 200, f"{devise} : {code} {corps}")
    a.verifie(nombre(a, "cash_movements", inverse) == deja + 1,
              "La ligne d'écart inverse manque.")
    reste = journee(USD)["expectedInCents"]
    fils = [threading.Thread(target=clore_ailleurs, args=(d, r)) for d, r in ((USD, "CAISSIERE"), (CDF, "PROMOTEUR"))]
    [f.start() for f in fils]
    [f.join() for f in fils]
    a.attendre(lambda: _archives(a)[0] == 1, "une seule archive vivante", 60)
    ouvrir(a, CLOTURE, "Journée clôturée")
    montre(a, "Définitif", argent(reste, USD))


@scenario("clôture retenue : hors ligne", "tresorerie-cloture", "caissiere", ecrit=True, ordre=29)
def cl12(a):
    api("POST", f"/treasury/closures/{clotures(a, USD)[0]['id']}/reopening",
        {"id": str(uuid.uuid4()), "reason": "Reprise de la journée"}, "PROMOTEUR")
    ouvrir(a, CLOTURE, "Journée en cours")
    deja = len(a.relais.appels(CLORE))
    a.relais.couper()
    try:
        ouvrir(a, CLOTURE, "Clôture impossible hors ligne")
        a.toucher("Clôturer la caisse")
        time.sleep(1)
        cache(a, "LE POINT DE LA JOURNÉE")
        a.verifie(len(a.relais.appels(CLORE)) == deja, "Une clôture est partie hors ligne.")
    finally:
        a.relais.retablir()


@scenario("les signataires, et deux postes en même temps", "tresorerie-configuration", "promoteur", ecrit=True, ordre=30)
def cf7(a):
    ouvrir(a, CONFIG, "Signataires des rapports")
    a.toucher("Modifier les signataires")
    montre(a, "Bloc 1")
    avant = api("GET", "/treasury/report-signatories", role="PROMOTEUR")[1]
    # Rien de désigné : l'écran part des blocs par défaut.
    blocs = avant["signatories"] or avant["defaultSignatories"]
    blocs[0]["caption"] = "VU PAR"
    code, corps = api("PUT", "/treasury/report-signatories",
                      {"expectedUpdatedAt": avant.get("updatedAt"), "signatories": blocs}, "PROMOTEUR")
    a.verifie(code == 200, f"Le second poste n'a pas pu enregistrer : {code} {corps} (reçu {avant})")
    a.taper("Marie JEANNE", champ=1)
    a.toucher("Enregistrer", -1)
    montre(a, "modifi", "Relisez-la avant d'enregistrer")
    a.taper("Marie JEANNE", champ=1)
    a.toucher("Enregistrer", -1)
    montre(a, "Signataires enregistrés.")
    apres = api("GET", "/treasury/report-signatories", role="PROMOTEUR")[1]["signatories"]
    a.verifie(apres[0]["caption"] == "VU PAR" and apres[0]["name"] == "MARIE JEANNE", str(apres[0]))


@scenario("créer la caisse en francs au billetage", "tresorerie-configuration", "usdseul", ecrit=True, ordre=31)
def cf2_cf3(a):
    ouvrir(a, CONFIG, "Nouvelle caisse")
    a.toucher("Nouvelle caisse")
    montre(a, "Combien la caisse détient aujourd'hui")
    a.toucher("Par billetage")
    a.charge()
    champs = len(a.champs())
    a.taper("3", champ=champs - 1)
    total = next(t for t in reversed(lit(a)) if re.fullmatch(r"[\d ]+ FC", t))
    a.toucher("Créer la caisse")
    montre(a, "créée")
    import os
    lu = a.base("select opening_amount_in_cents from cash_registers where currency = 'CDF' and school_id = "
                f"(select school_id from app_user where email = '{os.environ['TNRA_USDSEUL_EMAIL']}')")
    a.verifie(lu and argent(int(lu), CDF) == total, f"En base {lu}, au billetage {total}.")
    # L'accusé paraît avant la liste relue : la carte de la caisse suit.
    a.attendre(lambda: total in lit(a) and "Nouvelle caisse" not in lit(a), "la carte de la caisse en francs")
    code, refus = api("POST", "/treasury/cash-registers", {"currency": "CDF", "openingAmountInCents": 100}, "USDSEUL")
    a.verifie(code == 409, f"Une seconde caisse en francs : {code} {refus}")


@scenario("créer la première caisse, vide", "tresorerie-configuration", "sanscaisse", ecrit=True, ordre=32)
def cf8(a):
    ouvrir(a, CLOTURE, "Aucune caisse")
    a.toucher("Configurer les caisses")
    a.toucher("Créer une caisse")
    montre(a, "Combien la caisse détient aujourd'hui")
    a.taper("0", champ=len(a.champs()) - 1)
    a.toucher("Créer la caisse")
    montre(a, "créée", "Nouvelle", "0,00 $")


@scenario("le lendemain : l'ouverture est le déclaré, et l'envoi tardif", "tresorerie-lendemain", "caissiere", ecrit=True, ordre=40)
def cl6_cl16(a):
    clore_ailleurs(USD, "CAISSIERE")
    declare = {d: clotures(a, d)[0]["declared_in_cents"] for d in (USD, CDF)}
    # Fait hier avant la clôture, sur une tablette hors ligne ; envoyé après.
    encaisser_ailleurs(USD, 18, "tnra-tardif", heure="13:50")
    ligne = a.base(f"select cash_day, after_closure from cash_movements where school_id = {ecole()} "
                   "and amount_in_cents = 1800 order by recorded_at desc limit 1")
    a.verifie(ligne == "2026-10-23|t", f"L'envoi tardif : {ligne}")
    demain = date(2026, 10, 23)
    a_la_date(a, demain, "08:30")
    ouvrir(a, CLOTURE, "Vendredi 23 octobre")
    for d in (USD, CDF):
        a.verifie(journee(d, demain)["openingInCents"] == declare[d], f"Ouverture {d} différente du déclaré.")
        montre(a, argent(declare[d], d))
    montre(a, "1 paiement arrivé après la clôture d'hier à confirmer")


@scenario("le dimanche se lit, il ne se clôture pas", "tresorerie-lendemain", "caissiere", ecrit=True, ordre=41)
def cl19(a):
    a_la_date(a, date(2026, 10, 25), "10:00")
    a.verifie(api("GET", "/treasury/overview")[1]["closableToday"] is False, "closableToday devrait être faux.")
    ouvrir(a, CLOTURE, "Le dimanche ne se clôture pas")
    a.toucher("Clôturer la caisse")
    time.sleep(1)
    cache(a, "LE POINT DE LA JOURNÉE")
