"""Les bulletins par WhatsApp, et les adresses de l'ancien écran « Paie » qui mènent aux nouveaux.

Le lien WhatsApp se note au lieu de s'ouvrir : aucun message ne part. Après `ecriture` : septembre est verrouillé."""
import urllib.parse

from scenarios import scenario
from scenarios.paie.gestes import MOIS, PAIEMENTS, lisse, montre

AGENT = "NSIMBA LUZOLO"


def _message(a, bouton):
    """Touche le bouton ; rend le numéro et le texte du message que WhatsApp aurait ouvert."""
    a.lien()  # le lire l'efface : seul compte celui de ce geste
    a.toucher(bouton)
    lien = urllib.parse.urlparse(a.attendre(a.lien, "le lien WhatsApp", 15))
    a.verifie(lien.netloc == "wa.me", f"Lien : {lien.netloc}.")
    return lien.path.strip("/"), urllib.parse.parse_qs(lien.query)["text"][0]


def _agent(a, nom="NSIMBA"):
    ident, prenom, tel = a.base("select id, first_name, phone_number from staff_members "
                                f"where upper(last_name) = '{nom}' limit 1").split("|")
    return ident, prenom, tel


def _juge(a, message, nom, net):
    numero, texte = message
    _, prenom, tel = _agent(a, nom)
    a.verifie(numero == tel.lstrip("+"), f"Numéro {numero} au lieu de {tel}.")
    a.verifie(prenom.lower() in texte.lower() and net in lisse(texte), f"Message inattendu : {texte}")


@scenario("W1 · Paiements : envoyer les bulletins du mois, agent par agent", "paie-paiements", "econome", ecrit=True, ordre=45)
def w1_bulletins_du_mois(a):
    a.aller(PAIEMENTS, mois=MOIS)
    a.charge()
    montre(a, "Recueil des bulletins", "Envoyer les bulletins")
    a.capture("mois-outils")
    a.toucher("Envoyer les bulletins")
    montre(a, "déjà ouverts dans WhatsApp", "0 sur 14")
    a.capture("bulletins-a-envoyer")
    numero, texte = _message(a, "Envoyer par WhatsApp")
    a.verifie(numero.startswith("243") and "septembre" in texte.lower(), f"{numero} : {texte}")
    montre(a, "1 sur 14", "Renvoyer par WhatsApp")
    a.capture("bulletins-un-ouvert")
    a.fermer()


@scenario("W2 · Dossiers salariés : le bulletin d'un agent par WhatsApp", "paie-dossiers", "econome", ecrit=True, ordre=46)
def w2_dossier(a):
    ident, _, _ = _agent(a)
    a.aller("/home/paie-dossiers", agent=ident, mois=MOIS)
    a.charge()
    montre(a, AGENT.split()[0], "WhatsApp")
    a.capture("dossier-whatsapp")
    _juge(a, _message(a, "par WhatsApp"), "NSIMBA", "480,00")


@scenario("W3 · Tableau de bord : le bulletin depuis la fenêtre d'un agent", "paie-tableau-de-bord", "direction", ecrit=True, ordre=47)
def w3_tableau(a):
    a.aller("/home/paie-tableau-de-bord", mois=MOIS)
    a.charge()
    montre(a, "BOKELE ENGAMBE")  # la première de la liste
    a.toucher("BOKELE ENGAMBE")
    montre(a, "WhatsApp")
    a.capture("fenetre-whatsapp")
    _juge(a, _message(a, "WhatsApp"), "BOKELE", "320,00")
    a.fermer()


@scenario("L1 · « Paie » a quitté le menu ; ses anciennes adresses mènent aux nouveaux écrans", "paie-paiements", "econome", ecrit=True, ordre=48)
def l1_adresses(a):
    ident, _, _ = _agent(a)
    a.aller(PAIEMENTS)
    a.charge()
    a.verifie("Paie" not in [lisse(t).strip() for t in a.textes()], "« Paie » est encore dans le menu.")
    for ancienne, question, nouvelle in (
            ("/home/paie", {}, "/home/paie-paiements"),
            ("/home/paie", {"mois": MOIS}, "/home/paie-paiements?mois=2026-09"),
            (f"/home/paie/{ident}", {"mois-agent": MOIS}, "/home/paie-dossiers?"),
            ("/rh-paie/paie", {}, "paie-paiements"),
            ("/ressources-humaines/paie", {}, "paie-paiements")):
        a.aller(ancienne, **question)
        a.charge()
        a.aucune_erreur()
        a.verifie(nouvelle in a.adresse(), f"{ancienne} mène à {a.adresse()}.")
    a.aller(f"/home/paie/{ident}", **{"mois-agent": MOIS})
    montre(a, AGENT.split()[0], "État du compte", "Accueil")


@scenario("L2 · Présences et Dépenses mènent à Paiements, sur le bon mois", "rh-presences", "direction", ecrit=True, ordre=49)
def l2_liens(a):
    a.aller("/home/rh-presences-recap", mois=MOIS)
    a.charge()
    montre(a, "Ouvrir la paie de septembre 2026")
    a.toucher("Ouvrir la paie de septembre 2026")
    montre(a, "Recueil des bulletins", "Accueil")
    a.verifie("mois=2026-09" in a.adresse(), a.adresse())
    a.aller("/home/depenses-salaires")
    a.charge()
    a.capture("depenses-salariales")
    a.toucher("Paiements", -1)
    montre(a, "Préparez un paiement de salaires", "Accueil")
    a.verifie("paie-paiements" in a.adresse(), a.adresse())
