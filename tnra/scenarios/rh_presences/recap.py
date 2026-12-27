"""Le Récapitulatif pour la paie (RP1 à RP19). En B, le parcours de clôture se
joue dans l'ordre : trancher, clore, refuser, rouvrir."""
import json
import re
import uuid
from datetime import date

from scenarios.rh_presences.gestes import (AUJOURDHUI, FICHE, RECAP, REGISTRE, api, arrive, cache, jeu, lisse, lit,
                                           montre, nom, ouvrir, pointer_ailleurs, poste, scene, sur_la_ligne, verrou_ailleurs,
                                           verrouille)

PAGE, QUI = "presences-recap", "direction"
PDF = b"%PDF-1.4\n1 0 obj<</Type/Catalog>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF\n"
MOIS, DEBUT = AUJOURDHUI.strftime("%Y-%m"), AUJOURDHUI.replace(day=1)


def _recap(mois=MOIS, role="DIRECTION"):
    code, corps = api("GET", f"/hr/attendance-stats/recap?month={mois}", role=role)
    assert code == 200, f"Récapitulatif {mois} : {code} {corps}"
    return corps


def _montant(cents, devise):
    entier, reste = divmod(abs(cents), 100)
    fin = rf",{reste:02d}" if reste else r"(,00)?"
    return re.compile(f"{entier:,}".replace(",", r"\s?") + fin + (r"\s?\$" if devise == "USD" else r"\s?(FC|CDF)"))


def _equation(a, recap):
    for m in recap["totals"]["amounts"]:
        montre(a, _montant(m["grossInCents"], m["currency"]), _montant(m["grossAfterAbsenceInCents"], m["currency"]))
        if m["absenceDeductionInCents"]:
            montre(a, _montant(m["absenceDeductionInCents"], m["currency"]))


def _page(a, attendu="Clôture du mois", **question):
    ouvrir(a, RECAP, attendu, **question)
    a.format((1440, 2400))


def _mois_clos(a):
    return verrouille(a, DEBUT, "MONTH")


def _verrous(a):
    return int(a.base("select count(*) from staff_attendance_locks where kind = 'MONTH' and period_start = "
                      f"'{DEBUT}' and school_id = (select school_id from staff_members where id = "
                      f"'{jeu().rh.fixe('mbuyi')}')"))


def _rouvrir_ailleurs(a):
    code, corps = verrou_ailleurs("REOPEN_MONTH", motif="Suite du TNRA")
    a.verifie(code in (200, 201), f"Réouverture : {code} {corps}")
    a.attendre(lambda: not _mois_clos(a), "le mois rouvert au serveur")


def _clore(a):
    a.toucher("Clôturer et transmettre")
    montre(a, "Transmettre", "à la Paie ?")
    if any("Je confirme" in t for t in lit(a)):
        a.toucher("Je confirme")
    a.toucher("Clôturer", -1)


@scene("AC", "l'équation, au centime et par devise", PAGE, QUI, ordre=80)
def rp1(a):
    recap = _recap()
    for m in recap["totals"]["amounts"]:
        a.verifie(m["grossInCents"] - m["absenceDeductionInCents"] == m["grossAfterAbsenceInCents"], f"Équation {m}")
        somme = sum(l["absenceDeductionInCents"] or 0 for l in recap["staff"] if l["currency"] == m["currency"])
        a.verifie(somme == m["absenceDeductionInCents"], f"Somme des lignes {somme}, total {m}")
    _page(a)
    _equation(a, recap)
    a.capture(f"presences-recap-{MOIS}")
    a.format("poste")


@scene("C", "retenue de chaque agent : salaire ÷ jours ouvrés × absences", PAGE, QUI, ordre=81)
def rp2(a):
    recap = _recap()
    jours, lignes = recap["workingDays"], [l for l in recap["staff"] if l["absenceDeductionInCents"]]
    a.verifie(lignes, "Aucune retenue en octobre : le jeu a changé.")
    _page(a, retenue="1")
    for l in lignes:
        attendu = (2 * l["baseInCents"] * l["unjustifiedAbsences"] + jours) // (2 * jours)
        a.verifie(attendu == l["absenceDeductionInCents"], f"{l['lastName']} : {l}, calcul {attendu}")
        montre(a, _montant(l["absenceDeductionInCents"], l["currency"]))
    cache(a, nom("mayala"))
    a.format("poste")


@scene("A", "pointage incomplet : un jour ouvre son registre", PAGE, QUI, ordre=82)
def rp3(a):
    _page(a)
    montre(a, "7 jours-agent non pointés")
    a.toucher("7 agents", -1)
    a.attendre(lambda: REGISTRE in a.adresse(), "le registre du 4 septembre")


@scene("A", "clôture fermée avant le dernier jour de classe", PAGE, QUI, ordre=83)
def rp5(a):
    _page(a)
    montre(a, "Possible à partir du mercredi 30 septembre 2026")
    a.toucher("Clôturer et transmettre")
    cache(a, "Transmettre septembre")
    code, corps = verrou_ailleurs("CLOSE_MONTH")
    a.verifie(code == 422, f"Clôture anticipée : {code} {corps}")
    a.verifie(not _mois_clos(a), "Le mois est clos.")


@scene("B", "trancher : justifier l'une, retenir les autres", PAGE, QUI, ecrit=True, ordre=10)
def rp4(a):
    avant = _recap()
    a.verifie(avant["totals"]["unjustifiedAbsences"] == 3, f"{avant['totals']}")
    _page(a)
    montre(a, "Des agents n'ont pas été pointés", "3 absences : justifier ou confirmer la retenue")
    a.toucher("Absences tranchées")
    sur_la_ligne(a, nom("mbala"), "Justifier")
    a.toucher("Maladie", -1)
    a.toucher("Enregistrer", -1)
    arrive(a, "mbala", date(2026, 9, 24), justification_reason="MALADIE")
    apres = a.attendre(lambda: (lambda r: r["totals"]["unjustifiedAbsences"] == 2 and r)(_recap()), "deux absences")
    _equation(a, apres)
    a.toucher("Retenir les 2")
    montre(a, "2 retenues confirmées")
    _page(a)
    montre(a, "2 retenues confirmées")
    a.verifie(_recap()["totals"] == apres["totals"], "Retenir a changé un montant.")
    a.format("poste")


@scene("B", "clôture sans réseau : le pointage en attente part avant elle", PAGE, QUI, ecrit=True, ordre=11)
def rp8_rp16(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    jour = date(2026, 9, 17)
    ouvrir(a, REGISTRE, nom("bokele"), jour=str(jour), vue="list")
    a.relais.couper()
    sur_la_ligne(a, nom("bokele"), "Justifier")
    a.toucher("Deuil", -1)
    a.toucher("Enregistrer", -1)
    ouvrir(a, RECAP, "Clôture du mois")
    a.format((1440, 2400))
    _clore(a)
    # Le relais coupé, la tablette reste reliée : elle dit « Envoi », pas « hors ligne ».
    montre(a, re.compile("Clôturé, en attente du réseau|Envoi à la Paie"))
    a.verifie(not _mois_clos(a), "La clôture est passée sans réseau.")
    a.relais.retablir()
    a.attendre(lambda: _mois_clos(a), "la clôture au serveur", 120)
    arrive(a, "bokele", jour, justification_reason="DEUIL")
    a.verifie(_verrous(a) == 1, "Plusieurs verrous pour un mois.")
    a.format("poste")


@scene("B", "mois clos : tout pointage refusé", PAGE, QUI, ecrit=True, ordre=12)
def rp10(a):
    for ligne in ({"status": "PRESENT", "arrivalTime": "07:20"},
                  {"status": "ABSENT", "justificationReason": "MALADIE"}):
        code, corps = pointer_ailleurs("mwamba", ligne, date(2026, 9, 11), "15:30")
        a.verifie(code == 422 and "MONTH_CLOSED" in str(corps), f"{ligne} : {code} {corps}")


def _joindre(cle, jour, role="DIRECTION"):
    """Une pièce déposée par un autre poste : (code, corps)."""
    agent = jeu().rh.fixe(cle)
    pointage = uuid.uuid5(uuid.UUID(agent), f"attendance:{jour}")
    qui, borne = poste(role), uuid.uuid4().hex
    fiche = json.dumps({"id": str(uuid.uuid4()), "authorId": qui["id"]})
    corps = (f"--{borne}\r\nContent-Disposition: form-data; name=\"metadata\"\r\nContent-Type: application/json\r\n\r\n"
             f"{fiche}\r\n--{borne}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"c.pdf\"\r\n"
             f"Content-Type: application/pdf\r\n\r\n").encode() + PDF + f"\r\n--{borne}--\r\n".encode()
    return api("POST", f"/sync/staff-attendance/{pointage}/documents", role=role,
               brut=(corps, f"multipart/form-data; boundary={borne}"))


@scene("B", "pièce jointe : refusée sur un mois clos, interdite sans le droit", PAGE, QUI, ecrit=True, ordre=12.5)
def rj20(a):
    code, corps = _joindre("bokele", date(2026, 9, 17))
    a.verifie(code == 422 and "MONTH_CLOSED" in str(corps), f"Mois clos : {code} {corps}")
    code, corps = _joindre("bokele", date(2026, 9, 17), role="ACCOUNTANT")
    a.verifie(code == 403, f"Comptabilité : {code} {corps}")


@scene("B", "rouvrir avec un motif, dans l'application", PAGE, QUI, ecrit=True, ordre=13)
def rp11(a):
    _page(a, "Rouvrir le mois")
    a.toucher("Rouvrir le mois")
    montre(a, "Rouvrir septembre 2026 ?")
    a.toucher("Rouvrir le mois", -1)
    montre(a, "Le motif est obligatoire.")
    a.taper("Heure de Mwamba à corriger", champ=len(a.champs()) - 1)
    a.toucher("Rouvrir le mois", -1)
    a.attendre(lambda: not _mois_clos(a), "le mois rouvert au serveur")
    a.format("poste")


@scene("B", "clôture refusée puis relancée ; réponse perdue : un seul verrou", PAGE, QUI, ecrit=True, ordre=14)
def rp9(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    route = r"POST .*/sync/staff-attendance-locks"
    _page(a)
    a.relais.repondre(403, route)
    _clore(a)
    montre(a, "L'envoi à la Paie a échoué", delai=90)
    a.verifie(not _mois_clos(a), "Le mois est clos malgré le refus.")
    a.relais.retablir()
    a.relais.perdre_reponse(route)
    _page(a)
    _clore(a)
    a.attendre(lambda: _mois_clos(a), "la clôture au serveur", 120)
    montre(a, "Mois clôturé et transmis à la Paie", delai=120)
    a.verifie(_verrous(a) == 1, "Plusieurs verrous pour un mois.")
    a.relais.retablir()
    a.format("poste")


@scene("C", "octobre se clôt le vendredi 30, et le dit des heures du 31", PAGE, QUI, ecrit=True, ordre=90)
def rp7(a):
    _page(a)
    for absence in _recap()["unjustifiedDays"]:
        a.verifie(absence["date"] < "2026-10-31", str(absence))
    a.toucher("Absences tranchées")
    a.toucher(next(t for t in a.textes() if t.startswith(("Retenir les", "Confirmer les"))), -1)
    a.toucher("Clôturer et transmettre")
    montre(a, "les heures prestées après le vendredi 30 ne pourront plus être pointées", "1 jour-agent non pointé sera")
    a.toucher("Je confirme")
    a.toucher("Clôturer", -1)
    a.attendre(lambda: _mois_clos(a), "octobre clos au serveur", 90)
    _rouvrir_ailleurs(a)
    a.format("poste")


@scene("C", "le samedi 24 : hors du taux, mais retenu", PAGE, QUI, ordre=84)
def rp12(a):
    recap = _recap()
    samedi = [d for d in recap["unjustifiedDays"] if d["date"] == "2026-10-24"]
    a.verifie(len(samedi) == 1 and not samedi[0]["classDay"] and samedi[0]["deductionInCents"] > 0, f"{samedi}")
    _page(a)
    a.toucher("Absences tranchées")
    montre(a, "samedi ou jour fermé : hors du taux, mais compté par la Paie")
    a.format("poste")


@scene("C", "filtres, recherche, sans résultat, ligne vers la fiche", PAGE, QUI, ordre=85)
def rp13(a):
    _page(a, contrat="conventionne")
    montre(a, nom("mbuyi"))
    cache(a, nom("mayala"))
    _page(a)
    a.taper("zzz", champ=0)
    montre(a, "Aucun agent trouvé")
    _page(a)
    a.taper("mbuyi", champ=0)
    a.attendre(lambda: not any(nom("mayala") in t for t in lit(a)), "la liste réduite à la recherche")
    a.toucher(a.attendre(lambda: next((t for t in a.textes() if lisse(t).casefold() == nom("mbuyi").casefold()), None),
                         "le nom de l'agent"))
    montre(a, "Le mois jour par jour")
    a.verifie("agent=" in a.adresse(), a.adresse())
    a.fermer()
    a.format("poste")


@scene("A", "août, d'avant la rentrée : le mois en cours", PAGE, QUI, ordre=86)
def rp14_avant_rentree(a):
    ouvrir(a, RECAP, "4 jours de classe à ce jour", mois="2026-08")


@scene("A", "l'école ne retient pas les absences", PAGE, "temoin", ordre=87)
def rp14_sans_retenue(a):
    _page(a, "retenue non activée dans la Paie")
    a.format("poste")


@scene("C", "réseau coupé : la même équation", PAGE, QUI, ordre=88)
def rp15(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    recap = _recap()
    _page(a)
    a.relais.couper()
    try:
        _page(a)
        montre(a, "Chiffres calculés sur cette tablette")
        _equation(a, recap)
    finally:
        a.relais.retablir()
        a.format("poste")


@scene("C", "réseau coupé, sans le droit aux montants", PAGE, "prefet", ordre=89)
def rp15_sans_montant(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    a.verifie(not _recap(role="ACADEMIC_ADMIN")["totals"].get("amounts"), "Le serveur livre des montants au préfet.")
    _page(a)
    cache(a, "Salaires prévus", "À payer")
    a.relais.couper()
    try:
        _page(a)
        cache(a, "Salaires prévus", "À payer")
    finally:
        a.relais.retablir()
        a.format("poste")


@scene("C", "mois avec un congé : le dernier trou comblé, le pointage est complet", PAGE, QUI, ecrit=True, ordre=80)
def rp17(a):
    a.verifie(_recap()["unscored"] == 1, "Le jeu a changé.")
    code, corps = pointer_ailleurs(jeu().NOUVELLE, {"status": "PRESENT", "arrivalTime": "07:20"}, date(2026, 10, 21),
                                   "15:10")
    a.verifie(code in (200, 201), f"{code} {corps}")
    a.verifie(_recap()["unscored"] == 0, "Le congé du 14 compte encore comme un jour dû.")
    _page(a)
    montre(a, "Tous les jours sont pointés")
    pointer_ailleurs(jeu().NOUVELLE, {"status": "NONE"}, date(2026, 10, 21), "15:11")
    a.format("poste")


@scene("C", "le vacataire du samedi garde ses heures", PAGE, QUI, ordre=89)
def rp19(a):
    ligne = next(l for l in _recap()["staff"] if l["staffMemberId"] == jeu().rh.fixe("kalala"))
    lu = int(a.base("select sum(worked_minutes) from staff_attendance_records where staff_member_id = "
                    f"'{jeu().rh.fixe('kalala')}' and work_date between '2026-10-01' and '2026-10-31'"))
    a.verifie(ligne["workedMinutes"] == lu and lu % 180 == 120, f"Récapitulatif {ligne['workedMinutes']}, base {lu}")


# ── Droits et cohérence (DR1 à DR4) ──
@scene("C", "droits : la comptabilité n'a pas le récapitulatif et ne clôt pas (U6, U7)", PAGE, "comptabilite", ordre=95)
def dr1(a):
    code, _ = api("POST", "/sync/staff-attendance-locks", {
        "gestureId": str(uuid.uuid4()), "gesture": "CLOSE_MONTH", "date": str(AUJOURDHUI),
        "clientRecordedAt": jeu().a(AUJOURDHUI, "15:20"), "authorId": None, "reason": None}, role="ACCOUNTANT")
    a.verifie(code in (400, 403), f"La comptabilité clôt : {code}")
    code, _ = api("GET", f"/hr/attendance-stats/recap?month={MOIS}", role="ACCOUNTANT")
    a.verifie(code == 403, f"La comptabilité lit le récapitulatif : {code}")
    ouvrir(a, RECAP, "Où souhaitez-vous aller ?")
    a.verifie(RECAP not in a.adresse(), a.adresse())
    cache(a, "RH · Présences", "Clôture du mois")


def _montants(corps, chemin=""):
    """Les montants servis : « …InCents » ou « amounts » qui portent une valeur."""
    if isinstance(corps, dict):
        for k, v in corps.items():
            if v not in (None, [], {}) and (k.endswith("InCents") or k == "amounts"):
                yield f"{chemin}/{k}"
            yield from _montants(v, f"{chemin}/{k}")
    elif isinstance(corps, list):
        for v in corps:
            yield from _montants(v, chemin)


@scene("C", "aucun montant pour un compte sans droit à la paie", PAGE, QUI, ordre=95.5)
def dr2(a):
    agent = jeu().rh.fixe("mbala")
    for role in ("ACADEMIC_ADMIN", "DISCIPLINE_SUPERVISOR"):
        for chemin in ("/overview", "?from=2026-10-01&to=2026-10-30", f"/profiles?month={MOIS}",
                       f"/staff/{agent}?month={MOIS}", f"/recap?month={MOIS}"):
            code, corps = api("GET", f"/hr/attendance-stats{chemin}", role=role)
            fuites = sorted(set(_montants(corps))) if code == 200 else []
            a.verifie(code in (200, 403) and not fuites, f"{role} {chemin} : {code} {fuites}")
    code, corps = api("GET", f"/hr/attendance-stats/recap?month={MOIS}")
    a.verifie(any(_montants(corps)), "La direction ne reçoit aucun montant : le contrôle ne prouve rien.")


@scene("C", "même taux, mêmes retards et absences pour septembre partout", PAGE, QUI, ordre=96)
def dr3(a):
    def lire(chemin):
        code, corps = api("GET", f"/hr/attendance-stats{chemin}")
        a.verifie(code == 200, f"{chemin} : {code}")
        return corps
    tableau = lire("?from=2026-09-01&to=2026-09-30")["kpis"]
    profils = lire("/profiles?month=2026-09")
    recap = _recap("2026-09")
    a.verifie(tableau["presenceRatePct"] == profils["presenceRatePct"] == recap["totals"]["presenceRatePct"],
              "Trois taux différents.")
    a.verifie(tableau["late"] == sum(l["late"] for l in profils["staff"]) == sum(l["late"] for l in recap["staff"]),
              "Trois nombres de retards différents.")
    taux = f"{tableau['presenceRatePct']} %"
    ouvrir(a, FICHE, re.compile(rf"^{tableau['presenceRatePct']}$"), mois="2026-09")
    ouvrir(a, RECAP, f"taux de présence {taux}", mois="2026-09")


@scene("C", "l'agent de l'autre école n'apparaît jamais", PAGE, QUI, ordre=97)
def dr4(a):
    for page in (FICHE, RECAP):
        ouvrir(a, page)
        a.format((1440, 2400))
        a.taper("invisible", champ=0)
        a.charge()
        cache(a, "INVISIBLE Paul")
    a.format("poste")
    code, _ = api("GET", f"/hr/attendance-stats/staff/{jeu().rh.fixe('pres-temoin')}?month=2026-10")
    a.verifie(code in (403, 404), f"Fiche d'une autre école : {code}")
