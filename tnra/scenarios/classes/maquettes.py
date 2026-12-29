"""Classes contre ses maquettes (MQ1 à MQ11) : chaque vue est prise au format de
son image, avant toute écriture. Sans TNRA_MAQUETTES, rien n'est pris, mais
chaque vue doit s'ouvrir sans erreur. Les vues qui écrivent (19, 20, 25, 28 de
la Répartition) passent avec les écritures."""
from scenarios.classes.gestes import (LISTES, REPARTITION, TABLEAU, annee, base, classes, cycle, entrer, jeu, niveau, premiere_synchro, scenario)

DOSSIER = {TABLEAU: "TableauBord", REPARTITION: "Repartition", LISTES: "Listes"}
_deplie = [True]


def _menu(a, deplie):
    if _deplie[0] != deplie:
        a.format("poste")
        a.menu(deplie=deplie)
        _deplie[0] = deplie


def _prendre(a, page, image, *gestes, texte=1, fige=True, large=None, defile=0, **question):
    """Ouvre la page, joue les gestes, prend l'image. Au-dessus de 1100 px, les
    maquettes n'ouvrent le menu qu'à partir de 1440."""
    base(a)
    a.fermer()
    entrer(a)
    premiere_synchro(a)
    a.format("poste")
    a.aller("/home")
    a.toucher_point(600, 34)
    _menu(a, large if large is not None else image in ("09", "10"))
    a.format((1280, 1800))
    a.aller(page, **question)
    if fige:
        a.charge()
    for geste in gestes:
        geste() if callable(geste) else a.toucher(*geste) if isinstance(geste, tuple) else a.toucher(geste)
    a.maquette(f"{DOSSIER[page]}-{image}", f"{DOSSIER[page]}/{image}", texte=texte, fige=fige, defile=defile)


def _taper(a, mot):
    return lambda: a.taper(mot, champ=0)


@scenario("Tableau de bord, formats (MQ1)", "maquette-classes-tableau", "tableau", ordre=1)
def mq1(a):
    for image in ("01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "31", "34"):
        _prendre(a, TABLEAU, image)
    _prendre(a, TABLEAU, "35", texte=1.3)


@scenario("Tableau de bord, cycles, tableau et année (MQ2)", "maquette-classes-tableau", "tableau", ordre=2)
def mq2(a):
    _prendre(a, TABLEAU, "11")
    _prendre(a, TABLEAU, "12", large=True)
    bas = 760
    for image, ouvert in (("13", "primaire"), ("14", "humanites")):
        _prendre(a, TABLEAU, image, cycle=ouvert, defile=570)
    for image, niveaux in (("15", "primaire"), ("16", "cteb"), ("17", "humanites")):
        _prendre(a, TABLEAU, image, niveaux=niveaux, defile=bas)
    for image, question in (("19", {}), ("20", {"filtre": "maternelle"}), ("22", {"recherche": "ngalula"}), ("23", {"recherche": "zzz"}),
                            ("21", {"tri": "girls-desc"}), ("24", {})):
        _prendre(a, TABLEAU, image, defile=5000 if image == "24" else 1230, **question)
    _prendre(a, TABLEAU, "30", annee=annee(jeu().TABLEAU, "2025-2026"))


@scenario("Tableau de bord, fenêtres (MQ3)", "maquette-classes-tableau", "tableau", ordre=3)
def mq3(a):
    voir = ("7ème (CTEB) A", -1)
    _prendre(a, TABLEAU, "25", voir)
    _prendre(a, TABLEAU, "26", voir, ("Inactifs", -1))
    _prendre(a, TABLEAU, "28", "voir les élèves")
    _prendre(a, TABLEAU, "33", voir)


@scenario("Répartition, formats et filtres (MQ4)", "maquette-classes-repartition", "direction", ordre=1)
def mq4(a):
    for image in ("01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "35", "38"):
        _prendre(a, REPARTITION, image)
    _prendre(a, REPARTITION, "40", texte=1.3)
    for image, filtre in (("12", "Répartis"), ("13", "Classe unique"), ("14", "Tous")):
        _prendre(a, REPARTITION, image, (filtre, -1))
    _prendre(a, REPARTITION, "15", large=True)


@scenario("Répartition, un niveau (MQ5, MQ6)", "maquette-classes-repartition", "direction", ordre=2)
def mq5(a):
    m3, c7, p1, p3, sci, m1 = (niveau(c) for c in ("M3", "CTEB7", "P1", "P3", "HG-SCI-1", "M1"))
    _prendre(a, REPARTITION, "16", level=m3)
    _prendre(a, REPARTITION, "18", "Voir l'aperçu de la répartition", level=m3)
    _prendre(a, REPARTITION, "21", level=c7)
    for image in ("22", "36", "39"):
        _prendre(a, REPARTITION, image, level=p1)
    _prendre(a, REPARTITION, "23", _taper(a, "ka"), level=p1)
    _prendre(a, REPARTITION, "26", level=p3)
    _prendre(a, REPARTITION, "27", "Placer", level=p3)
    _prendre(a, REPARTITION, "29", level=sci)
    _prendre(a, REPARTITION, "30", "Rééquilibrer", level=sci)
    _prendre(a, REPARTITION, "31", "Rééquilibrer", level=p1)
    _prendre(a, REPARTITION, "34", level=m1)


@scenario("Listes, formats, accueil et recherche (MQ7)", "maquette-classes-listes", "direction", ordre=1)
def mq7(a):
    for image in ("01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "34", "38"):
        _prendre(a, LISTES, image)
    _prendre(a, LISTES, "40", texte=1.3)
    _prendre(a, LISTES, "12", large=True)
    _prendre(a, LISTES, "13", cycle=cycle("P3"))
    _prendre(a, LISTES, "14", cycle=cycle("P3"), level=niveau("P3"))
    _prendre(a, LISTES, "15", cycle=cycle("HG-SCI-1"))
    for image, mot in (("16", "kabe"), ("18", "ngoie")):
        _prendre(a, LISTES, image, _taper(a, mot))


@scenario("Listes, classe, fiche et téléchargement (MQ8, MQ9)", "maquette-classes-listes", "direction", ordre=2)
def mq8(a):
    p1 = {"class": classes("P1")[0][0]}
    for image in ("21", "35", "39"):
        _prendre(a, LISTES, image, **p1)
    _prendre(a, LISTES, "22", ("Filles", -1), **p1)
    _prendre(a, LISTES, "25", **{"class": classes("P1")[1][0]})
    _prendre(a, LISTES, "26", "KASENGA MBOMBO Grâce", **p1)
    _prendre(a, LISTES, "27", "Télécharger", **p1)
    _prendre(a, LISTES, "28", "Télécharger", ("Excel", -1), **p1)
    _prendre(a, LISTES, "29", "Télécharger", ("Feuille d'appel", -1), **p1)
    _prendre(a, LISTES, "30", "Télécharger", ("Liste d'émargement", -1), **p1)
    _prendre(a, LISTES, "31", "Télécharger tout le cycle", cycle=cycle("P3"))


@scenario("états vides (MQ10)", "maquette-classes-etats", "vide", ordre=5)
def mq10(a):
    for page, image in ((TABLEAU, "38"), (TABLEAU, "39"), (REPARTITION, "43"), (LISTES, "43")):
        _prendre(a, page, image)
