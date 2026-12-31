"""S15 : la mise à jour. L'exécutable de la v1 se compile à part, avec les mêmes ports, et se
désigne par TNRA_AVANT ; sans lui, ce scénario n'existe pas."""
import os
import time

from scenarios import scenario
from scenarios.cours.gestes import (ALGEBRE, AUJOURDHUI, EVALUATIONS, JOURNAL, attend_base, couper_reseau, cours, evaluation, lit, montre,
                                    ouvrir, rendre_reseau, tout_parti)

V1 = os.environ.get("TNRA_AVANT", "")
ANCIENNE = "2026-12-08"  # une séance écrite avant la règle de l'évaluation


def _ouvrir_cours(a):
    a.aller("/home")
    time.sleep(1)
    a.aller(EVALUATIONS)
    a.toucher(ALGEBRE)
    time.sleep(3)


def _cours_v1(a):
    """Une évaluation ouverte dans la v1, une fois ses notes et ses élèves descendus."""
    def pret():
        _ouvrir_cours(a)
        if not any("/68 notes" in t and not t.startswith("0/") for t in lit(a)):
            return False
        a.toucher("Factorisation")
        time.sleep(3)
        return "Saisie des notes" in lit(a)
    a.attendre(pret, "les notes et les élèves sur l'appareil v1", 180)


def _notes(a, titre="Factorisation"):
    return a.base("select count(*) || '|' || count(*) filter (where points_obtenus = 7.25) from note_evaluation "
                  f"where evaluation_id = '{evaluation(a, titre)}' and statut = 'NOTEE'")


def _seances(a, jour):
    return a.base("select coalesce(string_agg(md5(concat_ws('|', id, chapitre_id, cb, objectif, contenu, strategie, ressources, evaluation, "
                  f"observation)), ',' order by id), '') from journal_seance where date_seance = '{jour}'")


if os.path.exists(V1):
    @scenario("S15 Mise à jour depuis la v1, des saisies encore en attente", "my-courses", "enseignant", ecrit=True, ordre=90)
    def mise_a_jour(a):
        appareil = f"maj-{int(time.time())}"
        a.installer(appareil, version=V1)
        a.ecole = None
        a.connexion("enseignant")
        _cours_v1(a)
        (notees, quarts), ancienne = map(int, _notes(a).split("|")), _seances(a, ANCIENNE)
        nouvelle = f"from evaluation where cours_id = '{cours()}' and eval_date = '{AUJOURDHUI}'"
        annoncees = int(a.base("select count(*) " + nouvelle + " and not brouillon and annonce_le is not null"))
        en_tout = int(a.base("select count(*) " + nouvelle))
        musique = f"from journal_seance where date_seance = '{AUJOURDHUI}' and objectif = 'Chanter juste'"
        # La v1 lit la liste des élèves en ligne : la grille s'ouvre avant la coupure.
        a.toucher("Saisie des notes")
        montre(a, "Enregistrer les notes")
        couper_reseau(a)
        try:
            a.taper("7,25", champ=a.champs().index(""))
            a.toucher("Enregistrer les notes")
            time.sleep(2)
            a.fermer()
            a.toucher("Retour à l'évaluation")
            a.toucher("Retour au cours")
            a.toucher("Nouvelle évaluation")
            a.toucher("Créer l'évaluation")
            a.attendre(lambda: a.session()["attente"] >= 2, "la note et l'évaluation en attente")
            a.aller(JOURNAL)
            a.toucher("Musique")
            montre(a, "Compétence de base")
            a.taper("Chanter juste", champ=1)
            a.taper("La gamme de do", champ=2)
            a.capture("cours-s15-v1")
            a.toucher("Enregistrer", -1)
            time.sleep(2)
            attente = a.session()["attente"]
            a.verifie(attente >= 3, f"{attente} envoi en attente avant la mise à jour")
            a.verifie(a.base("select count(*) " + nouvelle) == str(en_tout), "Hors ligne, rien ne devait partir.")

            a.installer(appareil)
            a.ordre("reseau", on=0)
            a.attendre(lambda: a.adresse() not in ("/login", "/splash"), "la session, gardée par la mise à jour", 60)
            vu = a.session()
            a.verifie(vu["attente"] == attente and vu["erreurs"] == 0, f"Les envois devaient attendre, intacts : {vu}")
            ouvrir(a, JOURNAL, "Mardi 12 janvier", jour=AUJOURDHUI)
            montre(a, "La gamme de do")
            a.capture("cours-s15-v2")
        finally:
            rendre_reseau(a)
        attend_base(a, lambda: a.base("select count(*) " + nouvelle + " and not brouillon and annonce_le is not null"), str(annoncees + 1), "l'évaluation v1, annoncée", 120)
        attend_base(a, lambda: _notes(a), f"{notees + 1}|{quarts + 1}", "la note v1", 120)
        attend_base(a, lambda: a.base("select contenu " + musique), "La gamme de do", "la séance v1", 120)
        tout_parti(a)
        a.verifie(_seances(a, ANCIENNE) == ancienne, "L'ancienne séance a changé.")
        # Les chapitres redescendent une fois, avec leurs nouveaux champs.
        ouvrir(a, JOURNAL, "2. Équations du premier degré", jour=AUJOURDHUI)
        # La date de la règle est descendue aussi : sans évaluation, la séance n'est plus « renseignée ».
        montre(a, "Compléter", "0 sur 7 séances")
