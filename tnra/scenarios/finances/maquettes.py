"""MQ : chaque vue prise au format de sa maquette (TNRA_MAQUETTES). Sans ce dossier, chaque vue doit seulement
s'ouvrir sans erreur. Tout se lit sur le jeu intact, avant les scénarios qui écrivent."""
import os
import time
from pathlib import Path

from scenarios import scenario
from scenarios.finances.gestes import FRAIS, GUICHET, JOURNAL, STATS, TDB, crayon, demander, lisse, montre, nomme, ouvrir, salle, toucher, vu

JOSUE = "Banza Kasongo Josué"


def _large(image):
    dossier = os.environ.get("TNRA_MAQUETTES")
    if not dossier:
        return 1440
    from PIL import Image
    return Image.open(Path(dossier) / f"{image}.jpg").width


def _prendre(a, page, attendu, images, *gestes, texte=1, **question):
    """L'adresse ouverte au format poste, les gestes, puis l'image à son format."""
    for image in images.split():
        ouvrir(a, page, attendu, **question)
        a.menu(_large(image) >= 1440)
        for geste in gestes:
            geste() if callable(geste) else toucher(a, geste)
            a.charge()
        a.maquette(image.replace("/", "-").lower(), image, texte=texte, souris=(3, 3))
        a.fermer()
    a.format("poste")


def _serie(dossier, *numeros):
    return " ".join(f"{dossier}/{n:02}" for n in numeros)


def _en_panne(a, image, code, page, motif, texte, **question):
    """L'écran ouvert à froid sur une lecture refusée, retenue ou coupée."""
    a.fermer()
    a.format("poste")
    a.aller("/home")
    a.menu(_large(image) >= 1440)
    try:
        if code == "charge":
            a.relais.retenir(motif)
        elif code:
            a.relais.repondre(code, motif, fois=30)
        else:
            a.relais.couper()
        a.aller(page, **question)
        if texte:
            montre(a, texte)
        a.maquette(image.replace("/", "-").lower(), image, fige=code != "charge")
    finally:
        a.aller("/home")            # avant de rétablir : une lecture réussie laisserait une photo hors ligne
        a.relais.retablir()
        a.fermer()
        a.format("poste")


# ── Tableau de bord ──
T = "Tableau_de_bord"


@scenario("les états à froid du tableau de bord contre leurs maquettes", "maquette-finances-tableau", "caisse", ordre=5)
def mqt0(a):
    a.installer(f"froid-{int(time.time())}")     # l'école, lue une fois, garde sa photo sur la tablette
    a.connexion("caisse")
    for image, code, texte in ((29, None, "Pas de connexion"), (31, 403, "Accès refusé"), (32, 500, "Réessayer"),
                               (25, "charge", None), (26, "charge", None), (30, 401, "Session expirée")):
        _en_panne(a, f"{T}/{image}", code, TDB, STATS, texte)


@scenario("le tableau de bord contre ses maquettes", "maquette-finances-tableau", "direction", ordre=80)
def mqt1(a):
    _prendre(a, TDB, "Argent encaissé", _serie(T, *range(1, 11)))
    _prendre(a, TDB, "Argent encaissé", f"{T}/11", periode="aujourdhui")
    _prendre(a, TDB, "Argent encaissé", f"{T}/12", periode="mois")
    _prendre(a, TDB, "Argent encaissé", f"{T}/13", periode="periode", du="2026-08-24", au="2026-09-05")
    _prendre(a, TDB, "Argent encaissé", f"{T}/24", texte=1.3)


@scenario("le journal et la fiche contre leurs maquettes", "maquette-finances-journal", "direction", ordre=81)
def mqt2(a):
    jour = {"onglet": "journal", "periode": "aujourdhui"}
    _prendre(a, TDB, "Rechercher", _serie(T, 14, 22), **jour)
    _prendre(a, TDB, "Rechercher", f"{T}/15", onglet="journal", statut="annules")
    _prendre(a, TDB, "Rechercher", f"{T}/16", recherche="zzz", **jour)
    fiche = lambda nom: lambda: (toucher(a, nom), montre(a, "Détail du paiement", "Répartition par frais"))  # noqa: E731
    _prendre(a, TDB, "Rechercher", _serie(T, 18, 23), fiche("Ngoy Wembo Merveille"), **jour)
    _prendre(a, TDB, "Rechercher", f"{T}/19", fiche("Ngoy Wembo Merveille"), "Annuler le versement", **jour)
    _prendre(a, TDB, "Rechercher", f"{T}/20", fiche("Ngoy Wembo Merveille"), lambda: toucher(a, "Corriger", exact=True), **jour)
    _prendre(a, TDB, "Rechercher", f"{T}/21", fiche("Kalonji Wembo Michel"), statut="annules", **jour)


@scenario("l'école sans versement contre ses maquettes", "maquette-finances-tableau", "vide", ordre=82)
def mqt3(a):
    _prendre(a, TDB, "Aucun encaissement", _serie(T, 27, 28))


# ── Encaissement ──
E = "Encaissement"


@scenario("l'encaissement contre ses maquettes", "maquette-finances-guichet", "direction", ordre=83)
def mqe1(a):
    titre = "Encaisser un parent"
    _, primaire, _ = salle("P1")
    classe = {"cycle": primaire, "classe": salle("P1")[0]}
    _prendre(a, GUICHET, titre, _serie(E, *range(1, 11)))
    _prendre(a, GUICHET, titre, f"{E}/11", cycle=primaire)
    _prendre(a, GUICHET, titre, _serie(E, 12, 23), **classe)
    _prendre(a, GUICHET, titre, f"{E}/26", texte=1.3, **classe)
    _prendre(a, GUICHET, titre, f"{E}/13", lambda: a.taper("kabongo", champ=0), lambda: montre(a, "élèves trouvés"))
    _prendre(a, GUICHET, titre, f"{E}/14", lambda: a.taper("zzz", champ=0), lambda: montre(a, "Aucun élève ne correspond"))


@scenario("le guichet d'une école sans élève contre ses maquettes", "maquette-finances-guichet", "vide", ordre=82)
def mqe3(a):
    """Les maquettes 27-28 et 31-34 (attente, panne du serveur) n'ont pas lieu d'être : le guichet lit la tablette."""
    _prendre(a, GUICHET, "Quel élève encaissez-vous ?", _serie(E, 29, 30))


@scenario("le compte et l'encaissement d'un élève contre leurs maquettes", "maquette-finances-guichet", "direction", ordre=84)
def mqe2(a):
    fiche = f"{GUICHET}/compte/{nomme(JOSUE)['id']}"
    _prendre(a, fiche, "Où en est", _serie(E, 15, 24))
    page, titre, retards = f"{fiche}/encaisser", "Que paie le parent ?", {"cocher": "retards"}
    _prendre(a, page, titre, _serie(E, 16, 25), **retards)
    _prendre(a, page, titre, f"{E}/17", "FC · Francs", **retards)
    _prendre(a, page, titre, f"{E}/18")
    _prendre(a, page, titre, f"{E}/19", lambda: a.format((1280, 800)), "Aucun payeur · facultatif", **retards)
    confirmer = lambda: (demander(a), montre(a, "Confirmer l'encaissement"))  # noqa: E731
    _prendre(a, page, titre, f"{E}/20", confirmer, **retards)
    _prendre(a, page, titre, f"{E}/22", lambda: a.toucher_point(*_croix(a)), lambda: montre(a, "Abandonner cet encaissement ?"), **retards)


def _croix(a):
    """La croix du bandeau : le bouton n'a pas de texte, il est à gauche de l'élève."""
    x, y, _, h, _ = next(l for l in a.lignes() if vu_dans(l[4], "Encaisser un paiement · espèces"))
    return x - 90, y + 24


def vu_dans(texte, cherche):
    return lisse(cherche).casefold() in lisse(texte).casefold()


# ── Frais et échéances ──
F = "Frais_et_echeances"


@scenario("le barème contre ses maquettes", "maquette-finances-frais", "direction", ordre=85)
def mqf1(a):
    niveau, primaire, _ = salle("P4")
    classe = {"cycle": primaire, "classe": niveau}
    _prendre(a, FRAIS, "Échéancier de l'année", _serie(F, *range(1, 11), 20), **classe)
    _prendre(a, FRAIS, "Échéancier de l'année", f"{F}/23", texte=1.3, **classe)
    _prendre(a, FRAIS, "Échéancier de l'année", f"{F}/13", "Échues", **classe)
    _prendre(a, FRAIS, "Grille de l'école", _serie(F, 11, 22), vue="grille", **classe)
    _prendre(a, FRAIS, "Grille de l'école", f"{F}/12", vue="grille", cycle=salle("CTEB7")[1])


@scenario("l'éditeur de frais contre ses maquettes", "maquette-finances-frais", "direction", ordre=86)
def mqf2(a):
    niveau, primaire, _ = salle("P4")
    classe = {"cycle": primaire, "classe": niveau}
    editer = lambda: crayon(a, "Frais de scolarité")  # noqa: E731
    _prendre(a, FRAIS, "Échéancier de l'année", _serie(F, 14, 21), editer, **classe)
    _prendre(a, FRAIS, "Échéancier de l'année", f"{F}/15", editer, "Toutes les classes du primaire (6)", **classe)
    _prendre(a, FRAIS, "Échéancier de l'année", f"{F}/16", editer, lambda: a.taper("100", champ=2), "Enregistrer",
             lambda: montre(a, "La somme des échéances (260 $) doit égaler le total (240 $)."), **classe)
    _prendre(a, FRAIS, "Échéancier de l'année", f"{F}/17", editer, "Supprimer ce frais", lambda: montre(a, "Garder le frais"), **classe)
    _prendre(a, FRAIS, "Échéancier de l'année", f"{F}/18", "Nouveau frais", lambda: montre(a, "Pour quels niveaux ?"), **classe)
    _prendre(a, FRAIS, "Grille de l'école", f"{F}/19", lambda: toucher(a, "70 000 FC", 0, exact=True),
             lambda: montre(a, "1ère maternelle seulement"), vue="grille")
