"""Le Tableau de bord des présences (TB1 à TB12). Les nombres attendus se
recomptent dans la base ; l'écran et l'API doivent dire la même chose."""
import re
from datetime import date

from scenarios.rh_presences.gestes import (AUJOURDHUI, ETAT, RECAP, REGISTRE, TABLEAU, a_l_heure, api, arrive, cache, jeu,
                                           lisse, lit, montre, nom, ouvrir, scene, sur_la_ligne, texte_pdf)

PAGE, QUI = "presences-tableau", "direction"
DEBUT = AUJOURDHUI.replace(day=1)
MOIS = {9: "septembre", 10: "octobre"}[AUJOURDHUI.month] + " 2026"


def _compte(a, debut=DEBUT, fin=AUJOURDHUI):
    """(pointés, retards, minutes, sans motif) sur les jours de classe, lus dans la base."""
    lu = a.base(
        "select count(*), count(*) filter (where r.status = 'RETARD'), "
        "coalesce(sum(r.late_minutes) filter (where r.status = 'RETARD'), 0), "
        "count(*) filter (where r.status = 'ABSENT' and r.justification_reason is null), "
        "count(*) filter (where r.status <> 'ABSENT') "
        "from staff_attendance_records r join staff_members m on m.id = r.staff_member_id "
        f"where m.school_id = (select school_id from staff_members where id = '{jeu().rh.fixe('mbuyi')}') "
        f"and r.status <> 'NONE' and r.work_date between '{debut}' and '{fin}' "
        f"and extract(isodow from r.work_date) < 6 and r.work_date <> '{jeu().CONGE}'")
    return [int(n) for n in lu.split("|")]


def _lire(chemin="", role="DIRECTION"):
    code, corps = api("GET", f"/hr/attendance-stats{chemin}", role=role)
    assert code == 200, f"{chemin} : {code} {corps}"
    return corps


def _mois(role="DIRECTION"):
    return _lire(f"?from={DEBUT}&to={AUJOURDHUI}", role)


def _pct(part, tout):
    return (200 * part + tout) // (2 * tout)


def _tuiles(a, k):
    montre(a, "Taux de présence", f"{k['presenceRatePct']} %", f"{k['scored']} jours-agent pointés",
           f"{k['unscored']} non pointé", f"{k['lateMinutes']} min · ponctualité {k['punctualityPct']} %",
           "Jours-agent non pointés")


def _argent(cents, devise):
    from decimal import Decimal
    entier, reste = divmod(abs(Decimal(cents)), 100)
    chiffres = f"{int(entier):,}".replace(",", r"\s?")
    return re.compile(chiffres + (rf",{int(reste):02d}" if devise == "USD" else r"(,00)?"))


@scene("AC", "quatre tuiles, égales à la base", PAGE, QUI, ordre=40)
def tb1(a):
    pointes, retards, minutes, sans_motif, presents = _compte(a)
    k = _mois()["kpis"]
    vu = [k[c] for c in ("scored", "late", "lateMinutes", "unjustifiedAbsences", "presenceRatePct", "punctualityPct")]
    calcule = [pointes, retards, minutes, sans_motif, _pct(presents, pointes), _pct(presents - retards, presents)]
    a.verifie(vu == calcule, f"Serveur {vu}, base {calcule}")
    ouvrir(a, TABLEAU, "Le personnel est-il là ?")
    _tuiles(a, k)
    a.toucher("Jours-agent non pointés")
    premier = {"A": "2026-09-04", "C": "2026-10-21"}[ETAT]
    a.attendre(lambda: REGISTRE in a.adresse() and (premier in a.adresse() or premier == str(AUJOURDHUI)),
               "le registre du premier jour à compléter")
    a.capture(f"presences-tableau-{ETAT.lower()}")


@scene("A", "ce matin : un pointage fait au registre change les nombres au retour", PAGE, QUI, ecrit=True, ordre=5)
def tb2(a):
    a_l_heure(AUJOURDHUI, "07:18")
    ouvrir(a, TABLEAU, "Ce matin")
    montre(a, "/ 14 arrivés", "Pas encore là", "et 6 autres dans le registre", "10 agents pas encore pointés ce matin")
    a.toucher("Registre", -1)
    a.attendre(lambda: REGISTRE in a.adresse(), "le registre du jour")
    a.format((1440, 2200))
    sur_la_ligne(a, nom("tshibangu"), "Arrivé")
    arrive(a, "tshibangu", status="PRESENT")
    ouvrir(a, TABLEAU, "9 agents pas encore pointés ce matin")
    montre(a, "et 5 autres dans le registre")
    ouvrir(a, REGISTRE, "Agent · heures", vue="list")
    a.taper("tshibangu", champ=0)
    sur_la_ligne(a, nom("tshibangu"), "Présent")
    arrive(a, "tshibangu", status="NONE")


@scene("C", "à traiter : chaque ligne et son arrivée", PAGE, QUI, ordre=41)
def tb3(a):
    todo = _lire("/overview")["todo"]
    absences = sum(x["count"] for x in todo["unjustifiedAbsences"])
    ouvrir(a, TABLEAU, "À traiter")
    montre(a, f"{absences} absences non justifiées ce mois", f"{len(todo['frequentLate'])} agents avec 3 retards ou plus",
           re.compile(rf"^{todo['unscoredBefore']['count']} jours?-agent non pointé"))
    a.toucher("jours précédents")
    a.attendre(lambda: REGISTRE in a.adresse(), "le registre du premier trou")
    ouvrir(a, TABLEAU, "À traiter")
    a.toucher("absences non justifiées ce mois")
    premier = todo["unjustifiedAbsences"][0]["staffMemberId"]
    a.attendre(lambda: premier in a.adresse(), "la fenêtre du premier agent concerné")


@scene("C", "cinq périodes : la période change, « Aujourd'hui » non", PAGE, QUI, ordre=42)
def tb4(a):
    ouvrir(a, TABLEAU, "Ce matin")
    for onglet, debut in (("Aujourd'hui", AUJOURDHUI), ("Cette semaine", date(2026, 10, 26)), ("Ce mois", DEBUT),
                          ("Cette année", date(2026, 9, 1))):
        k = _lire(f"?from={debut}&to={AUJOURDHUI}")["kpis"]
        # Le titre de section porte le même texte qu'un onglet : on vise le bandeau.
        x, y, w, h, _ = min((l for l in a.lignes() if lisse(l[4]) == onglet), key=lambda l: l[1])
        a.toucher_point(x + w // 2, y + h // 2)
        a.charge()
        _tuiles(a, k)
        montre(a, "Ce matin", "/ 15 arrivés")
        cartes = [t for t in lit(a) if "Calendrier de présence" in t]
        a.verifie(bool(cartes) == (onglet != "Cette année"), f"Calendrier sur « {onglet} » : {cartes}")


@scene("AC", "la tendance ne lit que l'année courante", PAGE, QUI, ordre=43)
def tb5(a):
    semaines = [s for s in _lire("/overview")["trend"] if s["scored"]]
    ouvrir(a, TABLEAU, "Par catégorie")
    if ETAT == "A":
        montre(a, "Pas encore assez de semaines pointées pour une tendance.")
    else:
        a.verifie(len(semaines) == 8 and semaines[0]["weekStart"] >= "2026-09-01", f"Semaines : {semaines}")
        montre(a, "Tendance sur 8 semaines")  # « moyenne N % » est dessiné dans la courbe
        cache(a, "Pas encore assez de semaines")


@scene("C", "catégories et calendrier : les totaux des tuiles", PAGE, QUI, ordre=44)
def tb6(a):
    m = _mois()
    cases = [c for ligne in m["calendar"]["staff"] for c in ligne["cells"]]
    k = m["kpis"]
    vu = [cases.count(c) for c in ("RETARD", "ABSENT_UNJUSTIFIED", "ABSENT_JUSTIFIED")]
    a.verifie(vu == [k["late"], k["unjustifiedAbsences"], k["justifiedAbsences"]], f"Cases {vu}, tuiles {k}")
    a.verifie(sum(c not in ("NONE", "OFF") for c in cases) == k["scored"], f"{k['scored']} pointés, cases différentes")
    ouvrir(a, TABLEAU, "Par catégorie")
    for c in _lire("/overview")["categories"]:
        montre(a, f"{c['staffCount']} agents", f"{c['punctualityPct']} %")
    montre(a, "Calendrier de présence", nom("bokele"))


@scene("A", "une barre ouvre son jour", PAGE, QUI, ordre=45)
def tb7(a):
    ouvrir(a, TABLEAU, "Présence jour par jour")
    a.format((1440, 3200))
    a.toucher("jeu. 3")
    a.attendre(lambda: REGISTRE in a.adresse() and "2026-09-03" in a.adresse(), "le registre du jeudi 3")


@scene("C", "effet sur la paie : montants par devise, trois agents", PAGE, QUI, ordre=46)
def tb8(a):
    effet = _lire("/overview")["payEffect"]
    recap = _lire("/recap?month=2026-10")["totals"]["amounts"]
    a.verifie({t["currency"]: t["absenceDeductionInCents"] for t in effet["totals"]}
              == {t["currency"]: t["absenceDeductionInCents"] for t in recap if t["absenceDeductionInCents"]},
              f"Tableau de bord {effet['totals']}, récapitulatif {recap}")
    ouvrir(a, TABLEAU, "Retenues prévues sur la paie d'octobre 2026")
    for t in effet["totals"] + effet["top"]:
        montre(a, _argent(t["absenceDeductionInCents"], t["currency"]))
    a.toucher("Récapitulatif pour la paie", -1)
    a.attendre(lambda: RECAP in a.adresse(), "le récapitulatif")


@scene("C", "effet sur la paie : aucun montant sans le droit", PAGE, "prefet", ordre=47)
def tb8_sans_montant(a):
    a.verifie(_lire("/overview", "ACADEMIC_ADMIN")["payEffect"] is None, "Le serveur livre des montants au préfet.")
    ouvrir(a, TABLEAU, "Effet des absences sur la paie d'octobre 2026")
    montre(a, "Les montants sont réservés à la direction.")
    cache(a, "Retenues prévues")


@scene("C", "effet sur la paie : l'école ne retient pas", PAGE, "temoin", ordre=48)
def tb8_sans_retenue(a):
    ouvrir(a, TABLEAU, "L'école n'applique pas la retenue pour absence.")


@scene("C", "assiduité : du moins au plus assidu, recherche, page 2, PDF", PAGE, QUI, ordre=49)
def tb9(a):
    lignes = _mois()["staff"]
    ouvrir(a, TABLEAU, "Assiduité par agent", vue="agents")
    a.format((1440, 1500))
    attendu = [f"{l['lastName']} {l['middleName']}".upper() + f" {l['firstName'].title()}" for l in lignes]
    ordre = [t for t in lit(a) if t in {lisse(n) for n in attendu}]
    attendu = attendu[:10]
    a.verifie(ordre[:10] == [lisse(t) for t in attendu], f"Ordre affiché {ordre[:10]}, serveur {attendu}")
    a.toucher("2", -1)
    montre(a, f"{lignes[-1]['lastName']}".upper())
    a.taper("mbuyi", champ=0)
    montre(a, nom("mbuyi"))
    cache(a, nom("kalala"))
    avant = len(a.relais.pdf)
    a.toucher("PDF", -1)
    a.attendre(lambda: len(a.relais.pdf) > avant, "le PDF de l'assiduité", 90)
    texte = texte_pdf(a.relais.pdf[-1][1]).upper()
    a.verifie("MBUYI" in texte and "KALALA" not in texte, "Le PDF ne suit pas la recherche.")


@scene("A", "l'adresse rouvre l'onglet, la période et l'agent", PAGE, QUI, ordre=50)
def tb10(a):
    agent = jeu().rh.fixe("bokele")
    ouvrir(a, TABLEAU, "Assiduité par agent", vue="agents", du="2026-09-01", au="2026-09-02", periode="custom")
    montre(a, "2 jours de classe")
    ouvrir(a, TABLEAU, nom("bokele"), agent=agent)
    a.verifie(agent in a.adresse(), f"Adresse : {a.adresse()}")
    a.fermer()


@scene("C", "réseau coupé : mêmes chiffres, annoncés de la tablette", PAGE, QUI, ordre=51)
def tb11(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    k = _mois()["kpis"]
    ouvrir(a, TABLEAU, "Taux de présence")
    a.relais.couper()
    try:
        ouvrir(a, TABLEAU, "Chiffres calculés par la tablette")
        _tuiles(a, k)
    finally:
        a.relais.retablir()


@scene("A", "école sans agent", PAGE, "vide", ordre=52)
def tb12_vide(a):
    ouvrir(a, TABLEAU, "Aucun agent à pointer")


@scene("A", "une période sans classe, puis un refus et une panne du serveur", PAGE, QUI, ordre=53)
def tb12_erreurs(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    ouvrir(a, TABLEAU, re.compile("aucun jour de classe"), periode="custom", du="2026-08-29", au="2026-08-30")
    a.format((1440, 2600))  # le message prend la place des graphiques, en bas
    montre(a, "Week-end ou vacances scolaires")
    for code, texte in ((403, "Votre profil ne permet pas de consulter"), (500, "Le serveur n'a pas répondu")):
        a.relais.repondre(code, r"GET .*/hr/attendance-stats", fois=20)
        try:
            ouvrir(a, TABLEAU, texte)
            montre(a, "Réessayer") if code == 500 else cache(a, "Réessayer")
        finally:
            a.relais.retablir()
