"""Finances en lecture : les chiffres du serveur sont ceux de l'écran, les filtres tiennent dans l'adresse, chacun
ne voit que ce que son rôle permet, et rien ne déborde."""
import re
import time

from scenarios import scenario
from scenarios.finances.gestes import (FRAIS, GUICHET, JOURNAL, STATS, TDB, annuel, api, cache, compte, crayon, lit, montre, nomme,
                                       ouvrir, salle, texte_pdf, toucher, vu)

PARTOUT = [(360, 740), (740, 360), (600, 960), (800, 1280), (960, 600), (1280, 800), (1440, 900), (1920, 1080)]


# ── Tableau de bord ──
@scenario("les caisses, le mobile money et les annulations de l'année", "finances-tableau", "direction", ordre=10)
def tb1(a):
    ouvrir(a, TDB, "Argent encaissé")
    montre(a, "31 588 $", "227 reçus en espèces", "42 374 500 FC", "192 reçus en espèces", "8 317 $", "110 paiements confirmés",
           "1 $ = 2 850 FC", "7 reçus annulés sur la période", "2 reçus annulés sans motif", "depuis l'ouverture de la caisse, le 3 août 2026")
    cache(a, "Invisible")


@scenario("chaque période change les chiffres et l'adresse", "finances-tableau", "direction", ordre=11)
def tb2(a):
    ouvrir(a, TDB, "Argent encaissé")
    for bouton, cle, textes in (("Aujourd'hui", "aujourdhui", ("4 016 $", "29 reçus en espèces", "7 762 500 FC", "samedi dernier")),
                                ("Ce mois", "mois", ("9 837 $", "68 reçus en espèces", "17 357 000 FC", "61 reçus en espèces"))):
        toucher(a, bouton, exact=True)
        a.charge()
        montre(a, *textes)
        a.verifie(f"periode={cle}" in a.adresse(), f"L'adresse ne dit pas la période : {a.adresse()}")
    toucher(a, "Année scolaire", exact=True)
    montre(a, "31 588 $")


@scenario("les chiffres de l'écran sont ceux du serveur, période par période", "finances-tableau", "comptable", ordre=12)
def tb3(a):
    for periode, cle in (("semaine", "week"), ("mois", "month"), ("aujourdhui", "day")):
        vue = api("GET", f"/finance-stats/fees/v2/dashboard?period={cle}")[1]
        ouvrir(a, TDB, "Argent encaissé", periode=periode)
        for t in vue["tills"]:
            devise = "$" if t["currency"] == "USD" else "FC"
            montre(a, f"{t['amountInCents'] // 100:,} {devise}".replace(",", " "))
        for bloc in vue["byFeeItem"]:
            montre(a, *(f["name"] for f in bloc["items"][:4]))


@scenario("de « À traiter » au journal, déjà filtré", "finances-tableau", "direction", ordre=13)
def tb4(a):
    ouvrir(a, TDB, "2 reçus annulés sans motif")
    toucher(a, "Voir", exact=True)
    a.attendre(lambda: "statut=sans-motif" in a.adresse(), "le journal filtré sur « Sans motif »")
    montre(a, "KAYEMBE BAKONGA", "MBUYI KALALA")
    cache(a, "MUJINGA NSIMBA")


# ── Journal ──
@scenario("le journal du jour, cherché et filtré", "finances-journal", "direction", ordre=14)
def jo1(a):
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui")
    montre(a, "NGOY WEMBO", "85 000 FC", "KALONJI NTUMBA", "converti")
    toucher(a, "Annulés", exact=True)
    montre(a, "KALONJI WEMBO", "MUJINGA NSIMBA")
    a.verifie("statut=annules" in a.adresse(), a.adresse())
    cache(a, "NGOY WEMBO")
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", recherche="lukusa nsimba")
    montre(a, "LUKUSA NSIMBA", "1 reçu")
    cache(a, "NGOY WEMBO")
    niveau = salle("CTEB8")[2]
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", classe=niveau)
    montre(a, "KASENDA NTUMBA")
    cache(a, "NGOY WEMBO")
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", recherche="zzz")
    montre(a, "Aucun reçu ne correspond à ces filtres sur la période.")


@scenario("le journal se tourne page par page, sans trou ni doublon", "finances-journal", "comptable", ordre=15)
def jo2(a):
    """Les pages du serveur, mises bout à bout, refont la liste ; l'écran montre la même plage."""
    vus, page = [], 0
    while True:
        r = api("GET", f"/finance-stats/fees/v2/payments?period=month&page={page}&size=20")[1]
        lignes = r["content"]
        vus += [l["tenderId"] for l in lignes]
        page += 1
        if len(lignes) < 20:
            break
    a.verifie(len(vus) == len(set(vus)), "Une ligne revient deux fois d'une page à l'autre.")
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="mois")
    montre(a, re.compile(rf"^1–\d+ sur {len(vus)} reçus"))


@scenario("les exports PDF et Excel suivent les filtres", "finances-journal", "direction", ordre=16)
def jo3(a):
    for bouton, fin in (("PDF", "payments.pdf"), ("Excel", "payments.xlsx")):
        ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", statut="annules")
        depuis = a.relais.rang()
        toucher(a, bouton, exact=True)
        parti = a.attendre(lambda: a.relais.passages(re.escape(fin), depuis), f"l'export {bouton}", 60)[0]
        a.verifie(parti[2] == 200 and "period=day" in parti[1] and "CANCELLED" in parti[1], f"Export {bouton} : {parti[:3]}")
        time.sleep(1.5)
        a.aucune_erreur()
    a.fermer()


@scenario("la fiche d'un reçu dit la conversion, la monnaie et les tranches", "finances-journal", "direction", ordre=17)
def jo4(a):
    # 220 $ versés : 25 $ convertis pour l'inscription en francs, 195 $ pour les frais en dollars. Une ligne chacun.
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", recherche="kalonji ntumba")
    montre(a, "25 $", "195 $", "converti")
    toucher(a, "KALONJI NTUMBA")
    montre(a, "Détail du paiement", "frais en francs · 1 $ = 2 850 FC", "Rendu de monnaie", "1 500 FC", "Frais d'inscription", "Encaissé par", "Moke")
    a.fermer()
    ouvrir(a, TDB, "Rechercher", onglet="journal", periode="aujourdhui", statut="annules")
    toucher(a, "KALONJI WEMBO")
    montre(a, "Versement annulé le", "16:50", "Mauvaise rubrique", "Ilunga")
    cache(a, "Une erreur sur ce versement ?")
    a.fermer()


# ── Guichet ──
@scenario("chercher un élève : cycle, classe, nom sans accents", "finances-guichet", "caisse", ordre=20)
def gu1(a):
    niveau, primaire, _ = salle("P1")
    ouvrir(a, GUICHET, "Encaisser un parent", cycle=primaire, classe=niveau)
    montre(a, "40 élèves", "BANZA KASONGO", "20 $")
    a.taper("lukusa kalala", champ=0)
    montre(a, "1 élève trouvé", "LUKUSA KALALA")
    ouvrir(a, GUICHET, "Encaisser un parent")
    a.taper("nsimba nathalie", champ=0)
    montre(a, "KAYEMBE NSIMBA")
    # Le matricule de l'année s'affiche ; l'ancien, écrit sur les papiers d'avant, se cherche encore.
    _, numero, classique = annuel()
    a.taper(classique, champ=0)
    montre(a, "1 élève trouvé", numero)
    a.taper("zzz", champ=0)
    montre(a, "Aucun élève ne correspond")


@scenario("le compte : coût, payé, reste, retards, reçus", "finances-guichet", "caisse", ordre=21)
def gu2(a):
    compte(a, "Banza Kasongo Josué")
    montre(a, "300 $", "85 000 FC", "280 $", "120 $", "Encaisser ces retards", "Derniers paiements", "BANZA WEMBO")
    # Des reçus encaissés ailleurs : leur numéro vient du flux des pièces, et la page se complète seule à la fin de la
    # première descente d'une tablette neuve.
    montre(a, re.compile(r"GO-RC-2627-\d{6}"), delai=150)
    a.verifie(not vu(a, "Reçu établi"), "Un reçu du compte n'a pas son numéro.")
    compte(a, "Ngoy Wembo Merveille")
    montre(a, "Aujourd'hui", "85 000 FC")


@scenario("hors ligne : le guichet reste ouvert, le barème se lit, le tableau de bord garde sa photo", "finances-etats", "comptable", ordre=22)
def et1(a):
    ouvrir(a, TDB, "31 588 $")
    niveau, primaire, _ = salle("P4")
    ouvrir(a, FRAIS, "Échéancier de l'année", cycle=primaire, classe=niveau)
    a.relais.couper()
    try:
        ouvrir(a, TDB, "Hors ligne · chiffres lus le")
        montre(a, "31 588 $")
        # La tablette a son réseau, c'est le serveur qui manque : le barème se lit, et l'enregistrement dit son échec.
        ouvrir(a, FRAIS, "Frais de scolarité", cycle=primaire, classe=niveau)
        crayon(a, "Frais de scolarité")
        a.taper("300", champ=1)
        toucher(a, "Répartir à parts égales")
        toucher(a, "Enregistrer", -1)
        montre(a, re.compile("réseau|connexion|serveur", re.I), "Modifier le frais")
        a.verifie("300" in a.champs(), f"La saisie est perdue : {a.champs()}")
        a.fermer()
        compte(a, "Banza Kasongo Josué")
        montre(a, "280 $")
    finally:
        a.relais.retablir()


# ── Frais ──
@scenario("le barème d'une classe et la grille de l'école", "finances-frais", "direction", ordre=25)
def fr1(a):
    niveau, primaire, _ = salle("P4")
    ouvrir(a, FRAIS, "Échéancier de l'année", cycle=primaire, classe=niveau)
    montre(a, "300 $", "85 000 FC", "Frais de scolarité", "Fournitures scolaires", "Activités parascolaires", "Frais d'inscription", "1 octobre 2026")
    toucher(a, "Échues", exact=True)
    toucher(a, "Grille de l'école")
    montre(a, "1ère maternelle", "115 000 FC", "360 $")
    a.verifie("vue=grille" in a.adresse(), a.adresse())


@scenario("le barème et la grille s'impriment, composés par le serveur", "finances-frais", "direction", ordre=26)
def fr2(a):
    niveau, primaire, _ = salle("P4")
    for question, bouton, titre in (({"cycle": primaire, "classe": niveau}, "Imprimer pour les parents", "Barème"),
                                    ({"vue": "grille"}, "Imprimer la grille tarifaire", "Grille tarifaire")):
        ouvrir(a, FRAIS, "Frais et échéances", **question)
        combien = len(a.relais.pdf)
        toucher(a, bouton)
        a.attendre(lambda: len(a.relais.pdf) > combien, f"le PDF « {titre} »", 90)
        montre(a, titre)
        a.fermer()


# ── Recouvrement ──
@scenario("le Recouvrement donne le matricule de l'année, dans sa liste et son PDF, et trouve aussi l'ancien", "finances-recouvrement", "direction", ordre=28)
def re1(a):
    _, numero, classique = annuel()
    question = "/finance-stats/recovery/students?feeCodes=TUITION&scope=SCHOOL&rule=FULLY_SETTLED&tab=ALL&size=10&q="
    for cherche in (numero, classique):
        code, vue = api("GET", question + cherche)
        a.verifie(code == 200, f"La liste du recouvrement répond {code} : {vue}")
        a.verifie([e["matriculationNumber"] for e in vue["content"]] == [numero], f"« {cherche} » : {vue['content']}")
    code, pdf = api("GET", "/finance-stats/recovery/students.pdf?feeCodes=TUITION&scope=SCHOOL&rule=FULLY_SETTLED&tab=ALL")
    a.verifie(code == 200, f"L'état du recouvrement répond {code}.")
    imprime = texte_pdf(pdf)
    a.verifie(numero in imprime and classique not in imprime, f"L'état du recouvrement ne porte pas {numero} seul.")


# ── Droits ──
@scenario("le préfet lit le barème, sans crayon ni tableau de bord", "finances-droits", "prefet", ordre=30)
def dr1(a):
    niveau, primaire, _ = salle("P4")
    ouvrir(a, FRAIS, "Frais de scolarité", cycle=primaire, classe=niveau)
    cache(a, "Nouveau frais")
    a.verifie(api("GET", "/finance-stats/fees/v2/dashboard", role="PREFET")[0] == 403, "Le serveur livre le tableau de bord au préfet.")
    ouvrir(a, TDB)
    cache(a, "31 588 $")


@scenario("l'enseignant n'atteint aucune page Finances", "finances-droits", "enseignant", ordre=31)
def dr2(a):
    for page in (TDB, GUICHET, FRAIS):
        ouvrir(a, page)
        cache(a, "Argent encaissé", "Encaisser un parent", "Échéancier de l'année")
    for chemin in ("/finance-stats/fees/v2/dashboard", "/finance-stats/fees/v2/payments", "/finance-stats/fees/v2/payments.pdf"):
        a.verifie(api("GET", chemin, role="ENSEIGNANT")[0] == 403, f"Le serveur livre {chemin} à un enseignant.")


@scenario("une autre école ne voit rien de celle-ci", "finances-droits", "vide", ordre=32)
def dr3(a):
    ouvrir(a, TDB, "Aucun encaissement")
    cache(a, "31 588 $")
    eleve = nomme("Banza Kasongo Josué")["id"]
    ouvrir(a, f"{GUICHET}/compte/{eleve}")
    cache(a, "BANZA KASONGO", "280 $")
    recu = a.base(f"select id from payments where student_id = '{eleve}' limit 1")
    a.verifie(api("GET", f"/payments/{recu}", role="VIDE")[0] in (403, 404), "Un reçu d'une autre école se lit.")


# ── Formats ──
def _tenir(a, *vues):
    """Chaque vue (page, question, gestes) à tous les formats, texte normal puis agrandi : aucune erreur de mise en page."""
    ecarts = []
    for page, question, gestes in vues:
        ouvrir(a, page, **question)
        for geste in gestes:
            toucher(a, geste)
            a.charge()
        for taille in PARTOUT:
            for texte in (1, 1.3):
                a.format(taille, texte)
                time.sleep(.3)
                if (e := a.ordre("errors")) != "aucune":
                    ecarts.append(f"{page} {gestes} {taille} ×{texte} : " + " / ".join(re.sub(r"during.*lib/", "", l)[:150] for l in e.split("---")))
    a.fermer()
    a.format("poste")
    a.verifie(not ecarts, "\n".join(ecarts))


@scenario("le tableau de bord tient à tous les formats, texte agrandi compris", "finances-formats", "direction", ordre=89)
def fo1(a):
    jour = {"onglet": "journal", "periode": "aujourdhui"}
    _tenir(a, (TDB, {}, ()), (TDB, jour, ()), (TDB, jour | {"recherche": "lukusa nsimba"}, ("LUKUSA NSIMBA", "Annuler le versement")))


@scenario("l'encaissement tient à tous les formats, texte agrandi compris", "finances-formats", "direction", ordre=89)
def fo2(a):
    niveau, primaire, _ = salle("P4")
    eleve = f"{GUICHET}/compte/{nomme('Kabongo Kalala Serge')['id']}"
    retards = {"cocher": "retards"}
    _tenir(a, (GUICHET, {}, ()), (GUICHET, {"cycle": primaire, "classe": niveau}, ()), (eleve, {}, ()), (f"{eleve}/encaisser", retards, ()),
           (f"{eleve}/encaisser", retards, ("FC · Francs",)))


@scenario("les frais tiennent à tous les formats, texte agrandi compris", "finances-formats", "direction", ordre=89)
def fo3(a):
    niveau, primaire, _ = salle("P4")
    classe = {"cycle": primaire, "classe": niveau}
    _tenir(a, (FRAIS, classe, ()), (FRAIS, {"vue": "grille"}, ()), (FRAIS, classe, ("Nouveau frais",)))
