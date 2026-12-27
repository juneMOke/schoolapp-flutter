"""Trésorerie en lecture : Tableau de bord (TB), Clôture (CL), Configuration
(CF1) et droits (DR). L'attendu vient de l'API ou de la base, jamais de l'app."""
import io
import re
import time
import zipfile
from datetime import date

from scenarios import scenario
from scenarios.tresorerie.gestes import (AUJOURDHUI, CDF, CLOTURE, CONFIG, TABLEAU, USD, api, argent, cache, carte,
                                         ecole, journee, lisse, lit, montre, ouvrir, texte_pdf)

QUESTION = "Combien avons-nous en caisse ?"


@scenario("les tuiles disent la base", "tresorerie-tableau", "caissiere")
def tb1(a):
    ouvrir(a, TABLEAU, QUESTION)
    vue = api("GET", "/treasury/overview")[1]
    for r in vue["registers"]:
        devise = r["register"]["currency"]
        # Le registre, sans passer par le serveur : ouverture + entrées - sorties.
        solde = int(a.base(
            "select r.opening_amount_in_cents + coalesce(sum(case m.direction when 'IN' then 1 else -1 end * m.amount_in_cents), 0) "
            f"from cash_registers r left join cash_movements m on m.register_id = r.id where r.school_id = {ecole()} "
            f"and r.currency = '{devise}' group by r.id"))
        a.verifie(solde == r["balanceInCents"], f"{devise} : base {solde}, serveur {r['balanceInCents']}.")
        montre(a, argent(solde, devise))
    montre(a, "0 / 2", "Rapports provisoires", "journée passée non clôturée")


@scenario("les provisoires : tuile, pastille et liste disent le même nombre", "tresorerie-tableau", "caissiere")
def tb2(a):
    n, page = 0, 0
    while True:
        lot = api("GET", f"/treasury/reports?kind=DAILY&page={page}&size=20")[1]
        n += sum(r["status"] == "PROVISIONAL" and r["from"] < str(AUJOURDHUI) for r in lot["content"])
        page += 1
        if page * 20 >= lot["totalElements"]:
            break
    vue = api("GET", "/treasury/overview")[1]
    a.verifie(n == vue["unclosedPastDays"] == 1, f"Liste {n}, serveur {vue['unclosedPastDays']}, attendu 1.")
    ouvrir(a, TABLEAU, QUESTION)
    y = next(l[1] for l in a.lignes() if l[4] == "Rapports de caisse")
    a.verifie(any(l[4] == str(n) and abs(l[1] - y) < 12 for l in a.lignes()), "La pastille de l'onglet manque.")
    a.toucher("Rapports provisoires")
    montre(a, "STATUT", "1–8 sur 45 rapports")
    a.verifie("onglet=rapports" in a.adresse(), a.adresse())


@scenario("les cinq périodes et leur affichage", "tresorerie-tableau", "caissiere")
def tb3(a):
    for nom, valeur, grain in (("Aujourd'hui", "TODAY", "heure par heure"), ("Cette semaine", "WEEK", "jour par jour"),
                               ("Ce mois", "MONTH", "semaine par semaine"), ("Cette année", "YEAR", "mois par mois")):
        ouvrir(a, TABLEAU, QUESTION)
        a.toucher(nom)
        a.charge()
        montre(a, f"affichage {grain}")
        for r in api("GET", f"/treasury/evolution?period={valeur}")[1]["series"]:
            devise = r["register"]["currency"]
            s = r["synthesis"]
            montre(a, argent(s["openingInCents"], devise), argent(s["inflowsInCents"], devise),
                   argent(s["outflowsInCents"], devise))


@scenario("la période libre : jour par jour jusqu'à 15 jours de caisse", "tresorerie-tableau", "caissiere")
def tb4(a):
    for du, au, grain in ((date(2026, 10, 5), date(2026, 10, 21), "jour par jour"),
                          (date(2026, 10, 3), date(2026, 10, 21), "semaine par semaine")):
        ouvrir(a, TABLEAU, QUESTION, evolution="custom", **{"evolution-du": str(du), "evolution-au": str(au)})
        n = len([j for j in _jours(du, au)])
        montre(a, f"{n} jours de caisse", f"affichage {grain}")


@scenario("la période libre refuse une fin avant le début", "tresorerie-tableau", "caissiere")
def tb4_invalide(a):
    deja = len(a.relais.appels(r"/treasury/evolution\?.*period=CUSTOM"))
    ouvrir(a, TABLEAU, "La fin est avant le début.", evolution="custom",
           **{"evolution-du": "2026-10-20", "evolution-au": "2026-10-10"})
    a.verifie(len(a.relais.appels(r"/treasury/evolution\?.*period=CUSTOM")) == deja, "La période fausse est partie au serveur.")


def _point(a, etiquette, attendu):
    """Touche la courbe au-dessus d'une étiquette de l'axe ; `attendu` : le
    rapport qui s'ouvre, ou rien pour une tranche à venir."""
    deja = len(a.relais.appels(r"/treasury/reports/[^/]+/file"))
    x, y, w, _, _ = next(l for l in a.lignes() if l[4] == etiquette)
    a.toucher_point(x + w // 2, y - 60)
    time.sleep(1)
    if "Ouvrir le rapport" in lit(a):
        a.toucher("Ouvrir le rapport")
    vus = lambda: a.relais.appels(r"/treasury/reports/[^/]+/file")[deja:]  # noqa: E731
    if attendu:
        a.attendre(vus, f"le rapport {attendu}", 40)
        a.verifie(attendu in vus()[0][1], f"{etiquette} ouvre {vus()[0][1]}, attendu {attendu}.")
        a.charge()
    else:
        time.sleep(2)
        a.verifie(not vus(), f"La tranche à venir {etiquette} a ouvert {vus()}.")
    a.fermer()


@scenario("un point de la courbe ouvre son rapport, une tranche à venir rien", "tresorerie-tableau", "caissiere")
def tb5(a):
    ouvrir(a, TABLEAU, QUESTION)
    montre(a, "semaine par semaine")
    # Le mois commence un jeudi : S1 ouvre la semaine entière, commencée en septembre.
    _point(a, "S1", "RH-20260928-1003")
    _point(a, "S2", "RH-20261005-1010")
    _point(a, "S5", None)
    ouvrir(a, TABLEAU, QUESTION, evolution="year")
    montre(a, "mois par mois")
    a.verifie(any(re.fullmatch(r"sept\.?", t) for t in lit(a)), f"Pas d'étiquette de septembre : {lit(a)[-30:]}")
    _point(a, next(t for t in a.textes() if re.fullmatch(r"sept\.?", lisse(t))), "RM-20260901-0930")


def _jours(du, au):
    from scenarios.tresorerie.gestes import jeu
    return jeu().journees(du, au)


@scenario("les listes de rapports, page 2 et rapport d'une période", "tresorerie-rapports", "caissiere")
def tb6(a):
    for nom, valeur in (("Journaliers", "DAILY"), ("Hebdomadaires", "WEEKLY"), ("Mensuels", "MONTHLY"), ("Annuels", "YEARLY")):
        ouvrir(a, TABLEAU, None, onglet="rapports")
        a.toucher(nom)
        a.charge()
        lot = api("GET", f"/treasury/reports?kind={valeur}&page=0&size=8")[1]
        montre(a, *[r["id"] for r in lot["content"][:3]])
    ouvrir(a, TABLEAU, None, onglet="rapports", **{"rapports-page": 2})
    montre(a, "9–16 sur 45 rapports")
    deuxieme = api("GET", "/treasury/reports?kind=DAILY&page=1&size=8")[1]["content"]
    montre(a, deuxieme[0]["id"], deuxieme[-1]["id"])


def _telecharge(a, rapport, format_):
    return api("GET", f"/treasury/reports/{rapport}/file?format={format_}")[1]


@scenario("un rapport provisoire et un définitif portent les chiffres de l'écran", "tresorerie-rapports", "caissiere")
def tb7(a):
    for jour, provisoire in ((date(2026, 10, 22), True), (date(2026, 10, 21), False)):
        rapport = f"RJ-{jour:%Y%m%d}"
        ouvrir(a, TABLEAU, None, onglet="rapports")
        montre(a, rapport)
        deja = len(a.relais.pdf)
        y = next(l[1] for l in a.lignes() if rapport in l[4])
        pdf = min((l for l in a.lignes() if l[4] == "PDF" and l[1] > 300), key=lambda l: abs(l[1] - y))
        a.toucher_point(pdf[0] + pdf[2] // 2, pdf[1] - 12)
        a.attendre(lambda: len(a.relais.pdf) > deja, "le PDF", 90)
        if provisoire:
            montre(a, "Rapport provisoire")
        texte = texte_pdf(a.relais.pdf[-1][1])
        a.verifie(("chiffres provisoires" in texte) == provisoire, f"Mention provisoire de {rapport} : {provisoire} attendu.")
        for devise in (USD, CDF):
            j = journee(devise, jour)
            for cle in ("openingInCents", "expectedInCents"):
                nu = argent(j[cle], devise).removesuffix(" $").removesuffix(" FC").removesuffix(",00")
                a.verifie(nu in texte, f"{rapport} : {nu} ({devise}, {cle}) absent du PDF.")
        classeur = zipfile.ZipFile(io.BytesIO(_telecharge(a, rapport, "xlsx")))
        a.verifie("xl/workbook.xml" in classeur.namelist(), "La feuille Excel n'en est pas une.")
        a.toucher("Excel", -1)
        a.charge()
        a.attendre(lambda: any(lisse(t) == "Enregistrer la feuille" for t in a.textes()), "l'aperçu Excel", 60)
        a.fermer()


@scenario("les tuiles et leurs chemins", "tresorerie-tableau", "caissiere")
def tb8(a):
    ouvrir(a, TABLEAU, QUESTION)
    a.toucher("Journée du 22/10/2026")
    a.attendre(lambda: a.adresse().startswith(CLOTURE), "la Clôture")
    ouvrir(a, TABLEAU, QUESTION)
    a.toucher("Caisse CDF")
    a.attendre(lambda: a.adresse().startswith(CLOTURE), "la Clôture")
    a.charge()
    # Depuis la Clôture, l'onglet des rapports s'ouvre et reste ouvert.
    a.toucher("Rapports provisoires")
    montre(a, "1–8 sur 45 rapports")
    a.attendre(lambda: "onglet=rapports" in a.adresse(), "l'onglet dans l'adresse")
    a.toucher("Mensuels")
    a.charge()
    montre(a, "RM-2026")


@scenario("l'adresse rouvre l'onglet, la période et la page", "tresorerie-tableau", "caissiere")
def tb9(a):
    ouvrir(a, TABLEAU, QUESTION)
    a.toucher("Cette semaine")
    a.charge()
    garde = a.adresse()
    a.verifie("evolution=" in garde, garde)
    a.aller("/home")
    a.aller(garde)
    a.charge()
    montre(a, "jour par jour")
    a.toucher("Rapports de caisse")
    a.toucher("Hebdomadaires")
    a.charge()
    garde = a.adresse()
    a.aller("/home")
    a.aller(garde)
    a.charge()
    montre(a, "RH-")


@scenario("une école sans caisse", "tresorerie-vide", "sanscaisse")
def tb10_vide(a):
    for page in (TABLEAU, CLOTURE, CONFIG):
        ouvrir(a, page, "Aucune caisse")
    montre(a, "Créer une caisse")


@scenario("une école à une seule caisse", "tresorerie-vide", "usdseul")
def tb10_une(a):
    ouvrir(a, TABLEAU, QUESTION)
    montre(a, "500,00 $", "0 / 1")
    cache(a, "FC", "Caisse CDF")
    ouvrir(a, CLOTURE, "Clôture de caisse")
    cache(a, "Caisse CDF")


@scenario("hors ligne : la dernière photo du serveur, puis le retour du réseau", "tresorerie-reseau", "caissiere")
def tb11(a):
    ouvrir(a, TABLEAU, QUESTION)
    montre(a, "4 820,00 $")
    ouvrir(a, CLOTURE, "Journée en cours")
    ouvrir(a, CONFIG, "Configuration des caisses")
    a.charge()
    a.relais.couper()
    try:
        ouvrir(a, TABLEAU, "Hors ligne")
        montre(a, "4 820,00 $", "3 450 000 FC", "Chiffres du serveur, relevés à")
        deja = len(a.relais.appels(r"/treasury/reports/"))
        a.toucher("Rapports de caisse")
        montre(a, "ils attendent le réseau")
        a.verifie(len(a.relais.appels(r"/treasury/reports/")) == deja, "Un rapport a été demandé hors ligne.")
        ouvrir(a, CLOTURE, "Hors ligne")
        montre(a, "Clôture impossible hors ligne")
        a.verifie(not a.relais.appels(CLORE_), "Une clôture est partie hors ligne.")
        ouvrir(a, CLOTURE, "Pas de connexion", jour="2026-10-14")
        ouvrir(a, CONFIG, "4 820,00 $")
    finally:
        a.relais.retablir()
    ouvrir(a, TABLEAU, QUESTION)
    a.attendre(lambda: not any("Hors ligne · chiffres" in t for t in lit(a)), "le retour en direct", 90)


CLORE_ = r"POST .*/treasury/days/[^/]+/closures"


@scenario("403 et 500 : le bon message, la bonne action", "tresorerie-reseau", "caissiere")
def tb12(a):
    for page, chemin in ((TABLEAU, "/treasury/overview"), (CLOTURE, r"/treasury/days/"), (CONFIG, r"/treasury/cash-registers$")):
        for code, titre, action in ((403, "Accès refusé", "Contacter l'administrateur"),
                                    (500, "Le serveur n'a pas répondu", "Réessayer")):
            a.relais.repondre(code, chemin, fois=4)
            ouvrir(a, page, titre)
            montre(a, action)
            if code == 403:
                cache(a, "Réessayer")
            a.relais.retablir()
        a.toucher("Réessayer")
        a.charge()
        a.attendre(lambda: "Le serveur n'a pas répondu" not in lit(a), "la page relue")


# ── Clôture ──
@scenario("la journée du 22, caisse par caisse", "tresorerie-cloture", "caissiere")
def cl1(a):
    ouvrir(a, CLOTURE, "Journée en cours")
    for devise in (USD, CDF):
        j, vus = journee(devise), " | ".join(carte(a, devise))
        for cle in ("openingInCents", "inflowsInCents", "outflowsInCents", "expectedInCents"):
            a.verifie(argent(j[cle], devise) in vus, f"{devise} {cle} : {argent(j[cle], devise)} absent de {vus[:400]}")
        for sens, code in (("inflowsCount", "IN"), ("outflowsCount", "OUT")):
            n = int(a.base("select count(*) from cash_movements m join cash_registers r on r.id = m.register_id "
                           f"where r.school_id = {ecole()} and r.currency = '{devise}' and m.cash_day = '{AUJOURDHUI}' "
                           f"and m.direction = '{code}'"))
            a.verifie(n == j[sens], f"{devise} {sens} : base {n}, serveur {j[sens]}")
            titre = "ENTRÉES" if code == "IN" else "SORTIES"
            a.verifie(f"{titre} | {n} |" in vus, f"« {titre} {n} » absent ({devise}) de {vus[:400]}")


def _deplier(a, n=0):
    a.toucher("Voir le détail", n)
    a.charge()


@scenario("le détail : recherche par élève et par reçu, boutique comprise", "tresorerie-cloture", "caissiere")
def cl2(a):
    lignes = api("GET", f"/treasury/days/{AUJOURDHUI}/movements?registerId={journee(USD)['register']['id']}")[1]
    lignes = [m for m in (lignes["items"] if isinstance(lignes, dict) else lignes) if m["direction"] == "IN"]
    vente = next(m for m in lignes if m["source"] == "SHOP")
    ouvrir(a, CLOTURE, "Journée en cours")
    _deplier(a)
    montre(a, "N° REÇU", "ÉLÈVE")
    a.taper("mpiana", champ=0)
    montre(a, "MPIANA")
    a.attendre(lambda: not any("KALALA" in t for t in lit(a)), "le tri par élève")
    a.taper(vente["reference"], champ=0)
    montre(a, vente["reference"])
    a.taper("zzzz", champ=0)
    montre(a, "Aucun résultat pour « zzzz »")


@scenario("un reçu annulé dit son motif et ce que l'argent est devenu", "tresorerie-cloture", "caissiere")
def cl3(a):
    ouvrir(a, CLOTURE, "Journée en cours")
    _deplier(a)
    montre(a, "Reçu annulé — Paiement remboursé au parent", "argent rendu (voir la sortie « Annulation »)")
    # Le 19, annulé le lendemain sans argent rendu : aucune sortie à montrer.
    ouvrir(a, CLOTURE, "Journée clôturée", jour="2026-10-19")
    _deplier(a)
    montre(a, "Reçu annulé — Saisi deux fois la veille", "argent non rendu")
    cache(a, "voir la sortie « Annulation »")


@scenario("les jours passés : clôturé, oublié, bornes et dimanche sauté", "tresorerie-cloture", "caissiere")
def cl17(a):
    ouvrir(a, CLOTURE, "Journée clôturée", jour="2026-10-21")
    montre(a, "Clôturée à", "4 933,00 $", "3 326 269 FC")
    cache(a, "Clôturer la caisse", "Rouvrir la journée")
    ouvrir(a, CLOTURE, "Journée non clôturée", jour="2026-10-15")
    montre(a, "Pas de clôture rétroactive", "3 545 042 FC", "5 414,00 $")
    cache(a, "Clôturer la caisse")
    ouvrir(a, CLOTURE, "Lundi 19 octobre", jour="2026-10-19")
    a.toucher_point(*_fleche(a, -1))
    montre(a, "Samedi 17 octobre")  # le dimanche 18 est sauté
    ouvrir(a, CLOTURE, "Mardi 1", jour="2026-09-01")
    a.toucher_point(*_fleche(a, -1))
    time.sleep(1.5)
    montre(a, "Mardi 1")  # rien avant la mise en service


def _fleche(a, sens):
    """‹ ou › autour de la date affichée dans la barre de navigation."""
    # Les tuiles du bandeau, en arrivant, poussent la barre vers le bas.
    montre(a, "Rapports provisoires")
    a._photo_stable()
    date_ = next(l for l in a.lignes() if re.match(r"(Lundi|Mardi|Mercredi|Jeudi|Vendredi|Samedi) \d", l[4]) and 90 < l[1] < 640)
    boutons = [l for l in a.lignes() if abs(l[1] + l[3] / 2 - date_[1] - date_[3] / 2) < 26 and len(l[4]) == 1 and ord(l[4]) > 0xE000]
    cote = [b for b in boutons if (b[0] - date_[0]) * sens > 0]
    a.verifie(cote, f"Pas de flèche ({sens}).")
    b = min(cote, key=lambda b: abs(b[0] - date_[0]))
    return b[0] + b[2] // 2, b[1] + b[3] // 2


@scenario("la semaine et le mois, puis le jour touché et le retour", "tresorerie-cloture", "caissiere")
def cl18(a):
    ouvrir(a, CLOTURE, "Semaine du", vue="semaine")
    montre(a, "5 369,00 $", "921,00 $", "1 470,00 $", "3 643 260 FC", "1 286 770 FC", "1 480 030 FC", "Jour par jour")
    a.toucher("Mercredi 21 oct")
    a.attendre(lambda: "jour=2026-10-21" in a.adresse(), "la journée du 21")
    montre(a, "Journée clôturée")
    ouvrir(a, CLOTURE, "Jour par jour", vue="mois")
    montre(a, "2 954,00 $", "8 190,00 $", "6 324,00 $", "870 684 FC", "8 248 320 FC", "5 669 004 FC")


# ── Configuration et droits ──
@scenario("les cartes, la note et les signataires", "tresorerie-configuration", "promoteur")
def cf1(a):
    ouvrir(a, CONFIG, "Configuration des caisses")
    montre(a, "4 820,00 $", "3 450 000 FC", "Mise en service", "Bon à savoir.", "Signataires des rapports",
           "Ajuster le montant détenu", "Modifier les signataires", "3 067,00 $", "885 843 FC")


@scenario("le promoteur : tout est offert", "tresorerie-droits", "promoteur")
def dr1_promoteur(a):
    ouvrir(a, CLOTURE, "Clôturer la caisse")
    ouvrir(a, CONFIG, "Ajuster le montant détenu")


@scenario("la caissière clôture et ne configure pas", "tresorerie-droits", "caissiere")
def dr1_caissiere(a):
    ouvrir(a, CLOTURE, "Clôturer la caisse")
    ouvrir(a, CONFIG, "Consultation seule : seul le promoteur crée")
    cache(a, "Ajuster le montant détenu", "Modifier les signataires", "Nouvelle caisse")
    code, _ = api("POST", f"/treasury/cash-registers/{journee(USD)['register']['id']}/adjustments", {
        "id": "00000000-0000-4000-8000-000000000001", "shownExpectedInCents": 1, "newAmountInCents": 2, "reason": "interdit"})
    a.verifie(code == 403, f"La caissière a pu ajuster : {code}.")


@scenario("le préfet consulte seulement, sans nom sur les salaires", "tresorerie-droits", "prefet")
def dr1_prefet(a):
    ouvrir(a, CLOTURE, "Consultation seule : la clôture est faite")
    cache(a, "Clôturer la caisse")
    ligne = a.base(f"select id from cash_movements where school_id = {ecole()} and after_closure limit 1")
    cloture = a.base(f"select id from cash_closures where school_id = {ecole()} order by cash_day desc limit 1")
    id_ = "00000000-0000-4000-8000-000000000002"
    for geste, chemin, corps in (
            ("clôturer", f"days/{AUJOURDHUI}/closures", {"id": id_, "registerId": journee(USD)["register"]["id"],
                                                         "matches": True, "shownExpectedInCents": 482_000}),
            ("répondre", f"movements/{ligne}/after-closure-confirmation", {"id": id_, "alreadyCounted": True}),
            ("rouvrir", f"closures/{cloture}/reopening", {"id": id_, "reason": "Interdit"}),
            ("créer", "cash-registers", {"currency": "USD", "openingAmountInCents": 0})):
        code, _ = api("POST", f"/treasury/{chemin}", corps, role="PREFET")
        a.verifie(code == 403, f"Le préfet a pu {geste} : {code}.")
    ouvrir(a, CLOTURE, "Journée clôturée", jour="2026-10-05")
    a.toucher("Voir le détail", 1)
    a.charge()
    montre(a, "Salaire")
    a.ne_voit_pas(r"kasongo banza|mwamba ilunga")
    texte = texte_pdf(_pdf("RJ-20261005", "PREFET"))
    a.verifie("Paie des agents" in texte, "Le rapport du 5 octobre ne cite pas les salaires.")
    a.verifie(not re.search(r"kasongo banza|mwamba ilunga", texte, re.I), "Un nom d'agent figure dans le rapport.")


def _pdf(rapport, role):
    code, corps = api("GET", f"/treasury/reports/{rapport}/file?format=pdf", role=role)
    assert code == 200, f"{rapport} : {code}"
    return corps


@scenario("l'enseignant ne voit pas la trésorerie", "tresorerie-droits", "enseignant")
def dr1_enseignant(a):
    a.format("poste")
    a.aller("/home")
    a.voit("Accueil")
    a.ne_voit_pas(r"^trésorerie$")
    a.aller(TABLEAU)
    a.charge()
    cache(a, "4 820,00 $", QUESTION)
    code, _ = api("GET", "/treasury/overview", role="ENSEIGNANT")
    a.verifie(code == 403, f"/overview pour l'enseignant : {code}.")


@scenario("la caisse d'une autre école n'existe pas", "tresorerie-droits", "temoin")
def dr3(a):
    ouvrir(a, TABLEAU, QUESTION)
    cache(a, "4 820,00 $", "3 450 000 FC")
    ailleurs = journee(USD)["register"]["id"]
    code, _ = api("GET", f"/treasury/cash-registers/{ailleurs}/adjustments", role="TEMOIN")
    a.verifie(code == 404, f"Les ajustements d'une autre école : {code}, attendu 404.")
