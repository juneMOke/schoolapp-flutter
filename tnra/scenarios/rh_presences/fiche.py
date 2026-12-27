"""La Fiche individuelle et la fenêtre d'un agent (FI1 à FI13)."""
import re
import urllib.parse
from datetime import date

from scenarios.rh_presences.gestes import (AUJOURDHUI, ETAT, FICHE, api, arrive, cache, jeu, lisse, lit, montre, nom,
                                           ouvrir, scene, texte_pdf)

PAGE, QUI = "presences-fiche", "direction"
MOIS = AUJOURDHUI.strftime("%Y-%m")
# Le libellé affiché, et le nom que l'adresse emploie (PresenceProfile.name).
TUILES = {"EXEMPLAIRE": ("Exemplaire", "exemplary"), "REGULIER": ("Régulier", "regular"),
          "RETARDATAIRE": ("Retardataire", "late"), "ABSENTEISTE": ("Absentéiste", "absentee"),
          "NON_EVALUE": ("Non évalué", "notEvaluated")}


def _lire(chemin, role="DIRECTION"):
    code, corps = api("GET", f"/hr/attendance-stats{chemin}", role=role)
    assert code == 200, f"{chemin} : {code} {corps}"
    return corps


def _qui(ligne):
    return lisse(f"{ligne['lastName']} {ligne['middleName']}".upper() + f" {ligne['firstName'].title()}")


def _affiches(a, connus):
    """Les agents affichés, de haut en bas, « À surveiller » mis à part."""
    haut = min((l[1] for l in a.lignes() if lisse(l[4]).startswith("Profil de présence ·")), default=0)
    return [lisse(l[4]) for l in sorted(a.lignes(), key=lambda l: l[1]) if lisse(l[4]) in connus and l[1] > haut]


def _fenetre(a, cle, mois=MOIS):
    ouvrir(a, FICHE, "Le mois jour par jour", mois=mois, agent=jeu().rh.fixe(cle))
    montre(a, nom(cle))


def _montant(cents, devise="USD"):
    entier, reste = divmod(cents, 100)
    return re.compile(f"{entier:,}".replace(",", r"\s?") + (rf",{reste:02d}" if devise == "USD" else ""))


@scene("AC", "tuiles : un profil par agent, le nombre et le filtre", PAGE, QUI, ordre=60)
def fi1(a):
    p = _lire(f"/profiles?month={MOIS}")
    a.verifie(sum(p["profileCounts"].values()) == len(p["staff"]), f"Profils : {p['profileCounts']}")
    ouvrir(a, FICHE, "Tout le personnel")
    a.format((1440, 2200))
    montre(a, f"{len(p['staff'])} agents · présence moyenne", re.compile(rf"^{p['presenceRatePct']}$"))
    connus = {_qui(l) for l in p["staff"]}
    for profil, (libelle, nom_adresse) in TUILES.items():
        siens = [_qui(l) for l in p["staff"] if l["profile"] == profil]
        if not siens or len(siens) > 10:
            continue
        ouvrir(a, FICHE, "Profil de présence", profil=nom_adresse)
        a.format((1440, 2200))
        a.attendre(lambda: sorted(_affiches(a, connus)) == sorted(siens), f"les seuls « {libelle} » : {siens}")
    a.format("poste")


@scene("C", "non évalué à 9 jours pointés, évalué à 10", PAGE, QUI, ordre=61)
def fi2(a):
    par_agent = {l["staffMemberId"]: l for l in _lire(f"/profiles?month={MOIS}")["staff"]}
    for cle, jours, libelle in (("kalala", 9, "Non évalué"), ("kiala", 10, "Exemplaire")):
        ligne = par_agent[jeu().rh.fixe(cle)]
        a.verifie(ligne["scored"] == jours, f"{cle} : {ligne}")
        _fenetre(a, cle)
        montre(a, libelle, f"sur {jours} jours pointés")
    montre(a, "Profil : présence ≥ 97 % et retards ≤ 5 %")


@scene("C", "à surveiller : une absence sans motif, ou trois retards", PAGE, QUI, ordre=62)
def fi3(a):
    lignes = [l for l in _lire(f"/profiles?month={MOIS}")["staff"] if l["unjustifiedAbsences"] or l["late"] >= 3]
    ouvrir(a, FICHE, "À surveiller")
    a.format((1440, 2400))
    liste = next(l[1] for l in a.lignes() if lisse(l[4]).startswith("Profil de présence ·"))
    if any("autres" in t for t in lit(a)):
        a.toucher("Voir les")
    vus = {lisse(l[4]) for l in a.lignes() if l[1] < liste}
    for ligne in lignes:
        a.verifie(_qui(ligne) in vus, f"{_qui(ligne)} manque à « À surveiller ».")
    a.format("poste")


@scene("C", "quatre tris et leur inverse", PAGE, QUI, ordre=63)
def fi4(a):
    lignes = _lire(f"/profiles?month={MOIS}")["staff"]
    connus = {_qui(l) for l in lignes}
    par_nom = {_qui(l): l for l in lignes}
    valeurs = {"rate": "presenceRatePct", "late": "late"}
    for tri, champ in valeurs.items():
        for sens in ("asc", "desc"):
            ouvrir(a, FICHE, "Profil de présence", tri=tri, sens=sens)
            a.format((1440, 2200))
            vus = [par_nom[n][champ] or 0 for n in _affiches(a, connus)]
            a.verifie(len(vus) >= 10 and vus == sorted(vus, reverse=sens == "desc"), f"Tri {tri} {sens} : {vus}")
    a.format("poste")


@scene("C", "vue annuelle : la case d'un mois ouvre ce mois", PAGE, QUI, ordre=64)
def fi5(a):
    ouvrir(a, FICHE, "Présence mois par mois", vue="an")
    ouvrir(a, FICHE, "L'année mois par mois", vue="an", agent=jeu().rh.fixe("mbala"))
    a.toucher("Sept.", -1)
    montre(a, "Le mois jour par jour")
    a.verifie("mois=2026-09" in a.adresse(), a.adresse())


@scene("AC", "la fenêtre : chiffres, heure moyenne, incidents", PAGE, QUI, ordre=65)
def fi6(a):
    cle = "bokele"
    f = _lire(f"/staff/{jeu().rh.fixe(cle)}?month={MOIS}")
    k = f["kpis"]
    _fenetre(a, cle)
    a.format((1440, 2000))
    montre(a, f"sur {k['scored']} jour", f"{k['lateMinutes']} min cumulées", "Arrivée moyenne", f["averageArrival"],
           "Retards et absences")
    a.capture(f"presences-fenetre-{ETAT.lower()}")
    a.format("poste")


@scene("C", "agent suivant dans la liste filtrée, puis fermeture", PAGE, QUI, ordre=66)
def fi7(a):
    siens = [l for l in _lire(f"/profiles?month={MOIS}")["staff"] if l["profile"] == "NON_EVALUE"]
    siens.sort(key=_qui)
    ouvrir(a, FICHE, f"1 / {len(siens)}", profil="notEvaluated", agent=siens[0]["staffMemberId"])
    ouvrir(a, FICHE, f"2 / {len(siens)}", profil="notEvaluated", agent=siens[1]["staffMemberId"])
    montre(a, _qui(siens[1]))
    a.fermer()
    a.attendre(lambda: "agent=" not in a.adresse(), "l'adresse sans agent")


@scene("C", "justifier dans la fenêtre : la retenue tombe", PAGE, QUI, ecrit=True, ordre=60)
def fi8(a):
    jour, agent = date(2026, 10, 20), jeu().rh.fixe("mbala")
    avant = _lire(f"/staff/{agent}?month={MOIS}")
    _fenetre(a, "mbala")
    a.format((1440, 2000))
    a.toucher("Justifier", -1)
    a.toucher("Maladie", -1)
    a.toucher("Enregistrer", -1)
    arrive(a, "mbala", jour, justification_reason="MALADIE")
    apres = a.attendre(lambda: (lambda f: f["kpis"]["unjustifiedAbsences"] < avant["kpis"]["unjustifiedAbsences"] and f)(
        _lire(f"/staff/{agent}?month={MOIS}")), "la justification au serveur")
    a.verifie(apres["payEffect"]["absenceDeductionInCents"] == 0, f"Retenue : {apres['payEffect']}")
    montre(a, "Justifié", "Les absences justifiées ne sont pas retenues.")
    a.format("poste")


@scene("C", "effet sur la paie : mensuel, puis vacataire à l'heure", PAGE, QUI, ordre=68)
def fi9(a):
    for cle in ("mwamba", "kiala"):
        effet = _lire(f"/staff/{jeu().rh.fixe(cle)}?month={MOIS}")["payEffect"]
        _fenetre(a, cle)
        a.format((1440, 2000))
        montre(a, "Effet sur la paie · octobre 2026")
        if cle == "mwamba":
            attendu = (2 * effet["baseInCents"] * effet["unjustifiedAbsences"] + effet["workingDays"]) \
                // (2 * effet["workingDays"])
            a.verifie(effet["absenceDeductionInCents"] == attendu, f"Retenue {effet}, calcul {attendu}")
            montre(a, _montant(effet["absenceDeductionInCents"]), _montant(effet["grossAfterAbsenceInCents"]))
        else:
            montre(a, "seules les heures prestées sont payées", _montant(effet["grossInCents"]))
    a.format("poste")


@scene("C", "effet sur la paie : rien sans le droit", PAGE, "prefet", ordre=69)
def fi9_sans_montant(a):
    f = _lire(f"/staff/{jeu().rh.fixe('mwamba')}?month={MOIS}", "ACADEMIC_ADMIN")
    a.verifie(f["payEffect"] is None, "Le serveur livre un montant au préfet.")
    _fenetre(a, "mwamba")
    a.format((1440, 2000))
    cache(a, "salaire de base", "Brut après absences")
    a.format("poste")


@scene("C", "rappel WhatsApp : le bon numéro, un message à relire", PAGE, QUI, ordre=70)
def fi10(a):
    telephone = re.sub(r"\D", "", a.base(f"select phone_number from staff_members where id = '{jeu().rh.fixe('kanku')}'"))
    _fenetre(a, "kanku")
    a.lien()
    a.toucher("Envoyer un rappel")
    lien = urllib.parse.urlparse(a.attendre(a.lien, "le lien WhatsApp"))
    message = urllib.parse.parse_qs(lien.query)["text"][0]
    a.verifie(lien.netloc == "wa.me" and lien.path == f"/{telephone}", f"Lien : {lien.netloc}{lien.path[:7]}…")
    a.verifie("octobre" in message and "retards" in message, f"Message : {message}")


@scene("A", "août, d'avant la rentrée : la page revient au mois en cours", PAGE, QUI, ordre=71)
def fi11(a):
    ouvrir(a, FICHE, "Profil de présence · septembre 2026", mois="2026-08")


@scene("C", "réseau coupé : mêmes profils, même fiche", PAGE, QUI, ordre=72)
def fi12(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    p = _lire(f"/profiles?month={MOIS}")
    f = _lire(f"/staff/{jeu().rh.fixe('kanku')}?month={MOIS}")
    connus = {_qui(l) for l in p["staff"]}
    tardifs = sorted(_qui(l) for l in p["staff"] if l["profile"] == "RETARDATAIRE")
    ouvrir(a, FICHE, "Tout le personnel")
    a.relais.couper()
    try:
        ouvrir(a, FICHE, re.compile(rf"^{p['presenceRatePct']}$"), profil="late")
        a.format((1440, 2200))
        a.attendre(lambda: sorted(_affiches(a, connus)) == tardifs, f"les retardataires {tardifs}")
        _fenetre(a, "kanku")
        a.format((1440, 2000))
        montre(a, f"{f['kpis']['lateMinutes']} min cumulées", f["averageArrival"])
    finally:
        a.format("poste")
        a.relais.retablir()


@scene("C", "PDF de la liste filtrée", PAGE, QUI, ordre=73)
def fi13(a):
    ouvrir(a, FICHE, "Profil de présence", profil="late")
    siens = [l for l in _lire(f"/profiles?month={MOIS}")["staff"] if l["profile"] == "RETARDATAIRE"]
    avant = len(a.relais.pdf)
    a.toucher("PDF", -1)
    a.attendre(lambda: len(a.relais.pdf) > avant, "le PDF de la fiche", 90)
    texte = texte_pdf(a.relais.pdf[-1][1]).upper()
    a.verifie(all(l["lastName"].upper() in texte for l in siens) and "MAYALA" not in texte, "Le PDF ne suit pas le filtre.")
