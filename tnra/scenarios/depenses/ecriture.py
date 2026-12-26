"""Les gestes des Dépenses : chacun part de l'écran et se relit dans la base."""
import re
import time

from scenarios import scenario
from scenarios.depenses.lecture import REGISTRE, SALAIRES, TABLEAU, VALIDATIONS, pret


def _lit(a, titre, colonnes):
    """Une dépense telle que le serveur la garde, la plus récente d'abord."""
    return a.base(f"select concat_ws('|', {colonnes}) from expenses "
                  f"where title = '{titre}' order by created_at desc limit 1")


def _devient(a, titre, colonnes, attendu):
    def la():
        vu = _lit(a, titre, colonnes)
        return re.fullmatch(attendu, vu) and vu
    try:
        return a.attendre(la, f"« {titre} » : {attendu}", 40)
    except Exception as e:
        raise type(e)(f"{e} En base : {_lit(a, titre, colonnes) or 'rien'}.")


def _fini(a):
    """Le tampon s'efface et la fenêtre se referme : la suite ne commence pas
    dessous."""
    time.sleep(2.5)
    a.aucune_erreur()
    a.fermer()


def _registre(a, texte="", **question):
    pret(a)
    a.fermer()
    a.format("poste")
    a.aller(REGISTRE, **({"periode": "year", "q": texte} | question))
    a.charge()


def _fiche(a, titre):
    """La fiche d'une dépense, cherchée par son titre."""
    _registre(a, titre)
    a.toucher(titre)
    a.voit("Détails")
    time.sleep(0.6)


def _formulaire(a, titre, montant, precision=None, premier=1):
    """Les champs d'une dépense ; `premier` : le rang de l'intitulé, après la
    recherche de la page (et l'accord d'une déclaration)."""
    a.taper(titre, champ=premier)
    if precision:
        a.taper(precision, champ=premier + 1)
    a.taper(montant, champ=premier + 2)


def _photo(a, bouton):
    a.toucher(bouton)
    a.toucher("Importer une photo")
    a.voit("Remplacer")


@scenario("la caisse dépose une demande", "depenses-registre", "caisse", ecrit=True, ordre=60)
def deposer(a):
    _registre(a)
    a.toucher("Nouvelle dépense")
    a.voit("Demander une dépense de fonctionnement")
    a.toucher("Déposer la demande")
    a.voit("Un intitulé est nécessaire")  # rien ne part incomplet
    _photo(a, "Joindre")
    _formulaire(a, "TNRA demande", "75000", "Deux ampoules pour la salle 4.")
    a.toucher("Déposer la demande")
    _devient(a, "TNRA demande", "status, amount_in_cents, currency, expense_number", r"PENDING\|7500000\|CDF\|DEP-\d+")
    a.attendre(lambda: a.base("select count(*) from expense_attachments t join expenses e on e.id = t.expense_id "
                              "where e.title = 'TNRA demande' and t.kind = 'SUPPORTING'") == "1",
               "la pièce jointe dans la base")
    _fini(a)


@scenario("la caisse déclare une dépense déjà payée", "depenses-registre", "caisse", ecrit=True, ordre=61)
def declarer(a):
    _registre(a)
    a.toucher("Nouvelle dépense")
    a.toucher("Déjà payée")
    a.voit("Déclarer une dépense déjà payée")
    _formulaire(a, "TNRA déclaration", "12000", "Eau pour la réunion.", premier=2)
    a.toucher("Déclarer la dépense")
    a.voit("La photo du bon est obligatoire")
    _photo(a, "Ajouter la photo")
    a.taper("Accord de la direction au téléphone", champ=1)
    a.toucher("Déclarer la dépense", n=-1)
    _devient(a, "TNRA déclaration", "status, visa_status, funding_source, amount_in_cents", r"PAID\|PENDING\|CASH\|1200000")
    a.verifie(a.base("select count(*) from expense_vouchers where expense_id = (select id from expenses "
                     "where title = 'TNRA déclaration' order by created_at desc limit 1)") == "1", "La photo du bon n'est pas arrivée.")
    _fini(a)


@scenario("la caisse relance, puis retire sa demande", "depenses-registre", "caisse", ecrit=True, ordre=62)
def relancer_retirer(a):
    avant = int(_lit(a, "Vitres cassées", "reminder_count"))
    _fiche(a, "Vitres cassées")
    a.toucher("Relancer", n=-1)
    _devient(a, "Vitres cassées", "reminder_count", str(avant + 1))
    _fini(a)
    _fiche(a, "Torches et piles")
    a.toucher("Retirer", n=-1)
    _devient(a, "Torches et piles", "status", "RETRACTED")
    _fini(a)


@scenario("la caisse duplique une dépense", "depenses-registre", "caisse", ecrit=True, ordre=63)
def dupliquer(a):
    _fiche(a, "Fête de la rentrée")
    a.toucher("Dupliquer", n=-1)
    a.voit("Demander une dépense de fonctionnement")
    a.taper("TNRA copie", champ=1)
    a.toucher("Déposer la demande")
    _devient(a, "TNRA copie", "status, amount_in_cents, supplier", r"PENDING\|38000000\|Traiteur Mama Lisette")
    _fini(a)


@scenario("la direction approuve depuis la file", "depenses-validations", "direction", ecrit=True, ordre=64)
def approuver(a):
    pret(a)
    a.aller(VALIDATIONS)
    a.voit("Transport de fournitures")
    a.toucher("Approuver")
    _devient(a, "Transport de fournitures", "status, disbursement_slip_number is not null", r"APPROVED\|t(rue)?")
    a.ne_voit_plus("Transport de fournitures")
    _fini(a)


@scenario("la direction refuse avec un motif", "depenses-registre", "direction", ecrit=True, ordre=65)
def refuser(a):
    _fiche(a, "Réparation portail")
    a.toucher("Refuser", n=-1)
    a.voit("Confirmer le refus")
    a.toucher("Confirmer le refus")
    a.voit("Le motif est obligatoire.")
    a.taper("Le devis manque.", champ=1)
    a.toucher("Confirmer le refus")
    _devient(a, "Réparation portail", "status, decision_reason", r"REFUSED\|Le devis manque\.")
    _fini(a)


@scenario("la direction approuve deux jours d'un coup", "depenses-validations", "direction", ecrit=True, ordre=66)
def lot(a):
    pret(a)
    a.fermer()
    a.aller(VALIDATIONS)
    a.voit("Sélectionner le jour")
    avant = int(a.base("select count(*) from expenses where status = 'APPROVED'"))
    a.toucher("Sélectionner le jour", n=1)
    a.toucher("Sélectionner le jour", n=1)
    choisies = int(re.match(r"\d+", a.voit(re.compile(r"^\d+ demandes? sélectionnées?")))[0])
    a.verifie(choisies >= 2, f"{choisies} demande choisie au lieu de deux jours.")
    a.toucher("Approuver")
    a.attendre(lambda: int(a.base("select count(*) from expenses where status = 'APPROVED'")) == avant + choisies,
               f"{choisies} demandes approuvées")
    a.voit(re.compile(rf"^{choisies} demandes? approuvées?"))
    _fini(a)


@scenario("la caisse paie par la banque", "depenses-registre", "caisse", ecrit=True, ordre=67)
def payer(a):
    _fiche(a, "Gardiennage de nuit")
    a.toucher("Constater le paiement", n=-1)
    a.voit("D'où sort l'argent ?")
    a.toucher("Banque", n=-1)
    a.toucher("Constater le paiement", n=-1)
    _devient(a, "Gardiennage de nuit", "status, funding_source", r"PAID\|BANK")
    _fini(a)


@scenario("payer sans les fonds demande un motif", "depenses-registre", "caisse", ecrit=True, ordre=68)
def fonds_insuffisants(a):
    _fiche(a, "Facture SNEL octobre")
    a.toucher("Constater le paiement", n=-1)
    a.voit("Fonds insuffisants")
    a.toucher("Constater le paiement", n=-1)
    a.voit("Cochez « Payer quand même »")
    a.verifie(_lit(a, "Facture SNEL octobre", "status") == "APPROVED", "Payée sans motif.")
    a.toucher("Payer quand même")
    a.taper("Apport de la direction en route", champ=1)
    a.toucher("Constater le paiement", n=-1)
    _devient(a, "Facture SNEL octobre", "status, funding_source, insufficient_funds_reason",
             r"PAID\|CASH\|Apport de la direction en route")
    _fini(a)


@scenario("la direction vise un bon, puis en signale un", "depenses-viser", "direction", ecrit=True, ordre=69)
def viser_signaler(a):
    pret(a)
    a.fermer()
    a.aller(VALIDATIONS, onglet="visa")
    a.voit("Petite caisse — divers")
    a.charge()
    time.sleep(1)  # la photo du bon s'affiche : on ne vise pas sans la voir
    a.toucher("Viser", n=-1)
    _devient(a, "Petite caisse — divers", "visa_status", "VISAED")
    _fini(a)
    _fiche(a, "Course de la direction")
    a.toucher("Signaler", n=-1)
    a.voit("Signaler cette déclaration")
    a.toucher("Montant supérieur au devis")
    a.toucher("Signaler", n=0)  # celui du motif, avant le pied de la fiche
    _devient(a, "Course de la direction", "visa_status, flag_reason", r"FLAGGED\|Montant supérieur au devis.*")
    _fini(a)


@scenario("une récurrente se prépare, puis s'arrête", "depenses-registre", "caisse", ecrit=True, ordre=70)
def recurrente(a):
    _registre(a)
    a.toucher("Préparer la demande")
    a.voit("Vérifiez le montant")
    a.toucher("Déposer la demande")
    a.attendre(lambda: a.base("select count(*) from expenses where title = 'Facture REGIDESO' and status = 'PENDING' "
                              "and recurrence_id is not null and recurrence_due_date is not null") == "1",
               "l'échéance préparée")
    _fini(a)
    a.ne_voit_plus("Préparer la demande")
    a.aller(REGISTRE, periode="year", q="Facture REGIDESO", statut="PAID")
    a.voit(re.compile(r"^1 ligne\b"))
    a.charge()
    time.sleep(0.6)
    a.toucher("Facture REGIDESO", n=-1)
    a.voit("Détails")
    a.toucher("Arrêter la série", n=-1)
    a.voit("Arrêter cette série ?")
    a.toucher("Arrêter la série", n=-1)
    a.attendre(lambda: a.base("select count(*) from expense_recurrences where stopped_at is not null") == "1",
               "la série arrêtée")
    _fini(a)


def _verses(a, mode):
    return int(a.base(f"select count(*) from payroll_disbursements where mode = '{mode}' and cancelled_at is null"))


def _ordre(a):
    pret(a)
    a.fermer()
    a.aller(SALAIRES)
    a.charge()
    a.toucher("Décaisser")
    a.voit("Verser en lot")
    time.sleep(0.6)


@scenario("un salaire en espèces, émargé", "depenses-salaires", "caisse", ecrit=True, ordre=71)
def salaire(a):
    avant = _verses(a, "CASH")
    _ordre(a)
    a.toucher("Ngoyi Kabeya Marthe", n=-1)
    a.toucher(re.search(r"Verser .*\$", "\n".join(a.textes()))[0], n=-1)
    a.voit("Nouveau versement")
    a.toucher(a.voit(re.compile(r"^Enregistrer ")), n=-1)
    a.voit("Faites signer l'état d'émargement")
    a.verifie(_verses(a, "CASH") == avant, "Versé sans émargement.")
    a.toucher("L'agent a signé l'état d'émargement")
    a.toucher(a.voit(re.compile(r"^Enregistrer ")), n=-1)
    a.attendre(lambda: _verses(a, "CASH") == avant + 1, "le versement en espèces")
    _fini(a)


@scenario("un lot mobile money sous une seule référence", "depenses-salaires", "caisse", ecrit=True, ordre=72)
def lot_mobile(a):
    avant = _verses(a, "MOBILE_MONEY")
    _ordre(a)
    a.toucher(a.voit(re.compile(r"^Mobile money · \d")), n=0)
    a.toucher("Verser le lot")
    a.voit("La référence doit compter")
    a.taper("TNRA-8842", champ=0)
    a.toucher("Verser le lot")
    verses = a.attendre(lambda: int(a.base("select count(*) from payroll_disbursements where reference = 'TNRA-8842'")), "le lot en base")
    a.verifie(_verses(a, "MOBILE_MONEY") == avant + verses and verses >= 1, f"{verses} versement dans le lot.")
    _fini(a)


@scenario("la caisse ne tranche ni ne vise", "depenses-validations", "caisse", ordre=55)
def droits(a):
    pret(a)
    a.aller(VALIDATIONS)
    a.charge()
    a.ne_voit_pas(r"^(Approuver|Refuser|Sélectionner le jour)$")
    a.aller(VALIDATIONS, onglet="visa")
    a.charge()
    a.ne_voit_pas(r"^(Viser|Signaler)$")
    # Le Tableau de bord, lui, s'ouvre à qui lit les dépenses (`expense.read`).
    a.aller(TABLEAU)
    a.voit("Évolution des dépenses")
    a.aucune_erreur()
