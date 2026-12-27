"""Trésorerie contre ses maquettes (MQ1 à MQ8) : chaque vue est prise au format
de son image. Sans TNRA_MAQUETTES, rien n'est pris, mais chaque vue doit
s'ouvrir sans erreur. Tout se lit sur le jeu intact, sauf
le dernier, qui clôture puis rouvre la caisse en dollars."""
import os
import uuid
from pathlib import Path

from scenarios import scenario
from scenarios.tresorerie.gestes import CLOTURE, CONFIG, TABLEAU, USD, api, clore_ailleurs, clotures, lisse, montre

PARTOUT = [(360, 740), (740, 360), (600, 960), (800, 1280), (960, 600), (1280, 800), (1440, 900), (1920, 1080)]


def _large(image):
    dossier = os.environ.get("TNRA_MAQUETTES")
    if not dossier:
        return 1440
    from PIL import Image
    return Image.open(Path(dossier) / f"{image}.jpg").width


def _prendre(a, image, adresse, *gestes, defile=0, texte=1, **question):
    """Ouvre l'adresse au format poste, joue les gestes, prend l'image."""
    a.fermer()
    a.format("poste")
    a.aller("/home")
    a.charge()
    a.toucher_point(600, 34)  # la souris quitte le bouton touché avant (info-bulle)
    a.menu(deplie=_large(image) > 1300)
    a.aller(adresse, **question)
    a.charge()
    for geste in gestes:
        geste() if callable(geste) else a.toucher(geste)
        a.charge()
    a.maquette(image.replace("/", "-"), image, defile, texte)


def _jusqua(a, texte, hauteur):
    """La maquette est défilée : amène ce texte à la hauteur où elle le montre."""
    return lambda: max(l[1] for l in a.lignes() if lisse(l[4]) == texte) - hauteur


def _fin(a):
    a.fermer()
    a.format("poste")
    a.aller("/home")
    a.menu(deplie=True)


@scenario("le Tableau de bord contre ses maquettes", "maquette-tresorerie-tableau", "promoteur", ordre=80)
def mq1(a):
    for n in range(1, 11):
        _prendre(a, f"Tableau-Bord/{n:02}", TABLEAU)
    _fin(a)


@scenario("les périodes et les rapports contre leurs maquettes", "maquette-tresorerie-tableau", "promoteur", ordre=81)
def mq2(a):
    libre = {"evolution": "custom", "evolution-du": "2026-09-23", "evolution-au": "2026-10-22"}
    for rang, geste in enumerate(("Aujourd'hui", "Cette semaine", "Ce mois", "Cette année", None)):
        for premiere in (11, 16):
            # À 360, les périodes se touchent aussi : même geste au format poste.
            image = f"Tableau-Bord/{premiere + rang:02}"
            _prendre(a, image, TABLEAU, *([geste] if geste else []),
                     defile=_jusqua(a, "Évolution des caisses", 224 if premiere == 11 else 105),
                     **({} if geste else libre))
    rapports = {"onglet": "rapports"}
    for image in ("21", "22", "23", "26"):
        _prendre(a, f"Tableau-Bord/{image}", TABLEAU, **rapports)
    for image in ("24", "27"):
        _prendre(a, f"Tableau-Bord/{image}", TABLEAU, "Hebdomadaires",
                 defile=_jusqua(a, "Rapports de caisse", 281) if image == "27" else 0, **rapports)
    for image in ("25", "28"):
        _prendre(a, f"Tableau-Bord/{image}", TABLEAU, lambda: a.toucher("Période", -1), "Générer le rapport",
                 defile=_jusqua(a, "Rapports de caisse", 306) if image == "28" else 0, **rapports)
    # Le premier rapport de la liste : celui d'aujourd'hui, encore provisoire.
    for images, bouton in ((("29", "32"), "PDF"), (("30", "33"), "XLS")):
        for image in images:
            _prendre(a, f"Tableau-Bord/{image}", TABLEAU, bouton, lambda: montre(a, "Rapport provisoire"), **rapports)
    _prendre(a, "Tableau-Bord/35", TABLEAU, texte=1.3)
    _fin(a)


@scenario("la Clôture contre ses maquettes", "maquette-tresorerie-cloture", "promoteur", ordre=82)
def mq3(a):
    for n in range(1, 12):
        _prendre(a, f"Cloture-Caisse/{n:02}", CLOTURE)
    _fin(a)


@scenario("les cas de la journée contre leurs maquettes", "maquette-tresorerie-cloture", "promoteur", ordre=83)
def mq4(a):
    _prendre(a, "Cloture-Caisse/14", CLOTURE, "Voir le détail")
    _prendre(a, "Cloture-Caisse/20", CLOTURE, "Voir le détail", defile=_jusqua(a, "Masquer le détail", 397))
    for image, hauteur in (("15", 288), ("21", 131)):
        _prendre(a, f"Cloture-Caisse/{image}", CLOTURE, "Voir et confirmer",
                 defile=_jusqua(a, "Masquer le détail", hauteur))
    _prendre(a, "Cloture-Caisse/38", CLOTURE, texte=1.3)
    for image, jour in (("18", "2026-10-21"), ("24", "2026-10-21"), ("19", "2026-10-15"), ("25", "2026-10-15")):
        _prendre(a, f"Cloture-Caisse/{image}", CLOTURE, jour=jour,
                 defile=_jusqua(a, "Jour", 291) if image in ("24", "25") else 0)
    for images, gestes in ((("26", "30"), ()), (("27", "31"), ("Oui, c'est juste",)),
                           (("28", "32"), ("Non, il y a une différence", lambda: a.taper("4790", champ=0),
                                         lambda: a.taper("Erreur de rendu de monnaie sur deux paiements", champ=1)))):
        for image in images:
            _prendre(a, f"Cloture-Caisse/{image}", CLOTURE, "Clôturer la caisse", *gestes)
    for image in ("34", "36"):
        _prendre(a, f"Cloture-Caisse/{image}", CLOTURE, vue="semaine")
    for image in ("35", "37"):
        _prendre(a, f"Cloture-Caisse/{image}", CLOTURE, vue="mois")
    _fin(a)


@scenario("la Configuration contre ses maquettes", "maquette-tresorerie-configuration", "promoteur", ordre=84)
def mq6(a):
    for n in range(1, 11):
        _prendre(a, f"Configuration/{n:02}", CONFIG)
    ajuster = "Ajuster le montant détenu"
    for image in ("14", "17"):
        _prendre(a, f"Configuration/{image}", CONFIG, ajuster, lambda: a.taper("4900", champ=0),
                 lambda: a.taper("Recomptage de la caisse", champ=1))
    _prendre(a, "Configuration/11", CONFIG, ajuster, "Par billetage",
             *(lambda rang=rang, n=n: a.taper(n, champ=rang) for rang, n in enumerate(("40", "15", "10"))))
    _prendre(a, "Configuration/20", CONFIG, texte=1.3)
    _fin(a)


@scenario("la seule caisse en dollars contre sa maquette", "maquette-tresorerie-configuration", "usdseul", ordre=85)
def mq6_une(a):
    for image in ("12", "13"):
        _prendre(a, f"Configuration/{image}", CONFIG)
    for image in ("16", "19"):
        _prendre(a, f"Configuration/{image}", CONFIG, "Nouvelle caisse", lambda: a.taper("2760000", champ=1))
    _fin(a)


@scenario("les états contre leurs maquettes", "maquette-tresorerie-etats", "caissiere", ordre=86)
def mq7(a):
    pages = (("Tableau-Bord", 39, TABLEAU, "/treasury/overview"), ("Cloture-Caisse", 42, CLOTURE, "/treasury/days/"),
             ("Configuration", 24, CONFIG, r"/treasury/cash-registers$"))
    for dossier, premiere, page, chemin in pages:
        for rang, code in ((2, 403), (3, 500)):
            a.relais.repondre(code, chemin, fois=6)
            _prendre(a, f"{dossier}/{premiere + rang}", page)
            a.relais.retablir()
    for dossier, _, page, _c in pages:
        _prendre(a, f"{dossier}/{ {'Tableau-Bord': 43, 'Cloture-Caisse': 46, 'Configuration': 28}[dossier] }", page)
    a.relais.couper()
    try:
        for dossier, large, etroit, page in (("Tableau-Bord", 43, 44, TABLEAU), ("Cloture-Caisse", 46, 47, CLOTURE),
                                             ("Configuration", 28, 29, CONFIG)):
            for image in (large, etroit):
                _prendre(a, f"{dossier}/{image}", page, lambda: montre(a, "Hors ligne"))
    finally:
        a.relais.retablir()
    _fin(a)


@scenario("chargement, session expirée et réseau contre leurs maquettes", "maquette-tresorerie-etats", "caissiere", ordre=86.5)
def mq7_attentes(a):
    for dossier, chargement, expiree, page, chemin in (
            ("Tableau-Bord", (36, 37), 40, TABLEAU, "/treasury/overview"),
            ("Cloture-Caisse", (39, 40), 43, CLOTURE, "/treasury/days/"),
            ("Configuration", (21, 22), 25, CONFIG, r"/treasury/cash-registers$")):
        a.relais.repondre(401, chemin, fois=6)
        _prendre(a, f"{dossier}/{expiree}", page, lambda: montre(a, "Se reconnecter"))
        a.relais.retablir()
        a.fermer()
        a.format("poste")
        a.aller("/home")
        a.menu(deplie=False)
        a.relais.retenir(chemin)
        try:
            a.aller(page)
            a.attendre(lambda: a.ordre("skeletons") != "0", "le chargement")
            for image in chargement:
                a.maquette(f"{dossier}-{image}", f"{dossier}/{image}", fige=False)
        finally:
            a.relais.retablir()
        a.charge()
    # Une journée jamais lue n'a pas de photo : c'est la panne de réseau.
    a.relais.couper()
    try:
        _prendre(a, "Cloture-Caisse/42", CLOTURE, lambda: montre(a, "Pas de connexion"), jour="2026-10-13")
    finally:
        a.relais.retablir()
    _fin(a)


@scenario("le préfet et l'école vide contre leurs maquettes", "maquette-tresorerie-etats", "prefet", ordre=87)
def mq7_prefet(a):
    for image, page in (("Tableau-Bord/45", TABLEAU), ("Cloture-Caisse/48", CLOTURE), ("Configuration/30", CONFIG)):
        _prendre(a, image, page)
    _fin(a)


@scenario("l'école sans caisse contre ses maquettes", "maquette-tresorerie-etats", "sanscaisse", ordre=88)
def mq7_vide(a):
    for image, page in (("Tableau-Bord/38", TABLEAU), ("Cloture-Caisse/41", CLOTURE), ("Configuration/23", CONFIG)):
        _prendre(a, image, page)
    _fin(a)


@scenario("aucun écran ne déborde, à tous les formats et en texte agrandi", "tresorerie-formats", "promoteur", ordre=89)
def mq8(a):
    vues = [(TABLEAU, {}, ()), (TABLEAU, {"onglet": "rapports"}, ()), (CLOTURE, {}, ()), (CLOTURE, {}, ("Voir le détail",)),
            (CLOTURE, {"jour": "2026-10-15"}, ()), (CLOTURE, {"vue": "semaine"}, ()), (CLOTURE, {"vue": "mois"}, ()),
            (CLOTURE, {}, ("Clôturer la caisse", "Non, il y a une différence")), (CONFIG, {}, ()),
            (CONFIG, {}, ("Ajuster le montant détenu", "Par billetage")), (CONFIG, {}, ("Modifier les signataires",))]
    ecarts = []
    for adresse, question, gestes in vues:
        a.fermer()
        a.format("poste")
        a.aller("/home")
        a.aller(adresse, **question)
        a.charge()
        for geste in gestes:
            a.toucher(geste)
            a.charge()
        for taille in PARTOUT:
            for texte in (1, 1.3):
                a.format(taille, texte)
                erreurs = a.ordre("errors")
                if erreurs != "aucune":
                    ecarts.append(f"{adresse} {question} {gestes} {taille} ×{texte} : {erreurs[:200]}")
    _fin(a)
    a.verifie(not ecarts, "\n".join(ecarts))


@scenario("la caisse clôturée, avec et sans écart, contre ses maquettes", "maquette-tresorerie-cloture", "promoteur",
          ecrit=True, ordre=15)
def mq4_close(a):
    clore_ailleurs(USD)
    _prendre(a, "Cloture-Caisse/12", CLOTURE, defile=_jusqua(a, "Journalier", 108))
    for image in ("29", "33"):
        _prendre(a, f"Cloture-Caisse/{image}", CLOTURE, "Rouvrir la journée",
                 lambda: a.taper("Paiement saisi sur la mauvaise caisse", champ=0))
    _rouvrir(a)
    clore_ailleurs(USD, manque=3000, pourquoi="Erreur de rendu de monnaie sur deux paiements")
    for image in ("17", "23"):
        _prendre(a, f"Cloture-Caisse/{image}", CLOTURE,
                 defile=_jusqua(a, "RESTE DÉCLARÉ À LA CLÔTURE", 311) if image == "23" else 0)
    _rouvrir(a)
    _fin(a)


def _rouvrir(a):
    code, corps = api("POST", f"/treasury/closures/{clotures(a, USD)[0]['id']}/reopening",
                      {"id": str(uuid.uuid4()), "reason": "Retour à la journée ouverte"}, "PROMOTEUR")
    a.verifie(code == 200, f"Réouverture : {code} {corps}")
