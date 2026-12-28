"""MQ : chaque vue prise au format de sa maquette (TNRA_MAQUETTES). Sans ce
dossier, chaque vue doit seulement s'ouvrir sans erreur."""
import os
from pathlib import Path

from PIL import Image

from scenarios import scenario
from scenarios.inscriptions.gestes import DOSSIER, LISTE, TDB, lisse, montre, nomme, ouvrir, place, toucher

STATS = r"GET .*/enrollment-stats/"


def _menu(a, image):
    """Le menu de la maquette : réduit sur tablette, déplié sur un poste (1440 et plus)."""
    dossier = os.environ.get("TNRA_MAQUETTES")
    large = Image.open(Path(dossier) / f"{image}.jpg").width if dossier else 0
    if large >= 1100:
        a.format((large, 1100))
        a.menu(large >= 1440)


def _reduire(a):
    """À faire AVANT d'ouvrir une fenêtre : cliquer sur le menu la fermerait."""
    a.format((1280, 1100))
    a.menu(False)
    a.format("poste")


def _prendre(a, page, attendu, images, *gestes, texte=1, fige=True, ancre=None, sous=90, **question):
    """`ancre` : ce qui doit se trouver à `sous` points du haut, une fois au format."""
    for image in images.split():
        ouvrir(a, page, attendu, **question)
        _menu(a, image)
        for geste in gestes:
            geste()
        a.survoler(700, 5)
        a.maquette(image.replace("/", "-").lower(), image, texte=texte, fige=fige,
                   defile=(lambda: place(a, ancre)[1] - sous) if ancre else 0)
    a.format("poste")


def _deplier(a, *textes):
    """Ouvre ce qui est encore replié (la page garde ses volets d'une prise à l'autre)."""
    for t in textes:
        if any(lisse(x) == t for x in a.textes()):
            toucher(a, t)


def _en_panne(a, image, code, page, texte, **question):
    """L'écran ouvert à froid sur une lecture refusée."""
    a.fermer()
    a.aller("/home")
    try:
        if code == "charge":
            a.relais.retenir(STATS)
        elif code:
            a.relais.repondre(code, STATS, fois=30)
        else:
            a.relais.couper()
        a.aller(page, **question)
        if texte:
            montre(a, texte)
        a.maquette(image.replace("/", "-").lower(), image, fige=code != "charge")
    finally:
        a.relais.retablir()
        a.fermer()
        a.format("poste")


# ── Tableau de bord ──
@scenario("le tableau de bord contre ses maquettes", "maquette-tdb", "direction", ordre=80)
def mqt1(a):
    t = "Tableau-Bord/"
    _prendre(a, TDB, "élèves inscrits", " ".join(f"{t}{i:02}" for i in (1, 2, 3, 4, 5, 6, 7, 8, 9, 10)))
    _prendre(a, TDB, "élèves inscrits", t + "11", lambda: _deplier(a, "Ce qui manque, en détail"), ancre="À traiter", sous=140)
    _prendre(a, TDB, "élèves inscrits", t + "12", lambda: _deplier(a, "Ce qui manque, en détail", "Tout déplier"),
             ancre="Effectif par classe", sous=410)
    _prendre(a, TDB, "élèves inscrits", t + "13", lambda: _deplier(a, "Tout déplier"), ancre="Rythme des inscriptions", sous=410)
    _prendre(a, TDB, "élèves inscrits", t + "14", lambda: _deplier(a, "Tout déplier"), ancre="Rythme des inscriptions", sous=410,
             periode="aujourdhui")
    _prendre(a, TDB, "élèves inscrits", t + "15 " + t + "19", onglet="eleves")
    _prendre(a, TDB, "élèves inscrits", t + "16", onglet="eleves", tuteur="sans")
    _prendre(a, TDB, "élèves inscrits", t + "20", texte=1.3)


@scenario("les pannes du tableau de bord contre leurs maquettes", "maquette-tdb", "comptabilite", ordre=81)
def mqt2(a):
    t = "Tableau-Bord/"
    for image, code, texte in ((21, "charge", None), (22, "charge", None), (25, None, "Pas de connexion"), (27, 403, "Accès refusé"),
                               (28, 500, "Réessayer")):
        _en_panne(a, f"{t}{image}", code, TDB, texte)


@scenario("la réinscription contre ses maquettes", "maquette-tdb", "reinscription", ordre=82)
def mqt3(a):
    _prendre(a, TDB, "élèves inscrits", "Tableau-Bord/17")
    _prendre(a, TDB, "élèves inscrits", "Tableau-Bord/18", onglet="reinscription")


@scenario("l'école sans élève contre ses maquettes", "maquette-tdb", "vide", ordre=83)
def mqt4(a):
    _prendre(a, TDB, "Aucun élève inscrit", "Tableau-Bord/23 Tableau-Bord/24")
    _prendre(a, LISTE, "Aucun élève inscrit", "Liste/30 Liste/31")


# ── Liste ──
@scenario("la liste contre ses maquettes", "maquette-liste", "direction", ordre=84)
def mql1(a):
    t, attendu = "Liste/", "Rechercher un élève"
    _prendre(a, LISTE, attendu, " ".join(f"{t}{i:02}" for i in range(1, 11)), tri="recents")
    _prendre(a, LISTE, attendu, t + "11", liste="a-completer", tri="recents")
    _prendre(a, LISTE, attendu, t + "13", vue="par-classe")
    _prendre(a, LISTE, attendu, t + "14", nom="ILUNGA", tri="recents")
    _prendre(a, LISTE, attendu, t + "15", lambda: _deplier(a, "Matricule, période d'inscription"), nom="ILUNGA", tri="recents")
    _prendre(a, LISTE, attendu, t + "16", nom="ZZZZ", tri="recents")
    _prendre(a, LISTE, attendu, t + "18", lambda: _action(a, "Ilunga", "Benoît", 1), tri="recents")
    _prendre(a, LISTE, attendu, t + "21 " + t + "23", tri="recents")
    _prendre(a, LISTE, attendu, t + "22", lambda: toucher(a, "Masquer les désactivés"), tri="recents")
    a.fermer()
    toucher(a, "Masquer les désactivés")
    _prendre(a, LISTE, attendu, t + "26", ancre="Afficher", sous=560, tri="recents")
    _prendre(a, LISTE, attendu, t + "27", texte=1.3, tri="recents")


def _action(a, nom, prenom, rang):
    """La énième action de la ligne d'un élève : imprimer, désactiver, voir."""
    from scenarios.inscriptions.gestes import action_de_ligne
    action_de_ligne(a, nomme(nom, prenom), rang)


# ── Dossier ──
@scenario("le dossier contre ses maquettes", "maquette-dossier", "direction", ordre=86)
def mqd1(a):
    t, attendu = "Dossier/", "Identité de l'élève"
    benoit, benedicte, ruth = (DOSSIER + nomme(*x)["ins"] for x in (("Ilunga", "Benoît"), ("Tshala", "Bénédicte"), ("Bofunda", "Ruth")))
    _prendre(a, benoit, attendu, " ".join(f"{t}{i:02}" for i in range(1, 11)), vue="dossier")
    _prendre(a, benedicte, attendu, f"{t}11 {t}32", vue="dossier")
    _prendre(a, ruth, attendu, t + "12", vue="dossier")
    for n in ("17", "18"):  # rouvert à neuf : une modification en cours désactive le bouton
        a.aller("/home")
        _prendre(a, benoit, attendu, t + n, lambda: toucher(a, "Modifier le dossier"), vue="dossier")
    a.aller("/home")
    _prendre(a, benoit, attendu, t + "13", ancre="Identité de l'élève", sous=95, vue="dossier", section="identity")
    a.aller("/home")
    _prendre(a, benedicte, attendu, t + "19", lambda: toucher(a, "Compléter : adresse"), vue="dossier")
    _prendre(a, benedicte, attendu, t + "20", lambda: toucher(a, "Ajouter un tuteur"), vue="dossier")
    _prendre(a, benoit, attendu, t + "21", ancre="Parents et tuteurs", sous=100, vue="dossier")
    _prendre(a, benoit, attendu, t + "22", ancre="Frais de l'année", sous=300, vue="dossier")
    _prendre(a, benoit, attendu, t + "23", lambda: toucher(a, "Désactiver l'élève"), vue="dossier")
    _prendre(a, benoit, attendu, t + "35", texte=1.3, vue="dossier")


# ── Assistant ──
def _photo(a, *numeros, texte=1, fige=True, fenetre=False):
    """L'état tenu à l'écran, pris au format de chaque maquette, puis rendu au poste.
    `fenetre` : une fenêtre est ouverte, le menu ne se touche plus (_reduire avant)."""
    for n in numeros:
        image = f"Assistant/{n:02}"
        if not fenetre:
            _menu(a, image)
        a.survoler(700, 5)
        a.maquette(f"assistant-{n:02}", image, texte=texte, fige=fige)
    a.format("poste")
    if not fenetre:
        a.menu(True)


def _daniel(a):
    from scenarios.inscriptions.gestes import assistant, identite
    assistant(a)
    identite(a, "KABONGO", "MWAMBA", "DANIEL", ne="14/01/2012")
    montre(a, "Brouillon enregistré à")


@scenario("l'assistant contre ses maquettes : identité et sorties", "maquette-assistant", "direction", ordre=90)
def mqa1(a):
    from scenarios.inscriptions.assistant import abandonner
    from scenarios.inscriptions.gestes import assistant, choisir, continuer, corbeille, identite
    assistant(a)
    _photo(a, *range(1, 12))
    _photo(a, 57, texte=1.3)
    a.taper("DANIEL", champ=2)
    _reduire(a)
    toucher(a, "Annuler", exact=True)
    montre(a, "Quitter sans enregistrer ?")
    _photo(a, 44, fenetre=True)
    toucher(a, "Quitter et tout perdre")
    _daniel(a)
    _photo(a, 45, 49)
    _reduire(a)
    toucher(a, "Annuler", exact=True)
    montre(a, "Quitter l'inscription ?")
    _photo(a, 43, fenetre=True)
    toucher(a, "Continuer la saisie")
    _reduire(a)
    corbeille(a)
    montre(a, "Supprimer cette saisie ?")
    _photo(a, 47, fenetre=True)
    toucher(a, "Garder la saisie")
    choisir(a, "District", "Lukunga")
    choisir(a, "Commune", "Barumbu")
    choisir(a, "Quartier", "Bitshaku-Tshaku (1021010)")
    a.taper("Av. Kasa-Vubu 14", champ=len(a.champs()) - 1)
    _photo(a, 13)
    abandonner(a)
    assistant(a)
    identite(a, "ILUNGA", "NSIMBA", "BENOÎT")
    _reduire(a)
    continuer(a, "Cet élève est peut-être déjà enregistré")
    _photo(a, 16, 18, fenetre=True)
    toucher(a, "Corriger ce dossier")
    montre(a, "Enregistrer la correction")
    _photo(a, 17, fenetre=True)
    toucher(a, "Revenir à la saisie")
    abandonner(a)


@scenario("l'assistant contre ses maquettes : de la scolarité à la fin", "maquette-assistant", "direction", ecrit=True, ordre=91)
def mqa2(a):
    from scenarios.inscriptions.assistant import confirmer, scolarite
    from scenarios.inscriptions.gestes import choisir, continuer
    _daniel(a)
    continuer(a, "D'où vient l'élève, et dans quelle classe ?")
    _photo(a, 19)
    continuer(a)
    montre(a, "Choisissez le cycle puis la classe.")
    _photo(a, 20)
    toucher(a, "Première scolarisation", exact=True)
    _photo(a, 23)
    toucher(a, "Déjà chez nous", exact=True)
    montre(a, "Retrouvez son dossier de l'an dernier")
    a.taper("Ilunga", champ=0)
    _photo(a, 24)
    toucher(a, "Dans une autre école", exact=True)
    a.taper("C.S. La Grâce", champ=0)
    choisir(a, "Cycle", "Primaire")
    choisir(a, "Classe", "5ème primaire")
    a.taper("74", champ=len(a.champs()) - 2)
    a.taper("5", champ=len(a.champs()) - 1)
    toucher(a, "Oui, réussie")
    montre(a, "nous proposons")
    choisir(a, "Cycle", "Primaire", n=-1)
    choisir(a, "Classe", "6ème primaire", n=-1)
    _photo(a, 21, 22, 51)
    continuer(a, "Quels documents la famille a-t-elle apportés ?")
    _photo(a, 25, 52)
    toucher(a, "Passer cette étape")
    montre(a, "Qui s'occupe de l'élève ?")
    _photo(a, 27, 53)
    a.attendre(lambda: len(a.champs()) >= 4, "les champs du tuteur")
    a.taper("KABONGO", champ=0)
    a.taper("MWAMBA", champ=1)
    a.taper("JOSEPH", champ=2)
    choisir(a, "Lien de parenté", "Mère")
    montre(a, "Un parent du même nom existe déjà")
    _photo(a, 30)
    a.taper("CÉLINE", champ=2)
    a.taper("826641907", champ=len(a.champs()) - 1)
    montre(a, "Numéro déjà attribué à un autre parent")
    _photo(a, 31)
    a.taper("813334455", champ=len(a.champs()) - 1)
    _photo(a, 32)
    continuer(a, "Ce que l'année va coûter")
    _photo(a, 33, 54)
    toucher(a, "Famille nombreuse")
    _photo(a, 34)
    toucher(a, "Famille nombreuse")
    continuer(a, "Tout est juste ?")
    _photo(a, 35, 55)
    confirmer(a)
    _photo(a, 38, 39, 56)
    _reduire(a)
    toucher(a, "Voir sa classe")
    montre(a, "Sa classe ·")
    _photo(a, 40, fenetre=True)
    a.fermer()
    toucher(a, "Inscrire un élève dans la même classe")
    montre(a, "Même classe que")
    _photo(a, 42)


# ── Liste : brouillons et sélection ; Dossier : modification et fiche ──
def _voir(a, prefixe, *numeros, fenetre=False, **reste):
    for n in numeros:
        image = f"{prefixe}/{n:02}"
        if not fenetre:
            _menu(a, image)
        a.survoler(700, 5)
        a.maquette(image.replace("/", "-").lower(), image, **reste)
    a.format("poste")
    if not fenetre:
        a.menu(True)


@scenario("les brouillons et la sélection contre leurs maquettes", "maquette-liste", "direction", ordre=85)
def mql2(a):
    from scenarios.inscriptions.assistant import scolarite
    from scenarios.inscriptions.gestes import assistant, continuer, identite, liste
    a.aller("/home")  # la liste rouverte à neuf, en haut
    assistant(a)
    identite(a, "KABONGO", "LWANGA", "ESTHER", genre="Fille", ne="23/03/2023")
    continuer(a)
    scolarite(a, "1ère maternelle", "Maternelle")
    continuer(a, "Quels documents")
    toucher(a, "Passer cette étape")
    montre(a, "Qui s'occupe de l'élève ?", "Brouillon enregistré à")
    liste(a, liste="brouillons")
    montre(a, "KABONGO LWANGA")
    _voir(a, "Liste", 12)
    _reduire(a)
    _, y, _, h = place(a, "Reprendre")
    x = max(l[0] for l in a.lignes() if l[2] == l[3] and 16 <= l[2] <= 24 and abs(l[1] + l[3] / 2 - y - h / 2) < 24
            and l[0] < place(a, "Reprendre")[0])
    a.toucher_point(x + 10, y + h / 2)
    montre(a, "Supprimer ce brouillon ?")
    _voir(a, "Liste", 24, fenetre=True)
    toucher(a, "Supprimer le brouillon", -1)
    montre(a, "supprimé.")
    _voir(a, "Liste", 25)
    liste(a, tri="recents")
    for nom in ("ILUNGA NSIMBA", "TSHALA NSIMBA", "LUKUSA KANKU"):
        _, y, _, h = place(a, nom)
        a.toucher_point(place(a, "Trier par")[0] + 30, y + h / 2)
    montre(a, "3 élèves sélectionnés")
    _voir(a, "Liste", 17)
    toucher(a, "Annuler", exact=True)


@scenario("la modification et la fiche contre leurs maquettes", "maquette-dossier", "direction", ecrit=True, ordre=87)
def mqd2(a):
    from scenarios.inscriptions.dossier import section
    from scenarios.inscriptions.gestes import dossier
    benoit, fiche = nomme("Ilunga", "Benoît"), r"POST .*/sheet"
    dossier(a, benoit)
    section(a, "Identité de l'élève")
    montre(a, "En modification")
    _voir(a, "Dossier", 33)
    rang = next(i for i, c in enumerate(a.champs()) if c.upper() == "ILUNGA")
    a.taper("", champ=rang)
    toucher(a, "Enregistrer", exact=True)
    montre(a, "Il manque : nom.")
    _voir(a, "Dossier", 14)
    _reduire(a)
    a.toucher_point(1403, 33)  # × de la barre du haut
    montre(a, "Quitter sans enregistrer ?")
    _voir(a, "Dossier", 15, fenetre=True)
    toucher(a, "Quitter sans enregistrer", -1)
    for n, panne in ((25, "charge"), (26, "coupe"), (27, 403)):
        dossier(a, benoit)
        _reduire(a)
        try:
            if panne == "charge":
                a.relais.retenir(fiche)
            elif panne == "coupe":
                a.relais.debrancher()
            else:
                a.relais.repondre(panne, fiche, fois=9)
            toucher(a, "Fiche d'inscription", -1)
            if panne != "charge":
                montre(a, "Pas de connexion" if panne == "coupe" else "Accès refusé")
            _voir(a, "Dossier", n, fenetre=True, fige=panne != "charge")
        finally:
            a.relais.retablir()
    dossier(a, nomme("Tshala", "Bénédicte"))
    _reduire(a)
    deja = len(a.relais.pdf)
    toucher(a, "Fiche d'inscription", -1)
    a.attendre(lambda: len(a.relais.pdf) > deja, "la fiche")
    _voir(a, "Dossier", 24, fenetre=True)
    a.fermer()
