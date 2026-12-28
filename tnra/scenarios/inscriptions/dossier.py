"""DO : le dossier d'un élève, relu et corrigé."""
import re

from scenarios import scenario
from scenarios.inscriptions.gestes import (api, cache, choisir, dossier, eleves, lisse, matricule_annuel, montre, nomme, parti, table, toucher)
from scenarios.inscriptions.tableau import texte_pdf


def fiche(a, e):
    return table(a, f"""select first_name, last_name, surname, coalesce(birth_place, ''), coalesce(municipality, ''), coalesce(neighborhood, '')
        from students where id = '{e['id']}'""", "prenom", "nom", "post", "lieu", "commune", "quartier")


def section(a, titre, bouton="Modifier"):
    """« Modifier » de la section : le bouton le plus proche de son titre, à droite."""
    a.ordre("scroll", dy=-20000)
    t = next(l for l in a.lignes() if lisse(l[4]) == titre)
    if t[1] > 900:
        a.ordre("scroll", dy=t[1] - 400)
        t = next(l for l in a.lignes() if lisse(l[4]) == titre)
    x, y, w, h, _ = min((l for l in a.lignes() if lisse(l[4]) == bouton and l[0] > t[0]),
                        key=lambda l: abs(l[1] - t[1]) + (l[0] - t[0]) / 10)
    a.toucher_point(x + w / 2, y + h / 2)


@scenario("le dossier montre ce que la base contient", "ins-dossier", "direction", ordre=50)
def do1(a):
    e = nomme("Ilunga", "Benoît")
    dossier(a, e)
    paye, total = map(int, a.base(f"""select sum(amount_paid_in_cents), sum(expected_amount_in_cents) from student_charges c
        join academic_years y on y.id = c.academic_year_id and y.is_current where student_id = '{e['id']}'""").split("|"))
    montre(a, "ILUNGA NSIMBA", "1ère maternelle", "+243 82 359 4368", "Inscrit · dossier complet", "2 juin 2023")
    reste = f"{(total - paye) // 100} $ dus"
    montre(a, reste, matricule_annuel(a, e["id"]))
    a.verifie((paye, total) == (46300, 81000), f"Payé et total en base : {paye}, {total}")


@scenario("une identité corrigée arrive au serveur, avec sa trace", "ins-dossier", "direction", ecrit=True, ordre=51)
def do2(a):
    e = nomme("Mputu", "Emmanuel")
    dossier(a, e)
    section(a, "Identité de l'élève")
    montre(a, "En modification")
    rang = next(i for i, c in enumerate(a.champs()) if "EMMANUEL" in c.upper())
    a.taper("EMMANUEL JUNIOR", champ=rang)
    toucher(a, "Enregistrer", exact=True)
    montre(a, "enregistrée.")
    a.attendre(lambda: fiche(a, e)["prenom"] == "EMMANUEL JUNIOR", "le prénom corrigé au serveur")
    parti(a)
    trace = a.base(f"select count(*) from enrollment_dossier_events where enrollment_id = '{e['ins']}'")
    a.verifie(int(trace) >= 1, "La modification n'a pas laissé de trace au serveur.")
    montre(a, "Dossier modifié : identité")


@scenario("l'adresse complétée lève le manque", "ins-dossier", "direction", ecrit=True, ordre=52)
def do3(a):
    e = nomme("Mputu", "Ruth")
    dossier(a, e)
    toucher(a, "Compléter : adresse")
    montre(a, "En modification")
    choisir(a, "District", "Lukunga")
    choisir(a, "Commune", "Gombe")
    choisir(a, "Quartier", "Batetela (1003020)")
    toucher(a, "Enregistrer", exact=True)
    a.attendre(lambda: fiche(a, e)["commune"] == "Gombe", "l'adresse au serveur")
    dossier(a, e)
    montre(a, "Inscrit · dossier complet")


@scenario("désactiver puis réactiver depuis le dossier", "ins-dossier", "direction", ecrit=True, ordre=53)
def do5(a):
    e = [x for x in eleves() if x["rang"] >= 20 and not x["manque"]][-3]

    def suspendu():
        return a.base(f"select count(*) from enrollment_suspensions where enrollment_id = '{e['ins']}' and reactivated_at is null") == "1"
    dossier(a, e)
    toucher(a, "Désactiver l'élève")
    montre(a, "Motif (facultatif)")
    toucher(a, "Désactiver", -1, exact=True)
    a.attendre(suspendu, "la désactivation au serveur")
    montre(a, "Désactivé depuis le")
    toucher(a, "Réactiver", exact=True)
    montre(a, "Réactiver l'élève")
    toucher(a, "Réactiver", -1, exact=True)
    a.attendre(lambda: not suspendu(), "la réactivation au serveur")


@scenario("la fiche d'inscription se lit et s'imprime", "ins-dossier", "direction", ordre=54)
def do6(a):
    e = nomme("Kalonji", "Daniel")
    dossier(a, e)
    deja = len(a.relais.pdf)
    toucher(a, "Fiche d'inscription")
    a.attendre(lambda: len(a.relais.pdf) > deja, "la fiche")
    texte = texte_pdf(a.relais.pdf[-1][1]).upper()
    a.verifie(e["nom"].upper() in texte and e["post"].upper() in texte, f"La fiche n'est pas celle de Daniel : {texte[:300]}")
    a.verifie(matricule_annuel(a, e["id"]) in texte, f"La fiche n'a pas le matricule de l'année : {texte[:300]}")
    a.fermer()


@scenario("quitter une section modifiée se confirme", "ins-dossier", "direction", ordre=55)
def do11(a):
    e = nomme("Kapinga", "Chantal")
    dossier(a, e)
    section(a, "Identité de l'élève")
    rang = next(i for i, c in enumerate(a.champs()) if "CHANTAL" in c.upper())
    a.taper("CHANTALE", champ=rang)
    toucher(a, "Annuler", exact=True)
    montre(a, "Annuler cette modification ?")
    toucher(a, "Quitter sans enregistrer", -1)
    cache(a, "CHANTALE")
    a.verifie(fiche(a, e)["prenom"] == "CHANTAL", "Une saisie abandonnée est partie.")


@scenario("une correction hors ligne part au retour du réseau", "ins-dossier", "direction", ecrit=True, ordre=56)
def do7(a):
    e = nomme("Banza", "Merveille")
    dossier(a, e)
    a.relais.debrancher()
    try:
        section(a, "Identité de l'élève")
        rang = next(i for i, c in enumerate(a.champs()) if "KINSHASA" in c.upper())
        a.taper("Matadi", champ=rang)
        toucher(a, "Enregistrer", exact=True)
        montre(a, "Matadi", re.compile("en attente", re.I))
        a.verifie(fiche(a, e)["lieu"] == "Kinshasa", "Le serveur l'a su sans réseau.")
    finally:
        a.relais.retablir()
    a.attendre(lambda: fiche(a, e)["lieu"] == "Matadi", "la correction, une fois le réseau revenu", 90)


@scenario("le préfet lit un dossier sans le modifier", "ins-dossier", "prefet", ordre=57)
def do9(a):
    e = nomme("Ilunga", "Benoît")
    a.aller(f"/enrollments/detail/{e['ins']}", vue="dossier")
    a.attendre(lambda: a.ordre("skeletons") == "0", "l'écran posé")
    cache(a, "Modifier le dossier", "Désactiver l'élève")
    code, _ = api("POST", f"/enrollments/{e['ins']}/sheet", role="ENSEIGNANT")
    a.verifie(code in (403, 404), f"Le serveur donne la fiche à l'enseignant : {code}")
