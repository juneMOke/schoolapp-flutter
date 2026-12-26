"""RH · Personnel contre ses maquettes (MQ1 à MQ6) : chaque vue est prise au
format de son image, une fois Kiala saisi — les 14 agents des maquettes. Sans
TNRA_MAQUETTES, rien n'est pris, mais chaque vue doit s'ouvrir sans erreur."""
from scenarios import scenario
from scenarios.rh_personnel.gestes import FICHIER, enregistrer, fiche_id, jeu, modifier

TABLEAU = "/home/rh-personnel-tableau-de-bord"
PARTOUT = [(360, 740), (740, 360), (600, 960), (800, 1280), (960, 600), (1280, 800), (1440, 900), (1920, 1080)]

MENU_REDUIT = {"tdb-08", "tdb-14", "tdb-18", "tdb-19", "tdb-20", "fichier-08", "fichier-12", "fichier-17", "fichier-22"}


def _prendre(a, nom, image, adresse, *gestes):
    """Ouvre l'adresse au format poste, joue les gestes, prend l'image."""
    a.format("poste")
    a.aller("/home")
    a.charge()
    # La souris quitte le bouton touché avant : une info-bulle restée ouverte
    # sur la page cachée fait lever Flutter lui-même au changement de format
    # (reproduit sur une application vide, en développement seulement).
    a.toucher_point(600, 34)
    # Les maquettes de 1280 ont le menu réduit, les plus larges l'ouvrent.
    a.menu(deplie=nom not in MENU_REDUIT)
    a.aller(adresse)
    a.charge()
    for geste in gestes:
        geste() if callable(geste) else a.toucher(geste)
    a.maquette(nom, image)
    if nom in MENU_REDUIT:  # les scénarios suivants comptent sur le menu ouvert
        a.format("poste")
        a.menu(deplie=True)


@scenario("le Tableau de bord contre ses maquettes", "maquette-rh-tableau", "direction", ecrit=True, ordre=10.1)
def mq1(a):
    # Les maquettes montrent quatre modifications encore sur la tablette.
    a.relais.couper()
    for cle in ("kanku", "mputu", "kasongo", "mbala"):
        modifier(a, jeu().fixe(cle))
        a.taper(f"{cle}@exemple.test", champ=4)
        enregistrer(a)
    for image in ("01", "02", "03", "04", "05", "06", "07", "08", "09", "10"):
        _prendre(a, f"tdb-{image}", f"tdb/{image}", TABLEAU)
    # En pastille, la 4e tuile restant l'ancienneté (spec, Q3).
    a.voit("4 modifications encore sur la tablette")
    a.relais.retablir()
    a.attendre(lambda: fiche_id(a, jeu().fixe("mbala"))["email"] == "mbala@exemple.test", "les envois au retour du réseau", 120)


@scenario("les listes du Tableau de bord contre leurs maquettes", "maquette-rh-tableau", "direction", ecrit=True, ordre=10.2)
def mq2(a):
    chercher = lambda mot: lambda: a.taper(mot, champ=0)  # noqa: E731
    _prendre(a, "tdb-18", "tdb/18", TABLEAU, "Qui sont-ils")
    _prendre(a, "tdb-14", "tdb/14", TABLEAU + "?onglet=liste&categorie=teacher")
    _prendre(a, "tdb-19", "tdb/19", TABLEAU, "Qui sont-ils", chercher("math"))
    _prendre(a, "tdb-20", "tdb/20", TABLEAU, "Qui sont-ils", chercher("zzzz"))
    _prendre(a, "tdb-25", "tdb/25", TABLEAU, "Qui sont-ils")


@scenario("le Fichier contre ses maquettes", "maquette-rh-fichier", "direction", ecrit=True, ordre=10.3)
def mq3(a):
    for image in ("01", "02", "03", "04", "05", "06", "07", "08", "09", "10"):
        _prendre(a, f"fichier-{image}", f"fichier/{image}", FICHIER)
    _prendre(a, "fichier-12", "fichier/12", FICHIER, "Liste")
    _prendre(a, "fichier-15", "fichier/15", FICHIER, "Liste")
    _prendre(a, "fichier-17", "fichier/17", FICHIER, "Vacataires")
    _prendre(a, "fichier-22", "fichier/22", FICHIER, lambda: a.taper("zzzz", champ=0))


@scenario("la Page agent contre ses maquettes", "maquette-rh-agent", "direction", ecrit=True, ordre=10.4)
def mq5(a):
    bokele, kalala, tshibangu = (f"{FICHIER}/{jeu().fixe(c)}" for c in ("bokele", "kalala", "tshibangu"))
    poste, pieces = "Poste & contrat", "Diplômes & pièces"
    for image in ("05", "06", "08", "12", "01"):
        _prendre(a, f"agent-{image}", f"agent/{image}", bokele)
    _prendre(a, "agent-09", "agent/09", bokele, "Adresse")
    _prendre(a, "agent-02", "agent/02", bokele, "Adresse")
    for image in ("07", "10", "13", "03"):
        _prendre(a, f"agent-{image}", f"agent/{image}", bokele, poste)
    _prendre(a, "agent-11", "agent/11", bokele, pieces)
    _prendre(a, "agent-04", "agent/04", bokele, pieces)
    _prendre(a, "agent-14", "agent/14", kalala, poste)
    _prendre(a, "agent-15", "agent/15", tshibangu, poste)
    _prendre(a, "agent-25", "agent/25", kalala, pieces)
    _prendre(a, "agent-20", "agent/20", bokele, "Modifier le profil")
    _prendre(a, "agent-21", "agent/21", kalala, "Modifier le profil", poste)


@scenario("la création contre ses maquettes", "maquette-rh-agent", "direction", ecrit=True, ordre=10.5)
def mq5_creation(a):
    _prendre(a, "agent-16", "agent/16", f"{FICHIER}/nouveau")
    _prendre(a, "agent-19", "agent/19", f"{FICHIER}/nouveau")
    _prendre(a, "agent-17", "agent/17", f"{FICHIER}/nouveau", "Continuer")


@scenario("aucun écran ne déborde, à tous les formats et en texte agrandi", "rh-formats", "direction", ecrit=True, ordre=10.6)
def mq6(a):
    agent = f"{FICHIER}/{jeu().fixe('kalala')}"
    vues = [(TABLEAU, ()), (TABLEAU, ("Qui sont-ils",)), (FICHIER, ()), (FICHIER, ("Liste",)), (f"{FICHIER}/nouveau", ("Continuer",))]
    vues += [(agent, (onglet,)) for onglet in ("Identité & contacts", "Adresse", "Poste & contrat", "Diplômes & pièces")]
    vues += [(agent, ("Modifier le profil", "Poste & contrat"))]
    ecarts = []
    for adresse, gestes in vues:
        a.format("poste")
        a.aller("/home")
        a.aller(adresse)
        a.charge()
        for geste in gestes:
            a.toucher(geste)
        for taille in PARTOUT:
            for texte in (1, 1.3):
                a.format(taille, texte)
                erreurs = a.ordre("errors")
                if erreurs != "aucune":
                    ecarts.append(f"{adresse} {gestes} {taille} ×{texte} : {erreurs[:200]}")
    a.format("poste")
    a.verifie(not ecarts, "\n".join(ecarts))
