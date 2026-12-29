"""Calendriers scolaires contre ses maquettes (MQ1, MQ2, MQ10, MQ11), le
dimanche 27 décembre 2026. Sans TNRA_MAQUETTES, chaque vue doit seulement
s'ouvrir sans erreur."""
from scenarios.agenda.gestes import couper_reseau, rendre_reseau, CALENDRIERS, etats, prendre, scene

PAGE, QUI, DOSSIER = "maquette-agenda-calendriers", "direction", "Calendriers"
MOTIF = r"GET .*/sync/calendar/calendars"


def _vue(a, images, *gestes, **options):
    for image in images.split():
        prendre(a, DOSSIER, CALENDRIERS, image, *gestes, **options)


@scene("A", "Calendriers scolaires contre ses maquettes", PAGE, QUI, ordre=2)
def mq1(a):
    _vue(a, "01 02 03 04 05 06 07 08 09 10")
    _vue(a, "12", "Afficher")
    _vue(a, "24", texte=1.3)


@scene("A", "les rendez-vous et la création contre leurs maquettes", PAGE, QUI, ordre=3)
def mq2(a):
    _vue(a, "15", lambda: a.toucher("Vacances de Noël et Nouvel An", -1))
    _vue(a, "16", "EN CE MOMENT")
    _vue(a, "17", "EN CE MOMENT", telephone=True)
    couper_reseau(a)
    try:
        _vue(a, "29", fige=False)
    finally:
        rendre_reseau(a)


@scene("A", "le conseiller pédagogique contre sa maquette", PAGE, "cp", ordre=4)
def mq2_cp(a):
    _vue(a, "22")


@scene("A", "l'enseignant contre sa maquette", PAGE, "enseignant", ordre=5)
def mq2_enseignant(a):
    _vue(a, "23")


@scene("A", "l'école vide contre ses maquettes", PAGE, "vide", ordre=6)
def mq10_vide(a):
    _vue(a, "27 28")
    # Seules l'année en cours et la suivante se créent : ici, les deux sont libres.
    _vue(a, "18", "Nouveau calendrier")
    _vue(a, "19", "Nouveau calendrier", "Continuer")


@scene("A", "les états d'une première ouverture contre leurs maquettes", PAGE, "vide", ordre=1)
def mq10_etats(a):
    """Une école sans calendrier sur l'appareil : rien ne cache l'erreur."""
    etats(a, DOSSIER, CALENDRIERS, MOTIF, chargement=("25", "26"), erreurs=((403, "32"), (500, "33")))
    couper_reseau(a)
    try:
        _vue(a, "30", fige=False)
    finally:
        rendre_reseau(a)
