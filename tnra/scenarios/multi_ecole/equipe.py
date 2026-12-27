"""ET : l'équipe ETEELO, ses 24 écoles, et ce qu'elle fait dans l'une d'elles."""
import os
import time

from scenarios import scenario
from scenarios.multi_ecole.gestes import (
    ECOLES, api, arrive, basculer, cache, chiffres, compte, dedans, demander, ids, jeu, lisse, lit, mes_ecoles, montre,
    recalculer)
from scenarios.multi_ecole.lecture import nombre

ETATS = {"ACTIVE": "Active", "WATCH": "À surveiller", "STOPPED": "À l'arrêt"}


def ouvrir(a, site):
    """Cherche l'école, puis « Entrer »."""
    mes_ecoles(a, cherche=f"Eteelo · {site}")  # une autre école est à Gombe
    a.toucher("Entrer")


@scenario("ET1 vingt-quatre écoles et leurs états", "ecoles-equipe", "equipe", ordre=70)
def et1(a):
    page = chiffres("equipe")
    mes_ecoles(a)
    montre(a, "ÉQUIPE ETEELO · SUIVI DES ÉCOLES", "Bonjour, Grâce",
           f"24 écoles clientes · {nombre(page['totals']['students'])} élèves", "Nouvelle école")
    vus = lit(a)
    for (etat, mot), prevu in zip(ETATS.items(), (14, 8, 2)):
        n = sum(s["state"] == etat for s in page["schools"])
        a.verifie(n == prevu, f"« {mot} » : le serveur en compte {n}, le jeu en prévoit {prevu}.")
        rang = vus.index(mot)
        a.verifie(vus[rang + 1] == str(n), f"« {mot} » : {vus[rang + 1]} à l'écran, {n} au serveur.")


@scenario("ET2 chercher, filtrer, trier, effacer", "ecoles-equipe", "equipe", ordre=71)
def et2(a):
    noms = {s["id"]: s["name"] for s in api("GET", "/my-schools", compte="equipe")[1]["schools"]}
    mes_ecoles(a)
    a.taper("ecole les etoiles", champ=0)  # ni accent, ni majuscule
    a.attendre(lambda: "École Les Étoiles" in lit(a) and "Institut Kimia" not in lit(a), "la seule école cherchée")
    a.taper("kitenge", champ=0)  # la direction de Losako
    montre(a, "Complexe scolaire Losako")
    a.taper("zzz", champ=0)
    montre(a, "Aucune école ne correspond", "Modifiez la recherche ou les filtres.")
    a.toucher("Effacer les filtres")
    montre(a, "Institut Kimia")
    a.aller(ECOLES, ordre="headcount")
    a.charge()
    grandes = sorted(chiffres("equipe")["schools"], key=lambda s: -s["students"]["count"])
    vus = [t for t in lit(a) if t in {lisse(n) for n in noms.values()}]
    a.verifie(vus[:3] == [lisse(noms[s["id"]]) for s in grandes[:3]], f"Tri par élèves : {vus[:3]}")
    a.aller(ECOLES, etat="stopped")
    a.charge()
    montre(a, "Complexe scolaire Ndako", "École Mpiko")
    cache(a, "Institut Kimia")


@scenario("ET3 l'usage n'est servi qu'à l'équipe", "ecoles-equipe", "equipe", ordre=72)
def et3(a):
    mes_ecoles(a)
    montre(a, "Dernière saisie", "il y a")
    a.verifie(all(s.get("usage") for s in chiffres("equipe")["schools"]), "L'usage manque à l'équipe.")
    a.verifie(not any(s.get("usage") for s in chiffres("promoteur")["schools"]), "Le promoteur a reçu l'usage.")


@scenario("ET4 et ET10 montants, provinces et courbes", "ecoles-equipe", "equipe", ordre=73)
def et4(a):
    recalculer()
    mes_ecoles(a, onglet="tableau")
    for m in chiffres("equipe")["totals"]["money"]:
        montre(a, f"{nombre(m['collectedInCents'] // 100)} {'$' if m['currency'] == 'USD' else 'FC'}")
    montre(a, "Par province éducationnelle", "Écoles clientes", "Lukunga", "Mont-Amba")
    province = "Kinshasa-Tshangu"
    a.aller(ECOLES, onglet="tableau", province=province)
    page = api("GET", f"/my-schools/dashboard?period=CURRENT_MONTH&province={province}", compte="equipe")[1]
    montre(a, nombre(page["totals"]["students"]), "Complexe scolaire Losako")
    a.attendre(lambda: "Institut Kimia" not in lit(a), "le départ des écoles des autres provinces", 20)


@scenario("ET9 « Nouvelle école » n'est pas au promoteur", "ecoles-equipe", "promoteur", ordre=74)
def et9(a):
    mes_ecoles(a)
    cache(a, "Nouvelle école")
    # Un corps complet : un corps vide serait refusé pour sa forme, pas pour le droit.
    code = api("POST", "/schools", {
        "school": {"name": "TNRA ET9", "country": "CD", "city": "Kinshasa", "district": "Kinshasa-Lukunga",
                   "municipality": "Gombe", "address": "Avenue du Port 1", "phone": "+243810000999",
                   "email": "tnra.et9@example.org"},
        "administrator": {"firstName": "Et", "lastName": "Neuf", "email": "tnra.et9.chef@example.org",
                          "password": "Tnra-Et9-2026!"}}, ecole="GO")[0]
    a.verifie(code == 403, f"Le serveur répond {code}, attendu 403.")
    a.verifie(jeu().base("select count(*) from schools where name = 'TNRA ET9'") == "0", "Le promoteur a créé une école.")


@scenario("ET5 et ET7 écrire dans une école, au nom de l'équipe", "ecoles-equipe", "equipe", ecrit=True, ordre=40)
def et5(a):
    entrees = ("select count(*) from activity_log where kind = 'FACT' and code = 'SCHOOL_ENTERED' "
               f"and school_id = '{ids()['LI']}' and actor_id = '{compte('equipe')}'")
    avant = int(jeu().base(entrees))
    ouvrir(a, "Limete")
    dedans(a, "LI")
    demander(a, "TNRA ET5")
    arrive(a, "TNRA ET5", "LI", compte="equipe")
    a.attendre(lambda: int(jeu().base(entrees)) == avant + 1, "une entrée au journal, une seule")


@scenario("ET6 l'équipe clôture : l'écran ne dit pas « promoteur »", "ecoles-equipe", "equipe", ecrit=True, ordre=41)
def et6(a):
    ouvrir(a, "Gombe")
    dedans(a, "GO")
    a.aller("/home/tr-cloture")
    a.charge()
    a.toucher("Clôturer la caisse")
    montre(a, "LE POINT DE LA JOURNÉE")
    a.toucher("Oui, c'est juste")
    a.toucher("Clôturer la caisse", -1)
    montre(a, "par Grâce Lukusa (équipe ETEELO)")
    cache(a, "(promoteur)")


@scenario("ET8 revenir hors ligne dans une école quittée", "ecoles-equipe", "equipe", ecrit=True, ordre=42)
def et8(a):
    if a.adresse().startswith(ECOLES):
        ouvrir(a, "Limete")
        dedans(a, "LI")
    a.charge()
    mes_ecoles(a)
    a.relais.debrancher()
    a.taper("limete", champ=0)
    a.toucher("Entrer")
    a.attendre(lambda: a.session()["ecole"] == ids()["LI"], "Limete, hors ligne")


@scenario("ET créer une école, puis la configurer", "ecoles-equipe", "equipe", ecrit=True, ordre=45)
def et_creer(a):
    mes_ecoles(a)
    a.toucher("Nouvelle école")
    montre(a, "Créer l'école")
    depart = len(a.champs()) - 8
    for i, texte in enumerate(("École TNRA", "12, avenue du Test", "816939060", "ecole@tnra.eteelo.test", "Banza", "Paul",
                               "directeur.neuf@tnra.eteelo.test", os.environ["TNRA_MOT_DE_PASSE"])):
        a.taper(texte, champ=depart + i)
    a.toucher("Choisir", -1)
    a.toucher("Funa", -1)
    a.toucher("Choisir", -1)  # la commune, une fois le district connu
    a.toucher("Bandalungwa", -1)
    a.toucher("Créer l'école", -1)
    neuve = a.attendre(lambda: jeu().base("select id from schools where name ilike 'École TNRA'"), "l'école en base")
    a.attendre(lambda: a.session()["ecole"] == neuve, "l'entrée dans l'école créée", 90)
    a.verifie("config" in a.adresse(), f"Arrivée sur {a.adresse()}")
    a.verifie(jeu().base(f"select count(*) from user_school where school_id = '{neuve}'") == "1", "Une seule direction.")
    # Pas encore d'année scolaire : l'écran le dit, et on peut en ressortir.
    a.ordre("go", to="/home")
    cache(a, "Connexion impossible")
    a.toucher("Toutes les écoles clientes")
    a.attendre(lambda: a.adresse().startswith(ECOLES), "le retour à la liste")


@scenario("ET12 droit de plateforme retiré pendant une visite", "ecoles-equipe", "equipe", ecrit=True, ordre=90)
def et12(a):
    drapeau = f"update app_user set platform_admin = {{}} where email = '{os.environ['TNRA_EQUIPE_EMAIL']}'"
    ouvrir(a, "Limete")
    dedans(a, "LI")
    jeu().base(drapeau.format("false"))
    try:
        depuis = a.relais.rang()
        a.aller("/home/tr-dash")
        a.attendre(lambda: any(p[2] in (401, 403) for p in a.relais.passages(r"/api/v1/", depuis)), "le refus", 40)
        time.sleep(1)
    finally:
        jeu().base(drapeau.format("true"))
