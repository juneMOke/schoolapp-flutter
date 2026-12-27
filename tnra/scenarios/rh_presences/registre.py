"""Le Registre du jour en écriture (RJ1 à RJ20). Une seule matinée, jouée dans
l'ordre le vendredi 4 septembre : chaque geste se relit dans la base."""
import hashlib
import tempfile
from datetime import date
from pathlib import Path

from scenarios.rh_presences.gestes import (AUJOURDHUI, REGISTRE, a_l_heure, api, arrive, cache, jeu, lisse, montre, nom,
                                           ouvrir, pointage, pointer_ailleurs, poste, scene, sur_la_ligne, verrou_ailleurs,
                                           verrouille)

PAGE, QUI = "presences-registre", "direction"
JEUDI = date(2026, 9, 3)
MOTIFS = {"Maladie": "MALADIE", "Transport / embouteillage": "TRANSPORT", "Deuil": "DEUIL",
          "Raison familiale": "FAMILLE", "Mission de service": "MISSION", "Formation": "FORMATION", "Autre": "AUTRE"}
PDF = b"%PDF-1.4\n1 0 obj<</Type/Catalog>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF\n"


def _chercher(a, texte):
    a.taper(texte, champ=0)
    a.charge()


def _liste(a, cle=None):
    """La liste détaillée ; elle a dix lignes par page, `cle` y est cherché."""
    ouvrir(a, REGISTRE, "Agent · heures", vue="list")
    if cle:
        _chercher(a, cle)


def _justifier(a, cle):
    _liste(a, cle)
    sur_la_ligne(a, nom(cle), "Justifier")
    montre(a, f"Justifier — {nom(cle)}")


@scene("A", "arrivé : à l'heure jusqu'à la tolérance, en retard après", PAGE, QUI, ecrit=True, ordre=10)
def rj1(a):
    ouvrir(a, REGISTRE, "À pointer")
    for heure, cle, statut, retard in (("07:16", "bokele", "PRESENT", 0), ("07:40", "kanku", "PRESENT", 0),
                                       ("07:41", "mputu", "RETARD", 11)):
        a_l_heure(AUJOURDHUI, heure)
        ouvrir(a, REGISTRE, nom(cle))
        sur_la_ligne(a, nom(cle), "Arrivé" if not retard else "Arrivé · en retard")
        montre(a, f"{nom(cle)} · {'en retard' if retard else 'présent'}")
        arrive(a, cle, status=statut, arrival_time=heure, late_minutes=retard)


@scene("A", "annuler rend l'état exact d'avant", PAGE, QUI, ecrit=True, ordre=11)
def rj2(a):
    a_l_heure(AUJOURDHUI, "07:20")
    ouvrir(a, REGISTRE, nom("kasongo"))
    sur_la_ligne(a, nom("kasongo"), "Arrivé")
    arrive(a, "kasongo", status="PRESENT")
    a.toucher("Annuler", -1)
    arrive(a, "kasongo", status="NONE", arrival_time=None)
    montre(a, nom("kasongo"))
    _liste(a)
    avant = pointage(a, "mbuyi")
    sur_la_ligne(a, nom("mbuyi"), "Présent")  # retoucher efface
    arrive(a, "mbuyi", status="NONE")
    a.toucher("Annuler", -1)
    apres = arrive(a, "mbuyi", status=avant["status"], arrival_time=avant["arrival_time"])
    a.verifie(all(apres[k] == avant[k] for k in ("departure_time", "late_minutes", "justification_reason")),
              f"Avant {avant}, après {apres}")


@scene("A", "absent sans motif, puis chacun des sept motifs", PAGE, QUI, ecrit=True, ordre=12)
def rj3(a):
    ouvrir(a, REGISTRE, nom("mwamba"))
    sur_la_ligne(a, nom("mwamba"), "Absent")
    montre(a, "L'absence est-elle justifiée ?")
    a.toucher("Absent · non justifié")
    arrive(a, "mwamba", status="ABSENT", justification_reason=None)
    for libelle, code in MOTIFS.items():
        _justifier(a, "mwamba")
        a.toucher(libelle, -1)
        a.toucher("Enregistrer", -1)
        arrive(a, "mwamba", status="ABSENT", justification_reason=code)
        montre(a, f"Justifié · {libelle}")
    _justifier(a, "mwamba")
    a.toucher("Retirer la justification")
    arrive(a, "mwamba", justification_reason=None)


@scene("A", "la pièce jointe : importée, lue au serveur, retirée", PAGE, QUI, ecrit=True, ordre=13)
def rj7(a):
    agent = jeu().rh.fixe("mwamba")

    def pieces(vivante=True):
        lu = a.base("select id, sha256 from staff_attendance_documents where staff_member_id = "
                    f"'{agent}' and removed_at is {'' if vivante else 'not '}null order by server_updated_at")
        return [l.split("|") for l in lu.splitlines()]
    with tempfile.TemporaryDirectory() as d:
        fichier = Path(d) / "certificat.pdf"
        fichier.write_bytes(PDF)
        a.fichier(fichier)
        _justifier(a, "mwamba")
        a.toucher("Maladie", -1)
        a.taper("Certificat remis", champ=len(a.champs()) - 1)
        a.toucher("Importer", -1)
        montre(a, "certificat.pdf", "Jointe à l'enregistrement")
        a.toucher("Enregistrer", -1)
        arrive(a, "mwamba", justification_reason="MALADIE", justification_note="Certificat remis")
        (ident, empreinte), = a.attendre(pieces, "la pièce au serveur")
        a.verifie(empreinte == hashlib.sha256(PDF).hexdigest(), f"Empreinte {empreinte}")
        code, octets = api("GET", f"/hr/staff-attendance-documents/{ident}/content")
        a.verifie(code == 200 and octets == PDF, f"Octets rendus : {code}")
    _justifier(a, "mwamba")
    montre(a, "certificat.pdf")
    a.toucher("Retirer", -1)
    a.toucher("Enregistrer", -1)
    a.attendre(lambda: not pieces() and pieces(False), "le retrait au serveur")
    a.verifie(pointage(a, "mwamba")["justification_reason"] == "MALADIE", "Le motif est parti avec la pièce.")


@scene("A", "corriger l'heure reclasse ; départ avant l'arrivée refusé", PAGE, QUI, ecrit=True, ordre=14)
def rj5(a):
    _liste(a)
    sur_la_ligne(a, nom("mbuyi"), "07:14")
    a.taper("08:05", champ=len(a.champs()) - 1)
    montre(a, "Classé en retard de 35 min")
    a.toucher("Valider", -1)
    arrive(a, "mbuyi", status="RETARD", arrival_time="08:05", late_minutes=35)
    sur_la_ligne(a, nom("mbuyi"), "départ")
    a.taper("08:00", champ=len(a.champs()) - 1)
    a.toucher("Valider", -1)
    a.verifie(pointage(a, "mbuyi")["departure_time"] is None, "Un départ avant l'arrivée est passé.")
    sur_la_ligne(a, nom("mbuyi"), "départ")  # le refus a fermé la fenêtre
    a.taper("12:40", champ=len(a.champs()) - 1)
    a.toucher("Valider", -1)
    arrive(a, "mbuyi", departure_time="12:40")
    sur_la_ligne(a, nom("mbuyi"), "12:40")
    a.toucher("Effacer le départ")
    arrive(a, "mbuyi", departure_time=None)


@scene("A", "la liste : « Retard » demande l'heure", PAGE, QUI, ecrit=True, ordre=15)
def rj6(a):
    _liste(a)
    sur_la_ligne(a, nom("kasongo"), "Retard")
    montre(a, "Heure d'arrivée")
    a.taper("07:55", champ=len(a.champs()) - 1)
    a.toucher("Valider", -1)
    arrive(a, "kasongo", status="RETARD", arrival_time="07:55", late_minutes=25)
    sur_la_ligne(a, nom("kasongo"), "Retard")
    arrive(a, "kasongo", status="NONE")


@scene("A", "« Tous présents » ne touche que les visibles non pointés", PAGE, QUI, ecrit=True, ordre=16)
def rj4(a):
    ouvrir(a, REGISTRE, "Tous présents")
    _chercher(a, "kasongo")
    a.toucher("Tous présents")
    arrive(a, "kasongo", status="PRESENT")
    a.verifie((pointage(a, "tshibangu") or {}).get("status") in (None, "NONE"), "Un agent hors du filtre a été pointé.")
    a.toucher("Annuler", -1)
    arrive(a, "kasongo", status="NONE")


@scene("A", "réseau coupé : tout attend, puis part", PAGE, QUI, ecrit=True, ordre=17)
def rj11(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    ouvrir(a, REGISTRE, nom("tshibangu"))
    a.relais.couper()
    for cle in ("tshibangu", "kasongo"):
        sur_la_ligne(a, nom(cle), "Arrivé")
        montre(a, f"{nom(cle)} · présent")
    montre(a, "2 sur la tablette")
    a.verifie((pointage(a, "tshibangu") or {}).get("status") in (None, "NONE"), "Un pointage est passé sans réseau.")
    a.relais.retablir()
    a.toucher_point(600, 34)
    for cle in ("tshibangu", "kasongo"):
        arrive(a, cle, delai=120, status="PRESENT")


@scene("A", "deux postes, un agent : la saisie la plus récente gagne", PAGE, QUI, ecrit=True, ordre=18)
def rj13(a):
    code, _ = pointer_ailleurs("ngoyi", {"status": "RETARD", "arrivalTime": "07:58", "lateMinutes": 28}, heure="07:59")
    a.verifie(code in (200, 201), f"Second poste : {code}")
    a_l_heure(AUJOURDHUI, "08:00")
    _liste(a, "ngoyi")
    montre(a, "07:58")


@scene("A", "réglages : la tolérance change, les anciens pointages restent", PAGE, QUI, ecrit=True, ordre=19)
def rj15(a):
    avant = pointage(a, "mputu", date(2026, 9, 2))
    ouvrir(a, REGISTRE, "tolérance 10 min")
    a.toucher("Début 07:30 · tolérance 10 min")
    a.toucher("15 min", -1)
    a.toucher("Enregistrer", -1)
    montre(a, "tolérance 15 min")
    a.verifie(pointage(a, "mputu", date(2026, 9, 2)) == avant, "Un ancien pointage a changé.")
    code, _ = api("PUT", "/sync/staff-attendance-settings",
                  {"authorId": poste("ACADEMIC_ADMIN")["id"],
                   "settings": {"startTime": "07:30", "toleranceMinutes": 10,
                                "clientUpdatedAt": jeu().a(AUJOURDHUI, "08:10")}}, role="ACADEMIC_ADMIN")
    a.verifie(code == 403, f"Le préfet règle le pointage : {code}")


@scene("A", "un autre poste valide pendant qu'une arrivée attend", PAGE, QUI, ecrit=True, ordre=20)
def rj19(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    ouvrir(a, REGISTRE, nom("lokwa"))
    a.relais.couper()
    sur_la_ligne(a, nom("lokwa"), "Arrivé")
    code, corps = verrou_ailleurs("VALIDATE_DAY")
    a.verifie(code in (200, 201), f"Validation ailleurs : {code} {corps}")
    a.relais.retablir()
    _liste(a)
    montre(a, "Refusé : jour déjà validé", delai=120)
    a.verifie((pointage(a, "lokwa") or {}).get("status") in (None, "NONE"), "Le pointage refusé est au serveur.")
    verrou_ailleurs("REOPEN_DAY", motif="Reprise du registre")
    # Page ouverte, la réouverture se lit au cycle complet (~15 min) ; rouvrir la page la lit aussitôt.
    _liste(a)
    a.attendre(lambda: (pointage(a, "lokwa") or {}).get("status") in ("PRESENT", "RETARD"),
               "le pointage gardé, reparti après la réouverture", 120)
    montre(a, "Valider le rapport", delai=120)


@scene("A", "valider avec des non-pointés : un choix, puis tout est figé", PAGE, QUI, ecrit=True, ordre=21)
def rj8_rj9(a):
    _liste(a)
    a.toucher("Valider le rapport")
    montre(a, "Que faire des non-pointés ?")
    a.toucher("Les laisser à pointer")
    a.toucher("Valider le rapport", -1)
    a.attendre(lambda: verrouille(a), "le jour validé au serveur")
    _liste(a, "ngoyi")
    montre(a, "Rapport journalier validé")
    avant = pointage(a, "ngoyi")
    sur_la_ligne(a, nom("ngoyi"), "Absent")
    montre(a, "Rouvrez le rapport pour modifier un pointage")
    a.verifie(pointage(a, "ngoyi") == avant, "Un jour validé a été modifié.")
    # Une justification passe encore, jusqu'à la clôture du mois.
    sur_la_ligne(a, nom("ngoyi"), "Justifier")
    a.toucher("Deuil", -1)
    a.toucher("Enregistrer", -1)
    arrive(a, "ngoyi", justification_reason="DEUIL")
    a.toucher("Rouvrir")
    a.attendre(lambda: not verrouille(a), "la réouverture au serveur")


@scene("A", "un jour sans classe se passe, un jour à venir se refuse", PAGE, QUI, ordre=30)
def rj14(a):
    ouvrir(a, REGISTRE, "Jeudi 3 septembre", jour=str(JEUDI))
    ouvrir(a, REGISTRE, "Vendredi 4 septembre", jour="2026-09-08")


@scene("A", "filtres, recherche et adresse rouverte", PAGE, QUI, ordre=31)
def rj18(a):
    _liste(a)
    _chercher(a, "kalala")
    montre(a, nom("kalala"))
    cache(a, nom("mbuyi"), "Invisible")
    _chercher(a, "zzz")
    montre(a, "Tout afficher")
    a.toucher("Tout afficher")
    montre(a, nom("mbuyi"))


@scene("A", "rouvrir, corriger et revalider hors ligne : tout part dans l'ordre", PAGE, QUI, ecrit=True, ordre=22)
def rj10(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    verrou_ailleurs("VALIDATE_DAY")
    ouvrir(a, REGISTRE, "Rouvrir", vue="list")
    a.relais.couper()
    a.toucher("Rouvrir")
    montre(a, "Valider le rapport")
    _chercher(a, "nsimba")
    sur_la_ligne(a, nom("nsimba"), "Absent")
    a.toucher("Absent · non justifié")
    montre(a, f"{nom('nsimba')} · absent")
    a.toucher("Valider le rapport")
    a.toucher("Les laisser à pointer")
    a.toucher("Valider le rapport", -1)
    montre(a, "Rapport journalier validé")
    a.verifie(verrouille(a), "La réouverture est passée sans réseau.")
    a.relais.retablir()
    arrive(a, "nsimba", delai=120, status="ABSENT")
    a.attendre(lambda: verrouille(a), "le jour revalidé au serveur", 60)
    cache(a, "Refusé")
    verrou_ailleurs("REOPEN_DAY", motif="Suite du TNRA")


@scene("A", "réponse perdue, puis serveur en panne : aucune ligne en double", PAGE, QUI, ecrit=True, ordre=23)
def rj12(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    route = r"POST .*/sync/staff-attendance$"
    ouvrir(a, REGISTRE, nom("mputu"), vue="list")
    for panne in (lambda: a.relais.perdre_reponse(route), lambda: a.relais.repondre(503, route)):
        panne()
        sur_la_ligne(a, nom("mputu"), "Absent")
        a.toucher("Absent · non justifié")
        arrive(a, "mputu", delai=120, status="ABSENT")
        montre(a, "En ligne", delai=120)
        a.relais.retablir()
        sur_la_ligne(a, nom("mputu"), "Présent")
        arrive(a, "mputu", delai=120, status="PRESENT")
    a.verifie(a.base("select count(*) from staff_attendance_records where staff_member_id = "
                     f"'{jeu().rh.fixe('mputu')}' and work_date = '{AUJOURDHUI}'") == "1", "Une ligne en double.")


@scene("A", "quitter un jour touché non validé : trois choix", PAGE, QUI, ecrit=True, ordre=24)
def rj16(a):
    _liste(a)
    sur_la_ligne(a, nom("kanku"), "Absent")
    a.toucher("Absent · non justifié")
    arrive(a, "kanku", status="ABSENT")
    a.aller("/home")
    montre(a, "Rapport pas encore validé")
    a.toucher("Rester", -1)
    a.attendre(lambda: REGISTRE in a.adresse(), "le registre, resté ouvert")
    a.aller("/home")
    a.toucher("Quitter sans valider", -1)
    a.attendre(lambda: a.adresse() == "/home", "l'accueil")
    a.verifie(not verrouille(a), "Le jour s'est validé tout seul.")


@scene("A", "vacataire à l'heure : des heures, jamais « à compléter »", PAGE, QUI, ecrit=True, ordre=25)
def rj17(a):
    _liste(a)
    sur_la_ligne(a, nom("kiala"), "Présent")
    arrive(a, "kiala", status="PRESENT")
    # Les heures ne viennent pas de l'emploi du temps (U12) : elles se saisissent.
    y = next(l[1] for l in a.lignes() if nom("kiala") in lisse(l[4]))
    x, yy, w, h, _ = next(l for l in a.lignes() if lisse(l[4]) == "0 h" and abs(l[1] - y) < 34)
    a.toucher_point(x + w + 22, yy + h // 2)
    a.attendre(lambda: (pointage(a, "kiala") or {}).get("worked_minutes"), "des heures prestées au serveur")
    sur_la_ligne(a, nom("kiala"), "Présent")
    arrive(a, "kiala", status="NONE")
    code, recap = api("GET", "/hr/attendance-stats/recap?month=2026-09")
    sienne = next(l for l in recap["staff"] if l["staffMemberId"] == jeu().rh.fixe("kiala"))
    a.verifie(code == 200 and sienne["unscored"] == 0, f"Un vacataire à compléter : {sienne}")
