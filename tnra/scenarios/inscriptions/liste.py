"""LI : Première inscription ▸ Liste. Lue sur la tablette, comptée dans la base."""
import re
import time

from scenarios import scenario
from scenarios.inscriptions.gestes import (LISTE, action_de_ligne, cache, eleves, lisse, liste, matricule_annuel, montre, nomme, parti,
                                           toucher)
from scenarios.inscriptions.tableau import inscrits, telecharge, texte_pdf, texte_xlsx

SUSPENDRE = r"POST .*/sync/enrollment-suspensions$"


def compte(a, n):
    montre(a, re.compile(rf"^{n} élèves?( sur \d+)?$"))


def suspendu(a, e):
    return a.base(f"select count(*) from enrollment_suspensions where enrollment_id = '{e['ins']}' and reactivated_at is null") == "1"


def libres(combien):
    """Des anciens élèves au dossier complet, jamais touchés par un autre scénario."""
    return [e for e in eleves() if e["rang"] >= 20 and not e["manque"]][-combien:]


@scenario("une tablette neuve se remplit sous les yeux", "ins-liste", "direction", ordre=5)
def li0(a):
    a.installer(f"neuve{int(time.time())}")
    a.ecole = None
    a.connexion("direction")
    a.aller(LISTE)
    # La liste se remplit dès que ses inscriptions arrivent, sans attendre la fin
    # de la copie. Le délai couvre la descente elle-même sur un poste chargé.
    montre(a, re.compile(r"^468 élèves$"), delai=180)


@scenario("les listes comptent comme la base", "ins-liste", "direction", ordre=20)
def li1(a):
    liste(a)
    compte(a, inscrits(a))
    for cle, n in (("a-completer", 46), ("sans-tuteur", 21), ("desactives", 13), ("complets", None)):
        liste(a, liste=cle)
        if n is None:
            montre(a, "Dossiers complets")
        else:
            compte(a, n)


@scenario("un élève se cherche par nom, matricule, classe et période", "ins-liste", "direction", ordre=21)
def li2(a):
    e = nomme("Ilunga", "Benoît")
    matricule = a.base(f"select matriculation_number from students where id = '{e['id']}'")
    liste(a)
    a.taper("Ilunga", champ=0)
    a.taper("Benoit", champ=2)
    toucher(a, "Rechercher", exact=True)
    montre(a, "ILUNGA NSIMBA")
    compte(a, 1)
    a.verifie("nom=" in a.adresse(), f"La recherche n'est pas dans l'adresse : {a.adresse()}")
    toucher(a, "Tout effacer")
    compte(a, 468)
    annuel = matricule_annuel(a, e["id"])
    for cherche in (matricule, annuel):
        liste(a, matricule=cherche)
        compte(a, 1)
        montre(a, annuel)
    liste(a, inscrits="semaine")
    compte(a, 57)
    liste(a, inscrits="aujourdhui")
    compte(a, 13)


@scenario("sans résultat, on inscrit l'élève cherché", "ins-liste", "direction", ordre=22)
def li3(a):
    liste(a, nom="ZOLA", prenom="Gaël")
    montre(a, "Aucun élève ne correspond")
    toucher(a, "Inscrire cet élève")
    montre(a, "Qui inscrivez-vous, et où habite-t-il ?")
    a.attendre(lambda: any("ZOLA" in c.upper() for c in a.champs()), "le nom repris dans l'assistant")


@scenario("les tris rangent vraiment la liste", "ins-liste", "direction", ordre=23)
def li5(a):
    def noms():
        return [lisse(t) for x, y, w, h, t in a.lignes() if y > 560 and re.match(r"[A-ZÉÈ'-]+ [A-ZÉÈ'-]+ \S", lisse(t)) and 540 < x < 580]
    liste(a, tri="recents")
    montre(a, "ILUNGA NSIMBA")
    a.verifie(noms()[0].startswith("ILUNGA NSIMBA"), f"Le plus récent n'est pas en tête : {noms()[:3]}")
    toucher(a, "Nom", -1, exact=True)
    a.attendre(lambda: "tri=" not in a.adresse(), "le tri par nom")
    vus = noms()
    a.verifie(len(vus) > 3 and vus == sorted(vus), f"La liste n'est pas alphabétique : {vus[:6]}")


@scenario("masquer les désactivés les retire", "ins-liste", "direction", ordre=24)
def li6(a):
    liste(a)
    toucher(a, "Masquer les désactivés")
    compte(a, 455)
    toucher(a, "Masquer les désactivés")
    compte(a, 468)


@scenario("les exports suivent la liste affichée", "ins-liste", "direction", ordre=25)
def li9(a):
    liste(a, liste="sans-tuteur")
    compte(a, 21)
    _, octets = telecharge(a, lambda: toucher(a, "Excel", exact=True), r"/enrollments/first-enrollment\.xlsx", b"PK")
    texte = texte_xlsx(octets).upper()
    a.verifie("TSHALA" in texte, "Bénédicte Tshala, sans tuteur, manque à l'Excel.")
    a.fermer()
    _, octets = telecharge(a, lambda: toucher(a, "PDF", exact=True), r"/enrollments/first-enrollment\.pdf", b"%PDF")
    a.verifie("TSHALA" in texte_pdf(octets).upper(), "Bénédicte Tshala manque au PDF.")
    a.fermer()


@scenario("la fiche d'un élève s'imprime depuis sa ligne", "ins-liste", "direction", ordre=26)
def li7(a):
    e = nomme("Ilunga", "Benoît")
    liste(a, tri="recents")
    deja = len(a.relais.pdf)
    action_de_ligne(a, e, 0)
    a.attendre(lambda: len(a.relais.pdf) > deja, "la fiche d'inscription")
    texte = texte_pdf(a.relais.pdf[-1][1]).upper()
    a.verifie("ILUNGA" in texte and "NSIMBA" in texte, "La fiche n'est pas celle de Benoît.")
    a.fermer()


@scenario("désactiver un élève l'écrit au serveur", "ins-liste", "direction", ecrit=True, ordre=40)
def li8(a):
    e = libres(1)[0]
    liste(a, nom=e["nom"], postnom=e["post"], prenom=e["prenom"])
    desactiver(a, e)
    a.attendre(lambda: suspendu(a, e), "la désactivation au serveur")
    liste(a, liste="desactives")
    compte(a, 14)


def desactiver(a, e):
    """L'action de sa ligne, un motif, puis la confirmation."""
    action_de_ligne(a, e, 1)
    montre(a, "Motif (facultatif)")
    toucher(a, "Choisir", exact=True)
    toucher(a, "Convenance familiale", -1, exact=True)
    montre(a, "Convenance familiale")
    toucher(a, "Désactiver", -1, exact=True)


@scenario("une désactivation hors ligne part au retour du réseau", "ins-liste", "direction", ecrit=True, ordre=41)
def li11(a):
    e = libres(2)[0]
    liste(a, nom=e["nom"], postnom=e["post"], prenom=e["prenom"])
    a.relais.debrancher()
    try:
        desactiver(a, e)
        montre(a, "Désactivé")
        a.verifie(not suspendu(a, e), "Le serveur l'a su sans réseau.")
    finally:
        a.relais.retablir()
    a.attendre(lambda: suspendu(a, e), "la désactivation, une fois le réseau revenu", 90)
    parti(a)


@scenario("la comptable et l'enseignant n'inscrivent pas", "ins-liste", "comptabilite", ordre=27)
def li12(a):
    a.aller(LISTE)
    a.attendre(lambda: a.ordre("skeletons") == "0", "l'écran posé")
    cache(a, "Nouvelle inscription")
