"""Emploi du temps contre ses maquettes (MQ7 à MQ10, MQ11), le dimanche 27
décembre 2026. Sans TNRA_MAQUETTES, chaque vue doit seulement s'ouvrir sans
erreur. Les brouillons ouverts ici se referment aussitôt."""
from scenarios.agenda.gestes import couper_reseau, rendre_reseau, HORAIRE, classe, lit, montre, prendre, scene
from scenarios.agenda.horaire import A7, B8, C7, MOTIF, abandonner, point, premiere_fois

PAGE, QUI, DOSSIER = "maquette-agenda-emploi-du-temps", "direction", "EmploiDuTemps"


def _vue(a, images, *gestes, nom=A7, **options):
    for image in images.split():
        prendre(a, DOSSIER, HORAIRE, image, *gestes, classe=classe(nom), **options)


@scene("A", "l'emploi du temps contre ses maquettes, format par format", PAGE, QUI, ordre=10)
def mq7(a):
    _vue(a, "01 02 03 04 05 06 07 08 09 10")
    _vue(a, "34", texte=1.3)


@scene("A", "consulter, contre les maquettes", PAGE, QUI, ordre=11)
def mq8(a):
    _vue(a, "11 20")
    _vue(a, "12 21", vue="day")
    _vue(a, "13", semaine="2026-12-21")
    _vue(a, "14", semaine="2027-01-18")
    _vue(a, "15", lambda: a.toucher_point(*point(a, "FRI", "07:30")))
    _vue(a, "16", lambda: a.toucher("Langues", -1), defile=3000)
    _vue(a, "17", lambda: a.taper("8", champ=0))

    def imprimer():
        a.toucher("Imprimer", 0)
        a.attendre(lambda: [t.strip() for t in lit(a)].count("Imprimer") > 1, "l'aperçu avant impression", 90)
    _vue(a, "18", imprimer)
    _vue(a, "19", "Copier…")
    _vue(a, "22", lambda: a.toucher_point(*point(a, "MON", "07:30")))


@scene("A", "construire, contre les maquettes", PAGE, QUI, ecrit=True, ordre=5)
def mq9(a):
    """Des écritures, mais avant toutes les autres : la 8e CTEB B garde ses 18 h."""
    _vue(a, "25 33", nom=B8)
    _vue(a, "26", lambda: a.toucher_point(*point(a, "TUE", "07:30")), nom=B8)
    _vue(a, "27", lambda: a.toucher_point(*point(a, "MON", "07:30")), nom=B8)
    _vue(a, "28", lambda: a.toucher("Publier", -1), nom=B8)
    _vue(a, "30", "Abandonner", nom=B8)
    _vue(a, "31", nom=C7)
    _vue(a, "32", "Copier d'une autre classe", nom=C7)
    try:
        _vue(a, "23", "Modifier")

        def liberer():
            a.toucher_point(*point(a, "MON", "07:30"))
            a.toucher("Libérer le créneau")
            montre(a, "29 h placées sur 30 h")
        _vue(a, "24", liberer)
        couper_reseau(a)
        try:
            _vue(a, "39", lambda: montre(a, "Hors ligne. Vos modifications", delai=90), fige=False)
        finally:
            rendre_reseau(a)
    finally:
        abandonner(a, A7)


@scene("A", "l'emploi du temps publié contre sa maquette", PAGE, QUI, ecrit=True, ordre=90)
def mq9_publie(a):
    """Après ET17 : la 8e CTEB B vient d'être publiée."""
    _vue(a, "29", nom=B8)


@scene("A", "hors ligne en consultation, contre sa maquette", PAGE, QUI, ordre=12)
def mq10_hors_ligne(a):
    couper_reseau(a)
    try:
        _vue(a, "38", lambda: montre(a, "Hors ligne. Vous voyez la version enregistrée", delai=90), fige=False)
    finally:
        rendre_reseau(a)


@scene("A", "sans programme, contre sa maquette", PAGE, "vide", ecrit=True, ordre=91)
def mq10_sans_programme(a):
    """Après ET24 : l'école vide a ses créneaux, toujours pas de cours."""
    prendre(a, DOSSIER, HORAIRE, "37")


@scene("A", "les états d'une première ouverture contre leurs maquettes", PAGE, QUI, ordre=13)
def mq10_etats(a):
    """Chaque état demande un appareil neuf : une copie locale le cacherait."""
    for images, panne in (("35 36", lambda: a.relais.retenir(MOTIF)), ("40", lambda: a.relais.perdre_reponse(MOTIF, fois=500)),
                          ("41", lambda: a.relais.repondre(401, MOTIF, fois=500)), ("42", lambda: a.relais.repondre(403, MOTIF, fois=500)),
                          ("43", lambda: a.relais.repondre(500, MOTIF, fois=500))):
        with premiere_fois(a, panne):
            for image in images.split():
                prendre(a, DOSSIER, HORAIRE, image, fige=image not in ("35", "36"))
