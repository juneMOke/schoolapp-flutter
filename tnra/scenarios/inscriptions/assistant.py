"""AS : l'assistant d'inscription, de la saisie à la fiche au serveur."""
import re
import time

from scenarios import scenario
from scenarios.inscriptions.gestes import (assistant, choisir, continuer, corbeille, identite, liste, matricule_annuel, montre, nomme, parti, table, toucher)
from scenarios.inscriptions.tableau import inscrits

ENVOI = r"POST .*/sync/enrollments$"
CHAMPS = ("ins", "eleve", "statut", "commune", "ancien", "premiere", "heure", "matricule")


def recu(a, nom, post):
    """L'inscription telle que le serveur l'a reçue ; {} tant qu'elle n'y est pas."""
    return table(a, f"""select e.id, s.id, e.status, coalesce(s.municipality, ''), e.former_student, e.first_schooling,
        to_char(e.recorded_at at time zone 'Africa/Kinshasa', 'YYYY-MM-DD HH24:MI'), coalesce(s.matriculation_number, '')
        from enrollments e join students s on s.id = e.student_id
        where s.last_name = '{nom}' and s.surname = '{post}' and s.created_by <> 'tnra'""", *CHAMPS)


def attendre_recu(a, nom, post, delai=60):
    return a.attendre(lambda: recu(a, nom, post), f"{nom} {post} au serveur", delai)


def scolarite(a, classe, cycle="Primaire", avant="Dans une autre école"):
    montre(a, "D'où vient l'élève, et dans quelle classe ?")
    toucher(a, avant, exact=True)
    choisir(a, "Cycle", cycle, n=-1)
    choisir(a, "Classe", classe, n=-1)


def jusqu_a_verifier(a, nom, post, prenom=None, classe="3ème primaire", cycle="Primaire", ne="12/03/2017", genre="Garçon"):
    """Le minimum obligatoire, pièces et tuteurs passés."""
    assistant(a)
    identite(a, nom, post, prenom, genre=genre, ne=ne)
    continuer(a)
    scolarite(a, classe, cycle)
    continuer(a, "Quels documents la famille a-t-elle apportés ?")
    toucher(a, "Passer cette étape")
    montre(a, "Qui s'occupe de l'élève ?")
    toucher(a, "Passer cette étape")
    montre(a, "Ce que l'année va coûter")
    continuer(a, "Tout est juste ?")


def confirmer(a):
    toucher(a, "Confirmer l'inscription", -1)
    montre(a, "Inscription confirmée", delai=60)


@scenario("un dossier minimal s'inscrit, et le serveur a tout", "ins-assistant", "direction", ecrit=True, ordre=30)
def as2(a):
    avant = inscrits(a)
    jusqu_a_verifier(a, "ZOLA", "MATONDO", "GAËL")
    montre(a, "il manque", "ZOLA MATONDO")
    confirmer(a)
    vu = attendre_recu(a, "ZOLA", "MATONDO")
    a.verifie(vu["statut"] == "COMPLETED", f"Statut au serveur : {vu}")
    a.verifie(vu["heure"].startswith("2026-09-05"), f"L'heure du guichet surprend : {vu['heure']}")
    a.attendre(lambda: recu(a, "ZOLA", "MATONDO")["matricule"], "le matricule attribué")
    montre(a, matricule_annuel(a, vu["eleve"]))
    a.verifie(inscrits(a) == avant + 1, "L'effectif n'a pas grandi d'un élève.")
    frais = a.base(f"select count(*), sum(expected_amount_in_cents) from student_charges where student_id = '{vu['eleve']}'")
    a.verifie(frais == "6|104000", f"Les six frais du primaire (1 040 $) ne sont pas créés : {frais}")


@scenario("les champs obligatoires retiennent l'assistant", "ins-assistant", "direction", ordre=31)
def as13(a):
    assistant(a)
    continuer(a)
    montre(a, "Il manque : nom, post-nom, genre.")
    a.taper("KABONGO", champ=0)
    a.taper("MWAMBA", champ=1)
    toucher(a, "Masculin", exact=True)
    continuer(a, "D'où vient l'élève, et dans quelle classe ?")
    continuer(a)
    montre(a, "Choisissez le cycle puis la classe.")
    abandonner(a)


def abandonner(a):
    """Supprime la saisie en cours : le scénario suivant part d'un poste propre."""
    corbeille(a)
    montre(a, "Supprimer cette saisie ?")
    toucher(a, "Supprimer définitivement")
    montre(a, "Rechercher un élève")


@scenario("un doublon se compare avant de continuer", "ins-assistant", "direction", ordre=32)
def as3(a):
    e = nomme("Ilunga", "Merveille")
    assistant(a)
    identite(a, "ILUNGA", "KALALA", "MERVEILLE", genre="Fille", ne="07/07/2017")
    continuer(a)
    montre(a, "Cet élève est peut-être déjà enregistré", "même nom, post-nom, prénom et date de naissance")
    toucher(a, "C'est lui : ouvrir son dossier")
    montre(a, "Identité de l'élève")
    a.verifie(e["ins"] in a.adresse(), f"Mauvais dossier : {a.adresse()}")


@scenario("un tuteur nouveau part avec l'élève", "ins-assistant", "direction", ecrit=True, ordre=33)
def as1(a):
    assistant(a)
    identite(a, "LUZOLO", "MWAMBA", "DANIEL", ne="14/01/2012")
    continuer(a)
    scolarite(a, "6ème primaire")
    continuer(a, "Quels documents la famille a-t-elle apportés ?")
    toucher(a, "Passer cette étape")
    montre(a, "Qui s'occupe de l'élève ?")
    a.taper("KABONGO", champ=0)
    a.taper("MWAMBA", champ=1)
    a.taper("CÉLINE", champ=2)
    choisir(a, "Lien de parenté", "Mère")
    a.taper("812223344", champ=len(a.champs()) - 1)
    continuer(a, "Ce que l'année va coûter")
    continuer(a, "Tout est juste ?")
    confirmer(a)
    vu = attendre_recu(a, "LUZOLO", "MWAMBA")
    tuteur = a.base(f"""select p.last_name || ' ' || p.first_name || '|' || r.relationship_type || '|' || ph.e164 from student_parent_relationship r
        join parents p on p.id = r.parent_id join parent_phones ph on ph.parent_id = p.id where r.student_id = '{vu['eleve']}'""")
    a.verifie(tuteur == "KABONGO CÉLINE|MOTHER|+243812223344", f"Le tuteur au serveur : {tuteur}")


@scenario("une réduction cochée est enregistrée, au plein tarif", "ins-assistant", "direction", ecrit=True, ordre=34)
def as7(a):
    assistant(a)
    identite(a, "MUKENDI", "KAPINGA", "RACHEL", genre="Fille", ne="04/05/2017")
    continuer(a)
    scolarite(a, "3ème primaire")
    continuer(a, "Quels documents")
    toucher(a, "Passer cette étape")
    montre(a, "Qui s'occupe de l'élève ?")
    toucher(a, "Passer cette étape")
    montre(a, "Ce que l'année va coûter", "Enfant du personnel")
    toucher(a, "Enfant du personnel")
    continuer(a, "Tout est juste ?")
    confirmer(a)
    vu = attendre_recu(a, "MUKENDI", "KAPINGA")
    porte = a.base(f"""select r.reduction_code from enrollment_reductions r join enrollments e on e.id = r.enrollment_id
        where e.student_id = '{vu['eleve']}'""")
    a.verifie(porte == "ENFANT_PERSONNEL", f"Réductions portées par l'inscription : {porte!r}")
    # Vague 2 (contrat v2.2) : le montant des réductions n'est pas encore calculé
    # par le serveur. Ce jour-là : 104000|55750 (l'inscription, 75 $, reste entière).
    frais = a.base(f"select sum(gross_amount_in_cents), sum(expected_amount_in_cents) from student_charges where student_id = '{vu['eleve']}'")
    a.verifie(frais == "104000|104000", f"Brut et net au serveur : {frais}")


@scenario("un brouillon survit à un redémarrage", "ins-assistant", "direction", ecrit=True, ordre=35)
def as9(a):
    assistant(a)
    identite(a, "KABONGO", "LWANGA", "ESTHER", genre="Fille", ne="23/03/2023")
    continuer(a, "D'où vient l'élève")
    montre(a, "Brouillon enregistré à")
    a.redemarrer()
    a.ecole = None
    a.connexion("direction")
    liste(a, liste="brouillons")
    montre(a, "KABONGO LWANGA", re.compile("Brouillon · étape"))
    a.verifie(not recu(a, "KABONGO", "LWANGA"), "Un brouillon est parti au serveur.")
    toucher(a, "Reprendre")
    montre(a, "D'où vient l'élève")
    abandonner(a)
    liste(a, liste="brouillons")
    montre(a, re.compile(r"^0 élève"))


@scenario("confirmer hors ligne : l'inscription part au retour du réseau", "ins-assistant", "direction", ecrit=True, ordre=36)
def as10(a):
    jusqu_a_verifier(a, "LUZOLO", "NSIMBA", "PATRICK")
    a.relais.debrancher()
    try:
        confirmer(a)
        montre(a, "Matricule attribué à la synchronisation")
        a.verifie(not recu(a, "LUZOLO", "NSIMBA"), "Le serveur l'a su sans réseau.")
    finally:
        a.relais.retablir()
    attendre_recu(a, "LUZOLO", "NSIMBA", 90)
    parti(a)


@scenario("une réponse perdue n'inscrit pas deux fois", "ins-assistant", "direction", ecrit=True, ordre=37)
def as11(a):
    jusqu_a_verifier(a, "TSHIBOLA", "MBALA", "SARAH", genre="Fille")
    a.relais.perdre_reponse(ENVOI)
    confirmer(a)
    attendre_recu(a, "TSHIBOLA", "MBALA")
    a.attendre(lambda: len([v for v in a.relais.appels(ENVOI)]) >= 2, "le second envoi", 90)
    parti(a, 90)
    time.sleep(1)
    n = a.base("select count(*) from students where last_name = 'TSHIBOLA' and surname = 'MBALA'")
    a.verifie(n == "1", f"{n} élèves au serveur au lieu d'un.")


@scenario("après la confirmation, l'élève suivant a déjà sa classe", "ins-assistant", "direction", ecrit=True, ordre=38)
def as12(a):
    jusqu_a_verifier(a, "NGOY", "KALALA", "DIVINE", genre="Fille", classe="2ème primaire", ne="09/09/2018")
    confirmer(a)
    toucher(a, "Voir sa classe")
    montre(a, "Sa classe ·", "Élèves inscrits")
    a.fermer()
    toucher(a, "Inscrire un élève dans la même classe")
    montre(a, "Même classe que", "2ème primaire, déjà choisie")


@scenario("un parent déjà connu garde son numéro", "ins-assistant", "direction", ecrit=True, ordre=39)
def as6(a):
    """Le numéro du tuteur de Benoît, saisi sur un autre nom : refusé sur place."""
    assistant(a)
    identite(a, "MBALA", "NKULU", "GRÂCE", genre="Fille", ne="02/02/2018")
    continuer(a)
    scolarite(a, "2ème primaire")
    continuer(a, "Quels documents")
    toucher(a, "Passer cette étape")
    montre(a, "Qui s'occupe de l'élève ?")
    a.taper("MBALA", champ=0)
    a.taper("NSIMBA", champ=1)
    a.taper("823594368", champ=len(a.champs()) - 1)
    montre(a, "Déjà attribué à")
    abandonner(a)
