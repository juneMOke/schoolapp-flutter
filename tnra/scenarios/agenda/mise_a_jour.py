"""Mise à jour et ancienne application (DR5, DR6). Les exécutables d'avant se
compilent à part et se désignent par TNRA_AVANT (la version qui précède Agenda
v2) et TNRA_V1 (la version en service) ; sans eux, ces scénarios n'existent pas."""
import os
import time
from datetime import date

from scenarios.agenda.annee import ANNEE, SUIVANT, _evenement, _saisir
from scenarios.agenda.gestes import (CALENDRIERS, HORAIRE, api, attend_base, calendrier, classe, couper_reseau, lit, montre, ouvrir,
                                     rendre_reseau, scene, tout_parti)
from scenarios.agenda.horaire import C7, JOURS, HEURES, abandonner, cases, noms, point, possible

PAGE, QUI = "agenda-mise-a-jour", "direction"
VERSIONS = {nom: os.environ[cle] for nom, cle in (("avant", "TNRA_AVANT"), ("v1", "TNRA_V1")) if os.path.exists(os.environ.get(cle, ""))}


def _installe(a, nom, version):
    a.installer(nom, version=version)
    a.ecole = None
    a.connexion(QUI)
    a.charge()


def _agenda(a, jour, nature, titre):
    """Un événement saisi dans l'application ouverte, ancienne ou non."""
    _saisir(a, jour, nature, titre)
    a.toucher("Ajouter", -1)
    montre(a, "Événement ajouté")


def _pose(a, matiere):
    """« Créer l'emploi du temps » de la 7e CTEB C, puis un cours sur un créneau libre."""
    ouvrir(a, HORAIRE, C7, classe=classe(C7))
    a.format((1440, 2300))
    a.charge()
    a.toucher("Créer l'emploi du temps")
    montre(a, "Cours à placer")
    ou = possible(a, C7, matiere, [(j, h) for h in HEURES for j in JOURS])[0]
    a.toucher_point(*point(a, *ou))
    montre(a, "Choisissez le cours à placer")
    a.toucher(matiere, -1)
    a.ne_voit_plus("Choisissez le cours à placer")
    return ou


def _dr5(nom):
    @scene("A", f"mettre à jour depuis « {nom} », un événement et un brouillon en attente", PAGE, QUI, ecrit=True, ordre=95)
    def dr5(a):
        titre, appareil = f"TNRA DR5 {nom}", f"dr5-{nom}-{int(time.time())}"
        abandonner(a, C7)
        _installe(a, appareil, VERSIONS[nom])
        for page in (CALENDRIERS, HORAIRE):  # tout descend avant la coupure
            a.aller(page)
            a.charge()
        couper_reseau(a)
        try:
            # `ouvrir` rétablit le relais : l'application, elle, se sait coupée.
            _agenda(a, date(2027, 2, 12), "Vie de l'école", titre)
            ou = _pose(a, "Français")
            a.relais.debrancher()
            a.verifie(_evenement(a, ANNEE, titre) == "0" and not cases(a, C7, "DRAFT"), "Hors ligne, rien ne devait partir.")
            attente = a.session()["attente"]
            a.verifie(attente >= 2, f"{attente} envoi en attente avant la mise à jour")

            a.installer(appareil)
            a.ordre("reseau", on=0)
            a.attendre(lambda: a.adresse() not in ("/login", "/splash"), "la session, gardée par la mise à jour", 60)
            vu = a.session()
            a.verifie(vu["attente"] == attente and vu["erreurs"] == 0, f"Les envois devaient attendre, intacts : {vu}")
            a.format("poste")
            a.aller(CALENDRIERS, annee=ANNEE, mois="2027-02", vue="list")
            montre(a, titre)
            a.aller(HORAIRE, classe=classe(C7))
            montre(a, "Brouillon", "Cours à placer")
        finally:
            rendre_reseau(a)
        attend_base(a, lambda: _evenement(a, ANNEE, titre), "1", "l'événement en attente", 120)
        attend_base(a, lambda: noms(cases(a, C7, "DRAFT")), {ou: "Français"}, "le brouillon en attente", 120)
        tout_parti(a)
    dr5.__name__ = f"dr5_{nom}"
    return dr5


for _nom in VERSIONS:
    _dr5(_nom)


if "v1" in VERSIONS:
    @scene("A", "la version en service travaille encore, puis se met à jour", PAGE, QUI, ecrit=True, ordre=96)
    def dr6(a):
        appareil = f"dr6-{int(time.time())}"
        abandonner(a, C7)
        _installe(a, appareil, VERSIONS["v1"])
        ouvrir(a, CALENDRIERS, annee=SUIVANT)
        montre(a, SUIVANT)
        # Un refus qu'elle ne connaît pas ne retient pas ce qui suit.
        _agenda(a, date(2026, 12, 25), "Examens", "TNRA DR6 Noël")
        _agenda(a, date(2027, 2, 12), "Vie de l'école", "TNRA DR6 sortie")
        attend_base(a, lambda: _evenement(a, ANNEE, "TNRA DR6 sortie"), "1", "l'événement de la version en service", 90)
        a.verifie(_evenement(a, ANNEE, "TNRA DR6 Noël") == "0", "L'examen de Noël devait être refusé.")
        ou = _pose(a, "Français")
        attend_base(a, lambda: noms(cases(a, C7, "DRAFT")), {ou: "Français"}, "le cours posé par la version en service", 90)
        a.attendre(lambda: a.session()["attente"] == 0, "la file vide", 60)

        code, corps = api("DELETE", f"/calendar/calendars/{calendrier(a, SUIVANT)}?revision={calendrier(a, SUIVANT, 'revision')}")
        a.verifie(code in (200, 204), f"Suppression par l'autre poste : {code} {corps}")
        a.installer(appareil)
        a.attendre(lambda: a.adresse() not in ("/login", "/splash"), "la session, gardée par la mise à jour", 60)
        ouvrir(a, CALENDRIERS, "Calendriers scolaires")
        a.attendre(lambda: SUIVANT not in [t.strip() for t in lit(a)], "le brouillon supprimé a disparu", 90)
        ouvrir(a, HORAIRE, C7, classe=classe(C7))
        montre(a, "Brouillon", "Cours à placer")
