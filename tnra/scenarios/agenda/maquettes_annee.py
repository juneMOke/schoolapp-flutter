"""Le calendrier d'une année contre ses maquettes (MQ3 à MQ6, texte ×1,3,
squelette, hors ligne), le dimanche 27 décembre 2026. Sans TNRA_MAQUETTES,
chaque vue doit seulement s'ouvrir sans erreur. Les images 43 à 48 montrent
des mouvements : elles ne se comparent pas. La 29 (une date tapée hors de
l'année) ne se reproduit pas : le sélecteur de l'application la refuse, et le
message se vérifie en AN22."""
from datetime import date

from scenarios.agenda.annee import SUIVANT, _dater, _touche
from scenarios.agenda.gestes import couper_reseau, rendre_reseau, CALENDRIERS, etats, montre, prendre, scene

PAGE, QUI, DOSSIER = "maquette-agenda-annee", "direction", "Annee"
ANNEE, ARCHIVE = "2026-2027", "2025-2026"
MOTIF = r"GET .*/sync/calendar/"


def _vue(a, images, *gestes, texte=1, fige=True, **question):
    question = {"annee": ANNEE, **question}
    for image in images.split():
        prendre(a, DOSSIER, CALENDRIERS, image, *gestes, texte=texte, fige=fige, **question)


@scene("A", "le calendrier d'une année aux dix formats", PAGE, QUI, ordre=10)
def mq3(a):
    _vue(a, "01 02 03 04 05 06 07 08 09 10")
    _vue(a, "40", texte=1.3)


@scene("A", "les vues, les filtres et l'agenda du téléphone", PAGE, QUI, ordre=11)
def mq4(a):
    _vue(a, "11")
    _vue(a, "12 22", vue="year")
    _vue(a, "13", mois="2027-02")
    _vue(a, "14", vue="list")
    _vue(a, "15", mois="2027-01")
    _vue(a, "16", lambda: _touche(a, "Examens du 1er semestre", -1))
    _vue(a, "17", mois="2027-02", source="national")
    _vue(a, "18", mois="2027-02", masquees="PERIOD,PUBLIC_HOLIDAY")
    _vue(a, "19 20")
    _vue(a, "21", jour="2026-12-28")


@scene("A", "les événements et l'impression", PAGE, QUI, ordre=12)
def mq5(a):
    def titre(texte):
        return lambda: _touche(a, texte, -1)

    def ajout(debut, fin):
        def saisir():
            a.toucher("Ajouter", 0)
            montre(a, "Ajouter un événement", "Intitulé")
            a.taper("Journée pédagogique", champ=0)
            _dater(a, "Du", debut)
            _dater(a, "Au (inclus)", fin)
        return saisir
    _vue(a, "23", titre("Vacances de Noël et Nouvel An"), mois="2027-01")
    _vue(a, "30", titre("Examens du 1er semestre"), telephone=True)
    _vue(a, "24", titre("Interrogations de la P2"))
    _vue(a, "25", titre("Interrogations de la P2"), "Modifier")
    _vue(a, "26", titre("Interrogations de la P2"), "Supprimer")
    _vue(a, "27", lambda: a.toucher("Ajouter", 0))
    _vue(a, "28", ajout(date(2026, 12, 31), date(2027, 1, 2)))
    _vue(a, "31", "Imprimer", fige=False)


@scene("A", "le brouillon, l'archive et la publication bloquée", PAGE, QUI, ordre=13)
def mq6(a):
    _vue(a, "32", annee=SUIVANT)
    _vue(a, "33", "Les passer en revue", annee=SUIVANT)
    _vue(a, "34", "Les passer en revue", lambda: _touche(a, "Journée pédagogique — pas de cours"), annee=SUIVANT)
    _vue(a, "35", "Publier", annee=SUIVANT)
    _vue(a, "36", annee=ARCHIVE)
    couper_reseau(a)
    try:
        _vue(a, "42", lambda: montre(a, "Hors ligne.", delai=90), fige=False, annee=SUIVANT)
    finally:
        rendre_reseau(a)


@scene("A", "le conseiller pédagogique", PAGE, "cp", ordre=14)
def mq6_cp(a):
    _vue(a, "37")
    _vue(a, "38", lambda: a.toucher("Ajouter", 0))


@scene("A", "l'enseignant", PAGE, "enseignant", ordre=15)
def mq6_enseignant(a):
    _vue(a, "39")


@scene("A", "l'ouverture avant toute donnée", PAGE, "vide", ordre=1)
def mq6_ouverture(a):
    etats(a, DOSSIER, CALENDRIERS, MOTIF, chargement=("41",), annee=ANNEE)
