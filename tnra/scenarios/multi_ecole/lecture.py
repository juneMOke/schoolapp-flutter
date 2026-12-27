"""EN, ME, TB, FI : l'entrée, Mes écoles, le tableau de bord et la fiche du
promoteur, relus contre la réponse du serveur."""
import re
import time

from scenarios import scenario
from scenarios.multi_ecole.gestes import (
    ECOLES, SITES, api, arrive, basculer, cache, chiffres, choisir, dedans, demander, entrer, fiche, ids, jeu, lisse, lit,
    mes_ecoles, montre, ouvrir_selecteur, recalculer, textes_de, toucher_ligne)


def nombre(n):
    return f"{n:,}".replace(",", " ")


def _tableau(a, **question):
    recalculer()
    mes_ecoles(a, onglet="tableau", **question)
    montre(a, "À traiter dans vos écoles")


# ── Entrée ──
@scenario("EN1 une seule école : on y entre, sans liste", "ecoles-entree", "seule", ordre=5)
def en1(a):
    a.verifie(a.adresse() == "/home", f"Arrivée sur {a.adresse()}")
    ligne = next(l for l in a.lignes() if l[1] < 68 and lisse(l[4]) == "Gombe")
    a.toucher_point(ligne[0] + 5, ligne[1] + 5)
    time.sleep(1)
    cache(a, "CHANGER D'ÉCOLE")


@scenario("EN3 un compte sans école est refusé à la connexion", "ecoles-entree", "promoteur", ordre=95)
def en3(a):
    import os
    a.fermer()
    a.format("poste")
    a.aller(ECOLES)  # sans la fiche qu'une photo a pu laisser dans l'adresse
    a.deconnexion()
    a.voit("Se connecter")
    a.taper(os.environ["TNRA_SANS_ECOLE_EMAIL"], champ=0)
    a.taper(os.environ["TNRA_MOT_DE_PASSE"], champ=1)
    a.toucher("Se connecter")
    a.voit(re.compile("aucune école", re.I))
    a.verifie(a.adresse() == "/login", "On devait rester sur la connexion.")


@scenario("EN2 et EN4 plusieurs écoles : la liste, puis l'accueil", "ecoles-entree", "promoteur", ecrit=True, ordre=5)
def en4(a):
    j = jeu()
    defaut = j.base(f"select school_id from user_school where is_default and user_id = '{j.connexion(j.PROMOTEUR)['id']}'")
    a.ecole = None
    a.deconnexion()
    a.connexion("promoteur")
    a.verifie(a.adresse() == ECOLES, f"Arrivée sur {a.adresse()}")
    entrer(a, "NG")
    a.verifie(a.adresse() == "/home", f"Entrée sur {a.adresse()}")
    mes_ecoles(a)
    a.attendre(lambda: "Ouverte en dernier" in textes_de(a, "Ngaliema"), "« Ouverte en dernier » à Ngaliema")
    a.verifie(j.base("select school_id from user_school where is_default and user_id = "
                     f"'{j.connexion(j.PROMOTEUR)['id']}'") == defaut, "L'école par défaut a changé.")


@scenario("EN5 le sélecteur : cocher, choisir, toutes mes écoles, fermer", "ecoles-entree", "promoteur", ordre=25)
def en5(a):
    if a.adresse().startswith(ECOLES):
        entrer(a, "GO")
    basculer(a, "LI")
    ouvrir_selecteur(a)
    montre(a, "Toutes mes écoles")
    a.toucher_point(300, 700)  # dehors
    a.attendre(lambda: "CHANGER D'ÉCOLE" not in lit(a), "la liste refermée")
    basculer(a, "GO")
    ouvrir_selecteur(a)
    a.toucher("Toutes mes écoles")
    a.attendre(lambda: a.adresse().startswith(ECOLES), "la liste des écoles")
    # L'école reste ouverte derrière la liste, sans écran ni synchro
    # (`leaveForSchoolList`) : plus rien d'elle ne doit se voir.
    a.ne_voit_pas("^(Inscriptions|Trésorerie|CHANGER D'ÉCOLE)$")


# ── Mes écoles ──
@scenario("ME1 le bandeau", "ecoles-liste", "promoteur", ordre=30)
def me1(a):
    t = chiffres()["totals"]
    mes_ecoles(a)
    montre(a, "Bonjour, Junior", "GROUPE SCOLAIRE ETEELO", "Vendredi 11 décembre 2026",
           f"{t['issues']['total']} points à traiter, dont {t['issues']['urgent']} urgents",
           f"4 écoles · {nombre(t['students'])} élèves")


@scenario("ME2 les quatre cartes disent ce que dit le serveur", "ecoles-liste", "promoteur", ordre=31)
def me2(a):
    servies = {s["id"]: s for s in chiffres()["schools"]}
    mes_ecoles(a)
    for code, site in SITES.items():
        s, vus = servies[ids()[code]], textes_de(a, site)
        attendus = [nombre(s["students"]["count"]), {"ACTIVE": "Active", "WATCH": "À surveiller"}[s["state"]],
                    f"Vous : {jeu().ECOLES[code]['titre']}",
                    "Clôturée hier" if s["registers"]["status"] == "CLOSED" else "Du 10/12 ouverte"]
        for t in attendus:
            a.verifie(any(t in v for v in vus), f"{site} : « {t} » manque dans {vus}")
        usd = next(c["percent"] for c in s["recovery"]["byCurrency"] if c["currency"] == "USD")
        a.verifie(any(f"{usd} %" in v for v in vus), f"{site} : {usd} % manque dans {vus}")


@scenario("ME3 ouvrir la liste ne synchronise aucune école", "ecoles-liste", "promoteur", ordre=32)
def me3(a):
    mes_ecoles(a)
    time.sleep(2)
    depuis = a.relais.rang()
    a.aller(ECOLES, onglet="tableau")
    a.charge()
    a.aller(ECOLES)
    time.sleep(5)
    a.verifie(not a.relais.passages("/sync", depuis), f"Synchro partie : {a.relais.passages('/sync', depuis)[:3]}")


@scenario("ME5 une enseignante voit ses écoles, sans chiffre", "ecoles-liste", "enseignant2", ordre=33)
def me5(a):
    mes_ecoles(a)
    montre(a, "Complexe scolaire Eteelo · Gombe", "Complexe scolaire Eteelo · Limete")
    cache(a, "Recouvré", "Clôturée hier")
    brut = str(api("GET", "/my-schools/dashboard?period=CURRENT_MONTH", compte="enseignant2")[1])
    a.verifie("InCents" not in brut or not re.search(r"InCents': [1-9]", brut), "Le serveur a servi des montants.")


@scenario("ME7 hors ligne, les écoles déjà ouvertes", "ecoles-liste", "promoteur", ordre=34)
def me7(a):
    mes_ecoles(a)
    a.relais.debrancher()
    a.aller("/ecoles", onglet="tableau")
    a.redemarrer()
    a.attendre(lambda: a.adresse() != "/login", "le réveil")
    if a.adresse().startswith(ECOLES):
        montre(a, "Chiffres du")


@scenario("ME9 l'école d'un autre groupe n'apparaît pas", "ecoles-liste", "promoteur", ordre=35)
def me9(a):
    mes_ecoles(a)
    autre = jeu().base("select id from schools where establishment_code = 'LOS'")
    a.verifie(api("GET", f"/my-schools/{autre}")[0] == 404, "Le serveur devait répondre 404.")
    cache(a, "Losako")


# ── Tableau de bord ──
@scenario("TB1 et TB3 les points à traiter", "ecoles-tableau", "promoteur", ordre=40)
def tb1(a):
    _tableau(a)
    montre(a, "Voir les 3 autres", "Caisse du 10/12 non clôturée", "Incident grave signalé le 09/12")
    ligne = next(l for l in a.lignes() if "Caisse du 10/12" in lisse(l[4]))
    a.verifie(not any(lisse(l[4]) == "Ouvrir" and abs(l[1] - ligne[1]) < 25 for l in a.lignes()),
              "La caisse de la veille ne doit pas proposer « Ouvrir ».")
    a.toucher("Voir les 3 autres")
    montre(a, "Réduire")
    a.toucher("Argent")
    a.attendre(lambda: "theme=money" in a.adresse(), "le thème dans l'adresse")
    cache(a, "Incident grave signalé")


@scenario("TB2 « Ouvrir » mène à la bonne page de la bonne école", "ecoles-tableau", "promoteur", ordre=60)
def tb2(a):
    for texte, code, page in (("Incident grave signalé le 09/12", "LI", "disciplin"), ("Paie de novembre non versée", "NG", "paie"),
                              ("Recouvrement à 47 %", "NG", "recouvrement")):
        _tableau(a)
        y = next(l[1] for l in a.lignes() if lisse(l[4]) == texte)
        x, yy, w, h, _ = next(l for l in a.lignes() if lisse(l[4]) == "Ouvrir" and abs(l[1] - y) < 25)
        a.toucher_point(x + w / 2, yy + h / 2)
        dedans(a, code)
        a.verifie(page in a.adresse(), f"« {texte} » ouvre {a.adresse()}")


@scenario("TB4 et TB5 les totaux, selon la période", "ecoles-tableau", "promoteur", ordre=41)
def tb4(a):
    for cle, periode in (("currentMonth", "CURRENT_MONTH"), ("previousMonth", "PREVIOUS_MONTH"), ("sinceStart", "SINCE_START")):
        t = chiffres(periode=periode)["totals"]
        _tableau(a, periode=cle)
        for m in t["money"]:
            unite = "$" if m["currency"] == "USD" else "FC"
            for champ in ("collectedInCents", "outstandingInCents", "balanceInCents"):
                montre(a, f"{nombre(m[champ] // 100)} {unite}")
        montre(a, nombre(t["students"]), nombre(t["staff"]))


@scenario("TB6 et TB8 la grille", "ecoles-tableau", "promoteur", ordre=42)
def tb6(a):
    servies = chiffres()["schools"]
    _tableau(a, colonnes="money")
    montre(a, "Ensemble")
    for s in servies:
        for m in s["expenses"]["money"] if "money" in (s.get("expenses") or {}) else []:
            if m["currency"] == "USD" and m["amountInCents"] >= 100_000:
                montre(a, f"{nombre(m['amountInCents'] // 100)} $")
    cache(a, "du budget")


@scenario("TB12 onglet, période, thème et tri vivent dans l'adresse", "ecoles-tableau", "promoteur", ordre=43)
def tb12(a):
    _tableau(a, periode="sinceStart", theme="pedagogy")
    montre(a, "Encaissé depuis la rentrée")
    cache(a, "Paie de novembre non versée")
    a.aller(ECOLES)
    a.charge()
    cache(a, "Comparer les écoles")


# ── Fiche ──
@scenario("FI1, FI3 et FI4 la fiche de Gombe", "ecoles-fiche", "promoteur", ordre=50)
def fi1(a):
    ouverture = ("select last_opened_at from user_school where school_id = '%s' and user_id = "
                 "(select id from app_user where email = '%s')" % (ids()["KI"], jeu().PROMOTEUR))
    avant = jeu().base(ouverture)
    mes_ecoles(a)
    fiche(a, "Kintambo")
    a.toucher("Fermer")
    a.ne_voit_plus("Direction de l'école")
    a.verifie(jeu().base(ouverture) == avant, "La fiche a compté comme une ouverture.")
    s = next(x for x in chiffres()["schools"] if x["id"] == ids()["GO"])
    mes_ecoles(a)
    fiche(a, "Gombe")
    montre(a, "Moke Junior", nombre(s["students"]["count"]), f"présence {s['staff']['presencePercent']} %",
           f"{s['results']['successPercent']} %", s["results"]["lastSealedStage"])
    a.toucher_point(200, 600)  # le voile
    a.ne_voit_plus("Direction de l'école")


@scenario("FI2 une ligne de la fiche ouvre sa page", "ecoles-fiche", "promoteur", ordre=61)
def fi2(a):
    mes_ecoles(a)
    fiche(a, "Limete")
    a.toucher("Incidents ce mois")
    dedans(a, "LI")
    a.verifie("disciplin" in a.adresse(), f"La ligne ouvre {a.adresse()}")


# ── Compléments ──
@scenario("EN6 le sélecteur passe au-dessus du bandeau de chaque module", "ecoles-entree", "promoteur", ordre=26)
def en6(a):
    if a.adresse().startswith(ECOLES):
        entrer(a, "GO")
    for page in ("/home", "/home/eleves", "/home/tr-dash", "/home/depenses-frais-fonctionnement"):
        a.fermer()
        a.aller(page)
        a.charge()
        ou = "LI" if a.session()["ecole"] == ids()["GO"] else "GO"
        basculer(a, ou)  # l'école est touchée là où elle s'affiche


@scenario("EN7 l'équipe cherche son école dans le sélecteur", "ecoles-entree", "equipe", ordre=27)
def en7(a):
    if a.adresse().startswith(ECOLES):
        mes_ecoles(a, cherche="Eteelo · Gombe")
        a.toucher("Entrer")
        dedans(a, "GO")
    ouvrir_selecteur(a)
    a.taper("limete", champ=len(a.champs()) - 1)
    a.attendre(lambda: "Losako" not in " ".join(lit(a)), "la liste filtrée")
    choisir(a, "LI")
    dedans(a, "LI")


@scenario("EN8 et EN9 quitter une école : formulaire commencé, envois en attente", "ecoles-entree", "promoteur", ecrit=True, ordre=28)
def en8(a):
    if a.adresse().startswith(ECOLES):
        entrer(a, "GO")
    ou, autre = ("GO", "LI") if a.session()["ecole"] == ids()["GO"] else ("LI", "GO")
    a.relais.debrancher()
    demander(a, "TNRA EN9")
    ouvrir_selecteur(a)
    choisir(a, autre, quitte=False)
    montre(a, "Saisies pas encore envoyées")
    a.toucher("Rester")
    a.verifie(a.session()["ecole"] == ids()[ou], "« Rester » devait garder l'école.")
    a.verifie(a.session()["attente"] == 1, f"La saisie devait attendre : {a.session()}")
    a.relais.retablir()
    arrive(a, "TNRA EN9", ou, delai=120)


@scenario("EN10 se déconnecter depuis Mes écoles", "ecoles-entree", "promoteur", ordre=96)
def en10(a):
    mes_ecoles(a)
    a.deconnexion()
    a.verifie(a.session()["jeton"] is None, "Le jeton est resté sur l'appareil.")


@scenario("ME6 les chiffres suivent les droits de chaque école", "ecoles-liste", "mixte2", ordre=36)
def me6(a):
    servies = {s["id"]: s for s in chiffres("mixte2")["schools"]}
    a.verifie(servies[ids()["GO"]].get("registers"), "Gombe devait servir sa caisse.")
    a.verifie(not (servies.get(ids()["LI"]) or {}).get("recovery"), "Limete a servi son recouvrement.")
    mes_ecoles(a)
    a.verifie(not any("Recouvré" in t for t in textes_de(a, "Limete")), "La carte de Limete montre de l'argent.")


@scenario("TB9 une case ouvre la page, un nom ouvre la fiche", "ecoles-tableau", "promoteur", ordre=44)
def tb9(a):
    _tableau(a)

    def ngaliema():
        y = next(l[1] for l in a.lignes() if lisse(l[4]) == "Comparer les écoles")
        return next(l for l in a.lignes() if l[1] > y and lisse(l[4]) == "Ngaliema")
    toucher_ligne(a, ngaliema)
    montre(a, "FICHE DE L'ÉCOLE")
    a.verifie("fiche=" in a.adresse(), f"La fiche manque dans l'adresse : {a.adresse()}")
    a.toucher("Fermer")


@scenario("TB10 les courbes, dollars puis francs", "ecoles-tableau", "promoteur", ordre=45)
def tb10(a):
    _tableau(a)
    vus = lit(a)
    a.verifie(any("dollars" in t.lower() for t in vus) and any("francs" in t.lower() for t in vus),
              "Il faut une courbe par monnaie.")


@scenario("FI5 « Appeler » porte le numéro de l'école", "ecoles-fiche", "promoteur", ordre=51)
def fi5(a):
    s = api("GET", f"/my-schools/{ids()['GO']}")[1]  # le numéro ne vient qu'avec le détail
    mes_ecoles(a)
    fiche(a, "Gombe")
    chiffres_de = "".join(c for c in s["phone"] if c.isdigit())[-9:]
    a.attendre(lambda: any(chiffres_de in "".join(c for c in t if c.isdigit()) for t in lit(a)), "le numéro de l'école")
