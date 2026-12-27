"""MQ : chaque vue prise au format de sa maquette (TNRA_MAQUETTES). Sans ce
dossier, chaque vue doit seulement s'ouvrir sans erreur."""
from scenarios import scenario
from scenarios.multi_ecole.gestes import ECOLES, api, entrer, ids, mes_ecoles, ouvrir_selecteur, recalculer


def _prendre(a, images, *gestes, texte=1, fige=True, **question):
    for image in images.split():
        a.fermer()
        a.format("poste")
        a.aller(ECOLES, **question)
        a.charge()
        for geste in gestes:
            geste()
        a.survoler(700, 5)  # la souris quitte ce qu'elle survolait, sans fermer la fiche
        a.maquette(f"ecoles-{image}", image, texte=texte, fige=fige)
    a.format("poste")


def _pret(a):
    recalculer()
    a.relais.retablir()
    mes_ecoles(a)


@scenario("Mes écoles contre ses maquettes", "maquette-ecoles", "promoteur", ordre=80)
def mq1(a):
    _pret(a)
    _prendre(a, "01 02 03 04 05 06 07 08 09 10 11 18 20")
    _prendre(a, "38", texte=1.3)


@scenario("le tableau de bord contre ses maquettes", "maquette-ecoles", "promoteur", ordre=81)
def mq2(a):
    _pret(a)
    _prendre(a, "12 14 19 21", onglet="tableau")
    _prendre(a, "13", onglet="tableau", periode="sinceStart")


@scenario("la fiche contre ses maquettes", "maquette-ecoles", "promoteur", ordre=82)
def mq3(a):
    _pret(a)
    _prendre(a, "15 16 22", fiche=ids()["GO"])


@scenario("le sélecteur contre ses maquettes", "maquette-ecoles", "promoteur", ordre=83)
def mq4(a):
    _pret(a)
    entrer(a, "GO")
    a.charge()
    for image in ("34", "36"):
        a.fermer()
        a.format("poste")
        ouvrir_selecteur(a)
        a.maquette(f"ecoles-{image}", image)
    a.fermer()
    a.format("poste")


@scenario("les écoles clientes contre leurs maquettes", "maquette-ecoles", "equipe", ordre=84)
def mq5(a):
    _pret(a)
    _prendre(a, "23 33")
    _prendre(a, "24", affichage="cards")
    _prendre(a, "25", province="Kinshasa-Tshangu")
    _prendre(a, "26", etat="stopped")
    _prendre(a, "28", cherche="lemba")
    _prendre(a, "29", cherche="zzzz")


@scenario("le tableau et la fiche de l'équipe contre leurs maquettes", "maquette-ecoles", "equipe", ordre=85)
def mq6(a):
    _pret(a)
    losako = next(s["id"] for s in api("GET", "/my-schools", compte="equipe")[1]["schools"] if s["name"].endswith("Losako"))
    _prendre(a, "30", onglet="tableau")
    _prendre(a, "31 32", fiche=losako)
