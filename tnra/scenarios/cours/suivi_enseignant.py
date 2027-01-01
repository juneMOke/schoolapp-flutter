"""Cours, vague 3 : ce que la direction dit du journal, lu et répondu par l'enseignant dans Mon journal.

Il suit `journaux` : le lundi 11 est relancé, et porte déjà une remarque et sa réponse."""
import uuid

from scenarios import scenario
from scenarios.cours.gestes import JOURNAL, attend_base, cache, couper_reseau, lit, montre, ouvrir, pause, rendre_reseau, tout_parti
from scenarios.cours.journaux import LUNDI, direction, prof, suivi

MOT, RETOUR = "Précisez les devoirs donnés", "Je les ajoute ce soir"
CONTENU = "Lecture suivie"


def remarque(a, champs):
    return a.base(f"select {champs} from journal_suivi where type = 'REMARQUE' and texte = '{MOT}' and teacher_id = '{prof()}'")


@scenario("K1 Le visa, la remarque et la relance arrivent dans Mon journal", "class-journal", "enseignant", ecrit=True, ordre=110)
def recevoir(a):
    code, corps = direction("PUT", f"/{prof()}/visas/{LUNDI}")
    a.verifie(code in (200, 204), f"Visa refusé : {code} {corps}")
    code, corps = direction("POST", "/remarques", {"id": str(uuid.uuid4()), "teacherId": prof(), "date": LUNDI, "texte": MOT})
    a.verifie(code in (200, 201), f"Remarque refusée : {code} {corps}")
    direction("POST", "/relances", {"id": str(uuid.uuid4()), "semaine": LUNDI, "teacherIds": [prof()], "message": "Merci de compléter"})
    a.redemarrer()
    ouvrir(a, JOURNAL, "Mardi 12 janvier")
    montre(a, "La direction a fait une remarque", "à remplir", delai=90)
    a.capture("cours-k1-bandeaux")
    a.toucher("Lire")
    montre(a, "Lundi 11 janvier", "Visée par", MOT)
    a.capture("cours-k1-lundi")
    attend_base(a, lambda: remarque(a, "lu_le is not null"), "t", "la lecture en base")
    tout_parti(a)


@scenario("K2 Une réponse écrite hors ligne survit au redémarrage et part une fois", "class-journal", "enseignant", ecrit=True, ordre=111)
def repondre(a):
    ouvrir(a, JOURNAL, MOT, jour=LUNDI)
    tout_parti(a)
    couper_reseau(a)
    try:
        a.toucher("Répondre", -1)
        a.attendre(lambda: a.champs(), "le champ de la réponse")
        a.taper(RETOUR, champ=0)
        a.toucher("Répondre", -1)
        montre(a, RETOUR, "gardée, envoyée au retour du réseau")
        a.capture("cours-k2-gardee")
        a.redemarrer()
        ouvrir(a, JOURNAL, RETOUR, jour=LUNDI)
    finally:
        rendre_reseau(a)
    tout_parti(a, 90)
    a.verifie(a.base(f"select count(*) from journal_suivi where type = 'REPONSE' and texte = '{RETOUR}'") == "1", "La réponse n'est pas en base une fois.")
    a.ne_voit_plus("gardée, envoyée au retour du réseau")


@scenario("K3 Journée visée : une séance manquante se remplit, puis ne se modifie plus", "class-journal", "enseignant", ecrit=True, ordre=112)
def verrou(a):
    ouvrir(a, JOURNAL, "Lundi 11 janvier", jour=LUNDI)
    a.verifie(suivi(a, "VISA", "actif") == "t", "Le lundi devrait être visé.")
    a.toucher("Remplir")  # la première heure, sans chapitre prévu : la saisie s'ouvre
    a.toucher("Écrire librement")
    a.attendre(lambda: len(a.champs()) > 5, "les champs de la séance")
    for champ, texte in ((0, "Lire à voix haute"), (1, CONTENU), (5, "Exercice 4, page 12")):
        a.taper(texte, champ=champ)
    pause(2)
    a.fermer()
    attend_base(a, lambda: a.base("select count(*) from journal_seance where "
                                  f"date_seance = '{LUNDI}' and contenu = '{CONTENU}' and objectif is not null and evaluation is not null"),
                "1", "la séance remplie en base")
    tout_parti(a)
    montre(a, "1 sur 7 séances")
    a.attendre(lambda: lit(a).count("Visée") == 1, "la pastille « Visée » sur la séance remplie")
    a.capture("cours-k3-verrou")
    seance = a.base(f"select id from journal_seance where date_seance = '{LUNDI}' and contenu = '{CONTENU}'")
    ouvrir(a, JOURNAL, CONTENU, jour=LUNDI, seance=seance)
    montre(a, "Fermer")
    cache(a, "Modifier")
    a.capture("cours-k3-lecture")
