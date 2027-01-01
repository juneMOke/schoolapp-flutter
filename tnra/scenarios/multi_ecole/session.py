"""SE : une école à la fois. Rien de l'une ne s'écrit, ne se lit ni ne reste
chez l'autre, quel que soit le moment où le réseau répond. Ces scénarios
demandent le relais (TNRA_PORT_RELAIS)."""
import os
import re
import time

from scenarios import scenario
from scenarios.multi_ecole.gestes import (
    BASCULE, REGISTRE, RENOUVELLEMENT, SITES, api, arrive, basculer, cache, choisir, dedans, demander, depenses, entrer, ids,
    jeu, lit, mes_ecoles, montre, ouvrir_selecteur, rien_de_travers)

ENVOI = r"POST .*/sync/expenses"


def _a(a, code):
    """Dans cette école, réseau rétabli."""
    if a.adresse().startswith("/ecoles"):
        entrer(a, code)
    elif a.session()["ecole"] != ids()[code]:
        basculer(a, code)
    a.charge()


@scenario("SE1 aller et retour entre deux écoles", "ecoles-session", "promoteur", ordre=10)
def se1(a):
    depuis = a.relais.rang()
    for code in ("GO", "LI", "GO"):
        _a(a, code)
        a.aller("/home/eleves")
        a.charge()
        montre(a, SITES[code])
    rien_de_travers(a, depuis)


@scenario("SE19 un directeur sans cours finit « À jour »", "ecoles-session", "promoteur", ordre=11)
def se19(a):
    # Trois flux d'enseignant lui répondent 404 : c'est prévu, pas une panne.
    _a(a, "LI")
    depuis = a.relais.rang()
    basculer(a, "GO")
    a.aller("/home")
    # Le cycle entier, inscriptions comprises : la pastille ne vaut qu'après.
    a.attendre(lambda: a.relais.passages(r"GET .*/sync/enrollments/snapshots", depuis), "la descente des inscriptions", 90)
    vus = -1
    while vus != (vus := len(a.relais.passages(r"/sync/", depuis))):
        time.sleep(4)
    a.voit(re.compile("^À jour"), 30)
    a.ne_voit_pas("^Partiellement")


@scenario("SE3 le renouvellement de Gombe arrive après l'ouverture de Limete", "ecoles-session", "promoteur", ecrit=True, ordre=20)
def se3(a):
    _a(a, "GO")
    depuis = a.relais.rang()
    # Gombe reçoit un 401 : l'app renouvelle, et cette réponse-là attend.
    a.relais.garder(RENOUVELLEMENT)
    a.relais.repondre(401, r"GET /api/v1/(?!my-schools)", corps={"code": "TOKEN_EXPIRED"})
    a.aller("/home/tr-dash")
    a.attendre(lambda: a.relais.gardees(), "le renouvellement de Gombe")
    ouvrir_selecteur(a)
    choisir(a, "LI", quitte=False)
    time.sleep(3)
    a.relais.liberer()
    dedans(a, "LI")
    time.sleep(3)
    dedans(a, "LI")
    demander(a, "TNRA SE3")
    arrive(a, "TNRA SE3", "LI")
    rien_de_travers(a, depuis)


@scenario("SE4 un refus tardif de Gombe ne ferme pas Limete", "ecoles-session", "promoteur", ecrit=True, ordre=21)
def se4(a):
    _a(a, "GO")
    a.relais.garder(r"GET /api/v1/treasury")
    a.aller("/home/tr-dash")
    a.attendre(lambda: a.relais.gardees(), "une lecture de Gombe en attente")
    basculer(a, "LI")
    a.relais.repondre(401, RENOUVELLEMENT, corps={"code": "TOKEN_EXPIRED"})
    a.relais.liberer()
    time.sleep(3)
    dedans(a, "LI")
    a.relais.retablir()
    demander(a, "TNRA SE4")
    arrive(a, "TNRA SE4", "LI")


@scenario("SE5 changer d'école pendant un envoi", "ecoles-session", "promoteur", ecrit=True, ordre=22)
def se5(a):
    _a(a, "GO")
    a.relais.garder(ENVOI)
    demander(a, "TNRA SE5")
    a.attendre(lambda: a.relais.gardees(), "l'envoi de Gombe en route")
    ouvrir_selecteur(a)
    choisir(a, "LI")
    time.sleep(2)
    a.relais.liberer()
    dedans(a, "LI")
    depuis = a.relais.rang()
    a.attendre(lambda: a.relais.passages(r"GET .*/sync", depuis), "la synchro de Limete")
    arrive(a, "TNRA SE5", "GO")


@scenario("SE8 hors ligne, saisir dans une autre école déjà ouverte", "ecoles-session", "promoteur", ecrit=True, ordre=23)
def se8(a):
    _a(a, "LI")
    _a(a, "GO")
    a.relais.debrancher()
    ouvrir_selecteur(a)
    choisir(a, "LI", quitte=False)
    a.attendre(lambda: a.session()["ecole"] == ids()["LI"], "Limete, hors ligne")
    demander(a, "TNRA SE8")
    a.verifie(a.session()["attente"] == 1, f"Une saisie devrait attendre : {a.session()}")
    a.verifie(not depenses("TNRA SE8"), "Rien ne devait partir.")
    depuis = a.relais.rang()
    a.relais.retablir()
    arrive(a, "TNRA SE8", "LI", delai=120)
    # Le jeton change d'école avant le premier envoi.
    envois = a.relais.passages(ENVOI, depuis)
    a.verifie(envois and all(p[4] == ids()["LI"] for p in envois), f"Envois : {envois}")
    rien_de_travers(a, depuis)


@scenario("SE10 bascule sans réponse, puis en panne : on reste, puis on réussit", "ecoles-session", "promoteur", ecrit=True, ordre=24)
def se10(a):
    _a(a, "GO")
    for panne in (lambda: a.relais.perdre_reponse(BASCULE, fois=3), lambda: a.relais.repondre(503, BASCULE, fois=3)):
        panne()
        ouvrir_selecteur(a)
        choisir(a, "NG", quitte=False)
        a.voit(re.compile("L'école n'a pas pu s'ouvrir"))
        a.verifie(a.session()["ecole"] == ids()["GO"], "On devait rester à Gombe.")
        a.relais.retablir()
        demander(a, f"TNRA SE10 {time.time_ns() % 10**6}")
    basculer(a, "NG")


@scenario("SE9 hors ligne, une école jamais ouverte", "ecoles-session", "promoteur", ordre=15)
def se9(a):
    _a(a, "GO")
    a.relais.debrancher()
    ouvrir_selecteur(a)
    choisir(a, "KI", quitte=False)
    a.voit(re.compile("Cette école n'a jamais été ouverte sur cet appareil"))
    a.verifie(a.session()["ecole"] == ids()["GO"], "On devait rester à Gombe.")


@scenario("SE11 l'application s'arrête au milieu d'une bascule", "ecoles-session", "promoteur", ecrit=True, ordre=25)
def se11(a):
    _a(a, "GO")
    a.relais.debrancher()
    demander(a, "TNRA SE11")
    a.relais.retablir()
    a.relais.garder(BASCULE)
    # L'envoi en attente part d'abord ; la bascule, elle, n'aboutit pas.
    ouvrir_selecteur(a)
    choisir(a, "LI", quitte=False)
    a.attendre(lambda: a.relais.gardees(), "la bascule en route")
    a.redemarrer()
    a.relais.liberer()
    s = a.attendre(lambda: (s := a.session())["ecole"] and s, "une école au réveil")
    a.verifie(s["jeton"]["ecole"] == s["ecole"], f"École et jeton en désaccord : {s}")
    arrive(a, "TNRA SE11", "GO", delai=120)


@scenario("SE12 et SE13 accès retiré, puis rendu", "ecoles-session", "promoteur", ecrit=True, ordre=26)
def se12(a):
    _a(a, "LI")
    a.relais.debrancher()
    demander(a, "TNRA SE12")
    acces = (f"update user_school set enabled = {{}} where school_id = '{ids()['LI']}' and user_id = "
             f"(select id from app_user where email = '{jeu().PROMOTEUR}')")
    jeu().base(acces.format("false"))
    try:
        a.relais.retablir()
        a.attendre(lambda: a.relais.passages(r" /", 0) and any(
            p[2] == 403 for p in a.relais.passages(r"/api/v1/")), "le refus du serveur", 90)
        montre(a, "Accès retiré")
        montre(a, "Vous n'avez plus accès à cette école. Vos saisies restent sur cet appareil.")
        a.verifie(not depenses("TNRA SE12"), "Rien ne devait s'écrire sans accès.")
        if not a.adresse().startswith("/ecoles"):
            a.verifie(a.session()["erreurs"] == 0, f"Une saisie est passée en erreur : {a.session()}")
        mes_ecoles(a)
        cache(a, "· Limete")
        entrer(a, "GO")
    finally:
        jeu().base(acces.format("true"))
    mes_ecoles(a)
    entrer(a, "LI")
    arrive(a, "TNRA SE12", "LI", delai=120)


@scenario("SE18 une école qui n'est pas celle du jeton", "ecoles-session", "promoteur", ecrit=True, ordre=27)
def se18(a):
    _a(a, "LI")
    depuis = a.relais.rang()
    a.relais.repondre(409, ENVOI, corps={"code": "SCHOOL_MISMATCH", "tokenSchoolId": ids()["GO"]})
    demander(a, "TNRA SE18")
    arrive(a, "TNRA SE18", "LI", delai=120)
    essais = a.relais.passages(ENVOI, depuis)
    a.verifie(len(essais) == 2, f"Une seule nouvelle tentative attendue : {essais}")


@scenario("SE7 rien de Gombe ne reste à Limete", "ecoles-session", "promoteur", ordre=12)
def se7(a):
    propres = {c: jeu().ECOLES[c]["frais_cdf"] for c in ("GO", "LI")}
    _a(a, "GO")
    a.aller(REGISTRE, q="zzz")
    a.charge()
    basculer(a, "LI")
    a.verifie("q=" not in a.adresse(), f"Le filtre de Gombe a suivi : {a.adresse()}")
    a.aller("/home/finances-dashboard")
    a.charge()
    cache(a, propres["GO"])
    a.verifie("zzz" not in lit(a), "La recherche de Gombe est restée.")


@scenario("SE2 un refus de Gombe pendant la bascule n'écrit rien à Limete", "ecoles-session", "promoteur", ecrit=True, ordre=19)
def se2(a):
    _a(a, "GO")
    depuis = a.relais.rang()
    a.relais.garder(ENVOI)
    a.relais.repondre(401, ENVOI, corps={"code": "TOKEN_EXPIRED"})
    demander(a, "TNRA SE2")
    a.attendre(lambda: a.relais.gardees() or a.relais.passages(ENVOI, depuis), "l'envoi de Gombe")
    ouvrir_selecteur(a)
    choisir(a, "LI")
    time.sleep(1)
    a.relais.liberer()
    dedans(a, "LI")
    basculer(a, "GO")  # une saisie retenue part au retour dans son école
    arrive(a, "TNRA SE2", "GO", delai=120)
    rien_de_travers(a, depuis)


@scenario("SE6 des droits différents d'une école à l'autre", "ecoles-session", "mixte2", ordre=28)
def se6(a):
    _a(a, "GO")
    montre(a, "Finances")
    basculer(a, "LI")
    a.aller("/home")
    a.charge()
    cache(a, "Finances")
    code = api("GET", "/treasury/overview", compte="mixte2", ecole="LI")[0]
    a.verifie(code == 403, f"Limete devait refuser sa caisse : {code}")
    basculer(a, "GO")
    a.aller("/home")
    montre(a, "Finances")


@scenario("SE14 un compte désactivé revient à la connexion", "ecoles-session", "mixte2", ecrit=True, ordre=91)
def se14(a):
    actif = f"update app_user set enabled = {{}} where email = '{os.environ['TNRA_MIXTE2_EMAIL']}'"
    _a(a, "LI")
    jeu().base(actif.format("false"))
    try:
        a.aller("/home/tr-dash")  # une lecture, et le serveur répond 401
        a.attendre(lambda: a.adresse().startswith("/login"), "le retour à la connexion", 90)
        a.ecole = None
    finally:
        jeu().base(actif.format("true"))


@scenario("SE16 tablette partagée : les saisies attendent leur auteur", "ecoles-session", "promoteur", ecrit=True, ordre=92)
def se16(a):
    _a(a, "GO")
    a.relais.debrancher()
    demander(a, "TNRA SE16")
    a.deconnexion()
    a.relais.retablir()
    a.connexion("seule")
    a.charge()
    time.sleep(10)
    a.verifie(not depenses("TNRA SE16"), "La saisie est partie au nom d'un autre compte.")
    a.connexion("promoteur")
    _a(a, "GO")
    arrive(a, "TNRA SE16", "GO", delai=120)


@scenario("SE15 deux appareils, même compte, deux écoles", "ecoles-session", "promoteur", ecrit=True, ordre=29)
def se15(a):
    _a(a, "GO")
    # Le second appareil : une autre connexion du même compte, ouverte à Limete.
    j = jeu()
    ailleurs = j.connexion(j.PROMOTEUR, ids()["LI"])
    a.verifie(ailleurs["jeton"], "Le second appareil devait se connecter.")
    demander(a, "TNRA SE15")
    arrive(a, "TNRA SE15", "GO")
    dedans(a, "GO")
    code = api("GET", "/treasury/overview", ecole="LI")[0]
    a.verifie(code == 200, f"Le second appareil a perdu sa session à Limete : {code}")


@scenario("SE17 mise à jour d'un appareil déjà utilisé, un envoi en attente", "ecoles-session", "promoteur", ecrit=True, ordre=99)
def se17(a):
    avant = os.environ.get("TNRA_AVANT")  # l'exécutable de la version d'avant
    a.verifie(avant and os.path.exists(avant), "TNRA_AVANT doit désigner l'application d'avant, compilée.")
    appareil = f"deja-utilise-{int(time.time())}"  # neuf à chaque essai
    a.installer(appareil, version=avant)
    a.ecole = None
    a.connexion("promoteur")
    a.charge()
    a.relais.debrancher()
    demander(a, "TNRA SE17")
    a.verifie(not depenses("TNRA SE17"), "Hors ligne, rien ne devait partir.")

    # Encore hors ligne : la mise à jour ne doit rien demander au serveur.
    a.installer(appareil)
    a.attendre(lambda: a.adresse() not in ("/login", "/splash"), "la session, gardée par la mise à jour", 60)
    a.format("poste")
    vu = a.session()
    a.verifie(vu["attente"] == 1 and vu["erreurs"] == 0, f"L'envoi devait attendre, intact : {vu}")
    a.verifie(vu["ecole"] == ids()["GO"], f"L'école ouverte a changé : {vu}")
    a.aller(REGISTRE)
    a.toucher("Tout déplier")
    montre(a, "TNRA SE17")

    a.relais.retablir()
    arrive(a, "TNRA SE17", "GO", delai=120)
    a.verifie(a.session()["attente"] == 0, "Il reste un envoi en attente.")
    basculer(a, "LI")  # et les autres écoles du compte s'ouvrent
