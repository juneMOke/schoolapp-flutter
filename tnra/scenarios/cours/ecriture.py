"""Cours, vague 1 : les gestes de l'enseignant, vérifiés dans la base du serveur (S4 à S13).

Ils se suivent dans l'ordre de `ordre` : chacun part de ce que le précédent laisse."""
import json

from scenarios import scenario
from scenarios.cours.gestes import (continuer, dater, AUJOURDHUI, SEPTIEME, SEPTIEME_B, DEMAIN, EVALUATIONS, JOURNAL, api, attend_base, cache, couper_reseau, cours, evaluation, lignes, lit,
                                    montre, ouvrir, outils, parent, pause, poste, rendre_reseau, tout_parti)


def note(a, titre, eleve, champ="points_obtenus"):
    return a.base(f"select {champ} from note_evaluation where evaluation_id = '{evaluation(a, titre)}' and student_id = '{eleve}'")


def eleves(a):
    """Les élèves de la classe, dans l'ordre alphabétique."""
    return [i for i, in lignes(a, "select s.id from classroom_members m join cours c on c.classroom_id = m.classroom_id join students s on "
                                  f"s.id = m.student_id where c.id = '{cours()}' and m.status = 'ACTIVE' order by s.last_name, s.surname, s.first_name")]


def ouvrir_etape(a, titre, etape):
    ouvrir(a, EVALUATIONS, titre, cours=cours(), evaluation=evaluation(a, titre), etape=etape)


def lire_note(a, titre, rang, champ="points_obtenus"):
    return a.base(f"select {champ} from note_evaluation where evaluation_id = '{evaluation(a, titre)}' and student_id = '{eleves(a)[rang]}'")


def saisies(a, titre):
    return int(a.base(f"select count(*) from note_evaluation where evaluation_id = '{evaluation(a, titre)}' and statut <> 'EN_ATTENTE'"))


def seance(a, branche="Algèbre", jour=AUJOURDHUI, champ="coalesce(objectif, '') || '|' || coalesce(contenu, '')"):
    return a.base(f"select {champ} from journal_seance where cours_id = '{cours(branche)}' and date_seance = '{jour}'")


def publiee(a, titre, quoi="NOTES"):
    return a.base(f"select count(*) from evaluation_publication where evaluation_id = '{evaluation(a, titre)}' and kind = '{quoi}' "
                  "and withdrawn_at is null") == "1"


@scenario("S4 Une interrogation pour deux classes, gardée en brouillon", "my-courses", "enseignant", ecrit=True, ordre=10)
def brouillon_deux_classes(a):
    ouvrir(a, EVALUATIONS, "Nouvelle évaluation", cours=cours())
    a.toucher("Nouvelle évaluation")
    montre(a, "Pour quelles classes, et quand ?")
    a.toucher(SEPTIEME_B, -1)
    montre(a, "Date de l'épreuve")
    a.toucher("mer. 20 janvier")
    dater(a, "jj/mm/aaaa", "20/01/2027", place=-1)
    a.capture("cours-s4-classes")
    continuer(a, "Qu'est-ce qui est au programme ?")
    a.toucher("Équations du premier degré", -1)
    continuer(a, "Quelles questions ?", "Tout est juste ?")
    a.capture("cours-s4-verification")
    a.toucher("Garder en brouillon")
    montre(a, "2 brouillons créés")
    tout_parti(a)
    lues = lignes(a, "select k.name, e.brouillon, e.annonce_le is null, e.eval_date, coalesce(e.source_evaluation_id::text, '') from evaluation e "
                     "join cours c on c.id = e.cours_id join classrooms k on k.id = c.classroom_id where e.eval_date = '2027-01-20'")
    a.verifie(sorted(l[0] for l in lues) == [SEPTIEME, SEPTIEME_B] and all(l[1:3] == ["t", "t"] for l in lues), f"En base : {lues}")
    a.verifie(sum(bool(l[4]) for l in lues) == 1, f"Une seule porte sa source : {lues}")


@scenario("S5 Annoncer le brouillon : le parent le voit, l'autre classe non", "my-courses", "enseignant", ecrit=True, ordre=11)
def annoncer(a):
    ici, enfant = a.base(f"select id from evaluation where cours_id = '{cours()}' and eval_date = '2027-01-20'"), eleves(a)[0]
    portail = parent(a, enfant)
    a.verifie(ici not in json.dumps(portail("evaluations")), "Le parent voit déjà le brouillon.")
    ouvrir(a, EVALUATIONS, "Brouillon", cours=cours(), evaluation=ici, etape="publication")
    a.toucher("Annoncer", -1)
    montre(a, "Évaluation annoncée aux parents")
    tout_parti(a)
    attend_base(a, lambda: a.base(f"select brouillon, annonce_le is not null from evaluation where id = '{ici}'"), "f|t", "l'annonce en base")
    a.verifie(ici in json.dumps(portail("evaluations")), "Le parent ne voit pas l'évaluation annoncée.")
    a.verifie(a.base(f"select brouillon from evaluation where cours_id = '{cours(classe=SEPTIEME_B)}' and eval_date = '2027-01-20'") == "t",
              "La 7ème B n'est plus en brouillon.")


@scenario("S6 La date d'une épreuve change tant qu'elle n'a pas de note", "my-courses", "enseignant", ecrit=True, ordre=20)
def date_et_bareme(a):
    ouvrir_etape(a, "Factorisation", "sujet")
    montre(a, "À rédiger")
    cache(a, "Date et barème")
    ouvrir_etape(a, "Équations", "sujet")
    a.toucher("Date et barème")
    montre(a, "Modifier l'évaluation")
    dater(a, "jj/mm/aaaa", "21/01/2027")
    a.capture("cours-s6-fiche")
    continuer(a)
    a.toucher("Enregistrer", -1)
    montre(a, "Évaluation à jour")
    tout_parti(a)
    attend_base(a, lambda: evaluation(a, "Équations", "eval_date"), "2027-01-21", "la date en base")


@scenario("S7 Une note arrivée d'abord : le changement de date est refusé, et dit", "my-courses", "enseignant", ecrit=True, ordre=21)
def date_refusee(a):
    ici = a.base(f"select id from evaluation where cours_id = '{cours()}' and eval_date = '2027-01-20'")
    ouvrir(a, EVALUATIONS, "Date et barème", cours=cours(), evaluation=ici, etape="sujet")
    couper_reseau(a)
    try:
        a.toucher("Date et barème")
        montre(a, "Modifier l'évaluation")
        dater(a, "jj/mm/aaaa", "22/01/2027")
        continuer(a)
        a.toucher("Enregistrer", -1)
        montre(a, "Évaluation à jour")
        # L'autre tablette : l'épreuve avancée à hier par la direction, puis une note.
        outils().base(f"update evaluation set eval_date = '2027-01-11' where id = '{ici}'")
        code, corps = api("POST", "/sync/academics/notes", {"authorId": poste()["id"], "notes": [
            {"evaluationId": ici, "studentId": eleves(a)[0], "pointsObtenus": 6, "statut": "NOTEE", "updatedAt": outils().maintenant()}]})
        a.verifie(code == 200, f"Note refusée : {code} {corps}")
    finally:
        rendre_reseau(a)
    montre(a, "Vos changements de date ou de barème ont été refusés", "une note est déjà saisie")
    a.capture("cours-s7-refus")
    a.verifie(a.base(f"select count(*) from note_evaluation where evaluation_id = '{ici}' and points_obtenus = 6") == "1", "La note est perdue.")
    a.toucher("J'ai compris")
    a.ne_voit_plus("ont été refusés")
    tout_parti(a)  # plus de « Conflit » en haut de l'écran


@scenario("S9 Au demi-point ; l'ancienne note 7,25 reste", "my-courses", "enseignant", ecrit=True, ordre=30)
def demi_point(a):
    ouvrir_etape(a, "Factorisation", "notes")
    montre(a, "Saisie des notes")
    vide = a.champs().index("")
    a.taper("6,3", champ=vide)
    montre(a, "1 note à revoir")
    a.taper("6,5", champ=vide)
    a.ne_voit_plus("note à revoir")
    avant = saisies(a, "Factorisation")
    a.toucher("Enregistrer", -1)
    tout_parti(a)
    attend_base(a, lambda: saisies(a, "Factorisation"), avant + 1, "la note en base")
    a.verifie(a.base(f"select count(*) from note_evaluation where evaluation_id = '{evaluation(a, 'Factorisation')}' and points_obtenus = 6.5") != "0", "6,5 absent.")
    a.capture("cours-s9-notes")
    ouvrir_etape(a, "Polynômes", "notes")
    a.attendre(lambda: "7,25" in a.champs(), "la note 7,25")


@scenario("S10 Publier, puis corriger une note : le motif est exigé et gardé", "my-courses", "enseignant", ecrit=True, ordre=40)
def corriger_publiee(a):
    ouvrir_etape(a, "Factorisation", "publication")
    montre(a, "notes restent à saisir avant de publier")
    ouvrir_etape(a, "Puissances", "notes")
    a.attendre(lambda: a.champs(), "la grille")
    ancien = a.champs()[0]
    nouveau = "15,5" if ancien != "15,5" else "14,5"
    a.taper(nouveau, champ=0)
    a.toucher("Corriger", -1)
    montre(a, "Corriger une note publiée")
    a.toucher("Corriger", -1)
    montre(a, "Écrivez un motif")
    a.taper("Erreur de report", champ=len(a.champs()) - 1)
    a.ne_voit_plus("Écrivez un motif")
    a.capture("cours-s10-motif")
    a.toucher("Corriger", -1)
    tout_parti(a)
    attend_base(a, lambda: a.base("select motif || '|' || trim(trailing '.' from trim(trailing '0' from points_apres::text)) from note_correction where "
                                  f"evaluation_id = '{evaluation(a, 'Puissances')}'"), f"Erreur de report|{nouveau.replace(',', '.')}", "la correction en base")


@scenario("S11 Donner à une autre classe : une copie indépendante", "my-courses", "enseignant", ecrit=True, ordre=45)
def donner(a):
    ouvrir_etape(a, "Équations", "sujet")
    source = evaluation(a, "Équations")
    a.toucher("Donner à une autre classe")
    montre(a, "Créer l'évaluation", "Elle est créée en brouillon")
    a.capture("cours-s11-donner")
    dater(a, "jj/mm/aaaa", "25/01/2027")
    a.toucher("Créer l'évaluation")
    montre(a, "Évaluation créée pour")
    tout_parti(a)
    lue = lignes(a, "select e.brouillon, e.source_evaluation_id from evaluation e where e.eval_date = '2027-01-25' "
                    f"and e.cours_id = '{cours(classe=SEPTIEME_B)}'")
    a.verifie(lue == [["t", source]], f"En base : {lue}, source attendue {source}")


@scenario("S12 Remplir puis Annuler : la séance redevient vide", "class-journal", "enseignant", ecrit=True, ordre=50)
def remplir_annuler(a):
    ouvrir(a, JOURNAL, "Mardi 12 janvier", jour=AUJOURDHUI)
    tout_parti(a)
    a.toucher("Remplir", 1)  # Algèbre, la deuxième heure : un chapitre au programme
    montre(a, "remplie avec")
    a.capture("cours-s12-remplie")
    a.toucher("Annuler", -1)
    pause()
    tout_parti(a)
    a.verifie(seance(a) in ("", "|"), f"En base : {seance(a)}")
    ouvrir(a, JOURNAL, "Mardi 12 janvier", jour=AUJOURDHUI)
    a.toucher("Remplir", 1)
    montre(a, "remplie avec")
    tout_parti(a)
    attend_base(a, lambda: seance(a, champ="chapitre_id is not null and objectif is not null"), "t", "la séance remplie en base")


@scenario("S13 Hors ligne : l'objectif seul survit à la fermeture, puis part", "class-journal", "enseignant", ecrit=True, ordre=60)
def hors_ligne(a):
    ouvrir(a, JOURNAL, "Mercredi 13 janvier", jour=DEMAIN)
    tout_parti(a)
    avant = a.base("select count(*) from journal_seance")
    couper_reseau(a)
    try:
        a.toucher("Préparer")  # la première heure, sans chapitre prévu : la saisie s'ouvre
        a.toucher("Écrire librement")
        a.attendre(lambda: a.champs(), "les champs de la séance")
        a.taper("Lire un texte court à voix haute", champ=0)
        montre(a, "Il manque")
        pause(2)
        a.capture("cours-s13-saisie")
        a.redemarrer()
        ouvrir(a, JOURNAL, "Mercredi 13 janvier", jour=DEMAIN)
        montre(a, "Compléter", "0 sur 7 séances")
        a.verifie(a.base("select count(*) from journal_seance") == avant, "Parti sans réseau ?")
    finally:
        rendre_reseau(a)
    attend_base(a, lambda: a.base("select coalesce(objectif, '') || '|' || coalesce(contenu, '') from journal_seance "
                                  f"where date_seance = '{DEMAIN}' and objectif is not null"),
                "Lire un texte court à voix haute|", "l'objectif en base", 90)
    montre(a, "0 sur 7 séances")
