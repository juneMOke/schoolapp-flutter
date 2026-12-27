"""RH · Présences contre ses maquettes (MQ1 à MQ9), le vendredi 4 septembre avant
tout pointage : chaque vue est prise au format de son image. Sans
TNRA_MAQUETTES, rien n'est pris, mais chaque vue doit s'ouvrir sans erreur."""
from scenarios.rh_presences.gestes import (AUJOURDHUI, FICHE, RECAP, REGISTRE, TABLEAU, _quitter, a_l_heure, jeu,
                                           nom, scene, sur_la_ligne)

QUI = "direction"
DOSSIER = {TABLEAU: "Tableau-Bord", REGISTRE: "Registre-Jour", FICHE: "Fiche-Individuelle", RECAP: "Recap-Paie"}
FORMATS = ("01", "02", "03", "04", "05", "06", "07", "08", "09", "10")
_deplie = [True]


def _menu(a, deplie):
    if _deplie[0] != deplie:
        a.format("poste")
        a.menu(deplie=deplie)
        _deplie[0] = deplie


def _prendre(a, page, image, *gestes, texte=1, fige=True, **question):
    """Ouvre la page, joue les gestes, prend l'image. Au-dessus de 1100 px, les
    maquettes n'ouvrent le menu qu'à partir de 1440."""
    a.fermer()
    a.format("poste")
    a.aller("/home")
    _quitter(a)
    a.toucher_point(600, 34)
    _menu(a, image in ("09", "10"))
    a.format((1280, 1600))
    a.aller(page, **question)
    if fige:
        a.charge()
    for geste in gestes:
        geste() if callable(geste) else a.toucher(geste)
    a.maquette(f"{DOSSIER[page]}-{image}", f"{DOSSIER[page]}/{image}", texte=texte, fige=fige)


def _chercher(a, mot):
    return lambda: a.taper(mot, champ=0)


def _etats(a, page, images, motif):
    """Chargement (poste, téléphone), pas de connexion, accès refusé, erreur."""
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    chargement, chargement_tel, refuse, erreur = images
    try:
        for image in (chargement, chargement_tel):
            a.relais.retenir(motif)
            _prendre(a, page, image, fige=False)
            a.relais.retablir()
        for code, image in ((403, refuse), (500, erreur)):
            a.relais.repondre(code, motif, fois=30)
            _prendre(a, page, image)
            a.relais.retablir()
    finally:
        a.relais.retablir()


@scene("A", "le Tableau de bord contre ses maquettes", "maquette-presences-tableau", QUI, ordre=1)
def mq1(a):
    for image in FORMATS:
        _prendre(a, TABLEAU, image)
    for image, periode in (("12", "today"), ("13", "week"), ("14", "year")):
        _prendre(a, TABLEAU, image, periode=periode)
    _prendre(a, TABLEAU, "15", periode="custom", du="2026-09-01", au="2026-09-04")
    _prendre(a, TABLEAU, "18", vue="agents")
    _prendre(a, TABLEAU, "19", _chercher(a, "kal"), vue="agents")
    _prendre(a, TABLEAU, "20", _chercher(a, "zzz"), vue="agents")
    _prendre(a, TABLEAU, "22", vue="agents")
    _prendre(a, TABLEAU, "25", vue="agents", agent=jeu().rh.fixe("bokele"))
    _prendre(a, TABLEAU, "28", texte=1.3)
    _etats(a, TABLEAU, ("29", "30", "35", "36"), r"GET .*/hr/attendance-stats")


@scene("A", "le Registre contre ses maquettes", "maquette-presences-registre", QUI, ordre=2)
def mq2_mq3(a):
    a_l_heure(AUJOURDHUI, "07:16")  # la compilation et les premières prises ont pris du temps
    for image in FORMATS:
        _prendre(a, REGISTRE, image)
    _prendre(a, REGISTRE, "18", "Administratif")
    _prendre(a, REGISTRE, "19", _chercher(a, "kal"))
    _prendre(a, REGISTRE, "20", _chercher(a, "zzz"))
    _prendre(a, REGISTRE, "21", vue="list")
    _prendre(a, REGISTRE, "22", "À pointer", vue="list")
    _prendre(a, REGISTRE, "14", lambda: sur_la_ligne(a, nom("bokele"), "Absent"))
    _prendre(a, REGISTRE, "15", lambda: sur_la_ligne(a, nom("bokele"), "Absent"), "Maladie")
    _prendre(a, REGISTRE, "25", lambda: sur_la_ligne(a, nom("mbuyi"), "07:14"), vue="list")
    _prendre(a, REGISTRE, "27", lambda: a.toucher("Début 07:30 · tolérance 10 min"))
    _prendre(a, REGISTRE, "28", jour="2026-09-03")
    _prendre(a, REGISTRE, "29", "Valider le rapport")
    _prendre(a, REGISTRE, "34")
    _prendre(a, REGISTRE, "35", lambda: (a.format((360, 740)), a.toucher("Arrivés")))
    _prendre(a, REGISTRE, "36", vue="list")
    _prendre(a, REGISTRE, "38", texte=1.3)


@scene("A", "la Fiche contre ses maquettes", "maquette-presences-fiche", QUI, ordre=3)
def mq4_mq5(a):
    bokele = jeu().rh.fixe("bokele")
    for image in FORMATS:
        _prendre(a, FICHE, image)
    _prendre(a, FICHE, "12", vue="an")
    _prendre(a, FICHE, "15", tri="rate")
    _prendre(a, FICHE, "16", tri="late")
    _prendre(a, FICHE, "17", "Enseignant")
    _prendre(a, FICHE, "18", _chercher(a, "kal"))
    _prendre(a, FICHE, "19", _chercher(a, "zzz"))
    _prendre(a, FICHE, "22", vue="an")
    for image in ("23", "24", "30"):
        _prendre(a, FICHE, image, agent=bokele)
    _prendre(a, FICHE, "25", "Année", agent=bokele)
    _prendre(a, FICHE, "28", lambda: a.toucher("Justifier", -1), agent=bokele)
    _prendre(a, FICHE, "31", texte=1.3)
    _etats(a, FICHE, ("32", "33", "38", "39"), r"GET .*/hr/attendance-stats")


@scene("A", "le Récapitulatif contre ses maquettes", "maquette-presences-recap", QUI, ordre=4)
def mq6_mq7(a):
    for image in FORMATS:
        _prendre(a, RECAP, image)
    _prendre(a, RECAP, "23", contrat="vacataire")
    _prendre(a, RECAP, "24", retenue="1")
    _prendre(a, RECAP, "26", _chercher(a, "kal"))
    _prendre(a, RECAP, "27", _chercher(a, "zzz"))
    _prendre(a, RECAP, "28", agent=jeu().rh.fixe("bokele"))
    _prendre(a, RECAP, "31")
    _prendre(a, RECAP, "35", texte=1.3)
    _etats(a, RECAP, ("36", "37", "42", "43"), r"GET .*/hr/attendance-stats")


@scene("A", "les pages d'une école sans agent contre leurs maquettes", "maquette-presences-vide", "vide", ordre=5)
def mq8_vide(a):
    for page, poste, telephone in ((TABLEAU, "31", "32"), (REGISTRE, "41", "42"), (FICHE, "34", "35"),
                                   (RECAP, "38", "39")):
        for image in (poste, telephone):
            _prendre(a, page, image)
    _menu(a, True)
