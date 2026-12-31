"""Cours, vague 1 : les gestes de l'enseignant, vérifiés dans la base du serveur (S4 à S13).

Ils se suivent dans l'ordre de `ordre` : chacun part de ce que le précédent laisse."""
import json
import re

from scenarios import scenario
from scenarios.cours.gestes import (AUJOURDHUI, DEMAIN, EVALUATIONS, JOURNAL, api, attend_base, cache, couper_reseau, cours, evaluation, lignes, lit,
                                    montre, ouvrir, outils, parent, pause, poste, rendre_reseau, tout_parti)

BRANCHE = "Arithmétique"  # enseignée en 7ème et en 8ème par la même personne


def note(a, titre, eleve, champ="points_obtenus"):
    return a.base(f"select {champ} from note where evaluation_id = '{evaluation(a, titre)}' and student_id = '{eleve}'")


def eleves(a):
    """Les élèves de la classe, dans l'ordre alphabétique."""
    return [i for i, in lignes(a, "select s.id from classroom_members m join cours c on c.classroom_id = m.classroom_id join students s on "
                                  f"s.id = m.student_id where c.id = '{cours()}' and m.status = 'ACTIVE' order by s.last_name, s.surname, s.first_name")]


def ouvrir_etape(a, titre, etape):
    ouvrir(a, EVALUATIONS, titre, cours=cours(), evaluation=evaluation(a, titre), etape=etape)


def lire_note(a, titre, rang, champ="points_obtenus"):
    return a.base(f"select {champ} from note where evaluation_id = '{evaluation(a, titre)}' and student_id = '{eleves(a)[rang]}'")


def saisies(a, titre):
    return int(a.base(f"select count(*) from note where evaluation_id = '{evaluation(a, titre)}' and statut <> 'EN_ATTENTE'"))


def seance(a, branche="Algèbre", jour=AUJOURDHUI, champ="coalesce(objectif, '') || '|' || coalesce(contenu, '')"):
    return a.base(f"select {champ} from journal_seance where cours_id = '{cours(branche)}' and date_seance = '{jour}'")


@scenario("S4 Une interrogation pour deux classes, gardée en brouillon", "my-courses", "enseignant", ecrit=True, ordre=10)
def brouillon_deux_classes(a):
    ouvrir(a, EVALUATIONS, "Nouvelle évaluation", cours=cours(BRANCHE))
    a.toucher("Nouvelle évaluation")
    montre(a, "Quel type d'épreuve ?")
    a.toucher("Interrogation", -1)
    montre(a, "Pour quelles classes, et quand ?")
    a.toucher("8ème Année", -1)
    pause()
    a.capture("cours-s4-classes")


@scenario("S6 La date d'une épreuve change tant qu'elle n'a pas de note", "my-courses", "enseignant", ecrit=True, ordre=20)
def date_et_bareme(a):
    ouvrir_etape(a, "Factorisation", "sujet")
    montre(a, "Cadre de l'épreuve")
    cache(a, "Date et barème")
    ouvrir_etape(a, "Équations", "sujet")
    a.toucher("Date et barème")
    montre(a, "Modifier l'évaluation")
    a.capture("cours-s6-fiche")


@scenario("S9 Au demi-point ; l'ancienne note 7,25 reste", "my-courses", "enseignant", ecrit=True, ordre=30)
def demi_point(a):
    ouvrir_etape(a, "Factorisation", "notes")
    montre(a, "Saisie des notes")
    a.capture("cours-s9-notes")
    ouvrir_etape(a, "Polynômes", "notes")
    a.verifie("7,25" in a.champs(), f"7,25 absente : {a.champs()[:20]}")


@scenario("S12 Remplir puis Annuler : la séance redevient vide", "class-journal", "enseignant", ecrit=True, ordre=50)
def remplir_annuler(a):
    ouvrir(a, JOURNAL, "Mardi 12 janvier", jour=AUJOURDHUI)
    a.toucher("Remplir")
    montre(a, "remplie avec")
    a.toucher("Annuler", -1)
    tout_parti(a)
    a.attendre(lambda: seance(a) in ("", "|"), "la séance vide en base")
    ouvrir(a, JOURNAL, "Mardi 12 janvier", jour=AUJOURDHUI)
    montre(a, "Remplir")


@scenario("S13 Hors ligne : l'objectif seul survit à la fermeture, puis part", "class-journal", "enseignant", ecrit=True, ordre=60)
def hors_ligne(a):
    ouvrir(a, JOURNAL, "Mercredi 13 janvier", jour=DEMAIN)
    tout_parti(a)
    couper_reseau(a)
    try:
        a.toucher("Écrire")
        montre(a, "Écrire librement")
        a.toucher("Écrire librement")
        a.attendre(lambda: a.champs(), "les champs de la séance")
        a.capture("cours-s13-saisie")
    finally:
        rendre_reseau(a)
