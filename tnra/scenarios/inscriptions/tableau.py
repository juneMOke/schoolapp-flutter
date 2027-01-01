"""TB : le tableau de bord. Chaque nombre affiché se relit dans la base."""
import io
import re
import subprocess
import zipfile

from scenarios import scenario
from scenarios.inscriptions.gestes import TDB, api, cache, lisse, lit, montre, nombre, ouvrir, tdb, toucher

STATS = r"/enrollment-stats/"


def ecole(a, code="GO"):
    return f"(select id from schools where establishment_code = '{code}')"


def inscrits(a, plus="", code="GO"):
    """Un compte dans la base : l'année courante, inscriptions complètes."""
    return int(a.base(f"""select count(*) from enrollments e join students s on s.id = e.student_id
        join academic_years y on y.id = e.academic_year_id and y.is_current
        where e.school_id = {ecole(a, code)} and e.status = 'COMPLETED' {plus}"""))


def telecharge(a, geste, motif, magic):
    """Le fichier reçu par l'app après un geste, relu au serveur par la même adresse."""
    rang = a.relais.rang()
    geste()
    vu = a.attendre(lambda: a.relais.passages(motif, rang), f"l'appel {motif}")[-1]
    a.verifie(vu[2] == 200, f"Le serveur a répondu {vu[2]} à {vu[1]}")
    code, octets = api("GET", vu[1].split("/api/v1", 1)[1])
    a.verifie(code == 200 and octets[:len(magic)] == magic, f"{vu[1]} : {code}, {octets[:8]!r}")
    return vu[1], octets


def texte_pdf(octets):
    return lisse(subprocess.run(["pdftotext", "-layout", "-", "-"], input=octets, capture_output=True, timeout=60).stdout.decode())


def texte_xlsx(octets):
    z = zipfile.ZipFile(io.BytesIO(octets))
    return "\n".join(z.read(f).decode() for f in z.namelist() if f.endswith(".xml"))


@scenario("le bandeau dit ce que dit la base", "ins-tdb", "direction", ordre=10)
def tb1(a):
    tdb(a)
    total, filles = inscrits(a), inscrits(a, "and s.gender = 'FEMALE'")
    nouveaux = inscrits(a, "and not coalesce(e.former_student, false)")
    jour = inscrits(a, "and (e.recorded_at at time zone 'Africa/Kinshasa')::date = '2026-09-05'")
    montre(a, str(total), f"{filles} filles · {total - filles} garçons", f"{nouveaux} nouveaux · {total - nouveaux} anciens",
           f"+{jour} aujourd'hui", "au 5 septembre 2026", f"{round(100 * filles / total)} %")
    cache(a, "Réinscription ")


@scenario("chaque point à traiter ouvre exactement ses élèves", "ins-tdb", "direction", ordre=11)
def tb3(a):
    for point, bouton in (("élèves sans tuteur", "Voir les élèves"), ("dossiers à compléter", "Voir les dossiers"),
                          ("élèves désactivés", "Voir les élèves")):
        tdb(a)
        # Le bandeau dit aussi « 46 dossiers à compléter » : la carte est plus bas.
        ligne = max((l for l in a.lignes() if re.fullmatch(rf"\d+ {point}", lisse(l[4]))), key=lambda l: l[1])
        combien = nombre(ligne[4])
        gestes = a.attendre(lambda: [l for l in a.lignes() if lisse(l[4]).startswith(bouton) and l[0] > ligne[0]], f"« {bouton} »")
        x, y, w, h, _ = min(gestes, key=lambda l: abs(l[1] - ligne[1]) * 3 + l[0] - ligne[0])
        a.toucher_point(x + w / 2, y + h / 2)
        montre(a, re.compile(rf"^{combien} élèves sur \d+"))
    a.verifie(inscrits(a, "and exists (select 1 from enrollment_suspensions p where p.enrollment_id = e.id and p.reactivated_at is null)")
              == combien, "Les désactivés de l'écran ne sont pas ceux de la base.")


@scenario("ce qui manque se déplie et mène au dossier incomplet", "ins-tdb", "direction", ordre=12)
def tb3b(a):
    tdb(a)
    toucher(a, "Ce qui manque, en détail")
    montre(a, "Un même dossier peut manquer de plusieurs informations", "commune ou quartier manquant")
    toucher(a, "commune ou quartier manquant")
    montre(a, re.compile(r"^36 élèves sur 468"), "Dossier À compléter · Adresse")


@scenario("l'effectif par classe s'additionne et ouvre une classe", "ins-tdb", "direction", ordre=13)
def tb4(a):
    tdb(a)
    toucher(a, "Tout déplier")
    montre(a, "Tout replier", "6ème primaire", "Total école")
    ici = inscrits(a, """and exists (select 1 from classroom_members m join classrooms c on c.id = m.classroom_id
        where m.student_id = s.id and c.name = '5ème primaire' and m.academic_year_id = e.academic_year_id)
        and not exists (select 1 from enrollment_suspensions p where p.enrollment_id = e.id and p.reactivated_at is null)""")
    toucher(a, "5ème primaire")
    montre(a, re.compile(rf"^{ici} élèves"), "Tout effacer")
    toucher(a, "Tout effacer")
    montre(a, re.compile(r"^468 élèves"))


@scenario("le rythme change de période et ouvre ses inscrits", "ins-tdb", "direction", ordre=14)
def tb2(a):
    for bouton, periode, texte in (("Aujourd'hui", "TODAY", "Heure par heure"), ("Ce mois", "MONTH", "Jour par jour"),
                                   ("Depuis l'ouverture", "", "Semaine par semaine"), ("Cette semaine", "WEEK", "Jour par jour")):
        tdb(a)
        rang = a.relais.rang()
        if bouton != "Cette semaine":
            toucher(a, bouton, exact=True)
        montre(a, texte)
        if bouton != "Cette semaine":
            vus = a.attendre(lambda: a.relais.passages(STATS + "rhythm", rang), "la lecture du rythme")
            a.verifie(periode in vus[-1][1].upper(), f"Période lue : {vus[-1][1]}")
            code, r = api("GET", vus[-1][1].split("/api/v1", 1)[1])
            # Les inscrits d'avant l'ouverture comptent, sans barre à eux.
            somme = r["totals"]["enrolled"]
            if bouton != "Depuis l'ouverture":
                a.verifie(somme == sum(b["newStudents"] + b["formerStudents"] for b in r["buckets"]), "Les barres ne font pas le total.")
            montre(a, re.compile(rf"^Voir les {somme} inscriptions de la période"))
    toucher(a, "Voir les 57 inscriptions de la période")
    montre(a, "Inscrits du 31/08/2026 au 05/09/2026", re.compile(r"^57 élèves"))


@scenario("la liste nominative cherche, filtre et ouvre un dossier", "ins-tdb", "direction", ordre=15)
def tb5(a):
    tdb(a, onglet="eleves")
    montre(a, "ILUNGA NSIMBA")
    a.taper("Nsimba Benoît", champ=0)
    montre(a, re.compile(r"^1 élève sur 468"))
    a.verifie("recherche=" in a.adresse(), f"La recherche n'est pas dans l'adresse : {a.adresse()}")
    toucher(a, "ILUNGA NSIMBA Benoît")
    montre(a, "Identité de l'élève", "2 juin 2023")  # le sien, ouvert par-dessus la page
    tdb(a, onglet="eleves", sexe="fille", type="nouveau")
    n = inscrits(a, "and s.gender = 'FEMALE' and not coalesce(e.former_student, false)")
    montre(a, re.compile(rf"^{n} élèves sur 468"), "Filles")


@scenario("les exports portent la liste affichée", "ins-tdb", "direction", ordre=16)
def tb6(a):
    tdb(a, onglet="eleves", tuteur="sans")
    montre(a, re.compile(r"^21 élèves"))
    adresse, octets = telecharge(a, lambda: toucher(a, "Excel", exact=True), STATS + r"students\.xlsx", b"PK")
    texte = texte_xlsx(octets)
    a.verifie("TSHALA" in texte.upper() and "BENOÎT" not in texte.upper(), f"L'Excel n'a pas le filtre : {adresse}")
    a.fermer()
    adresse, octets = telecharge(a, lambda: toucher(a, "PDF", exact=True), STATS + r"students\.pdf", b"%PDF")
    a.verifie("TSHALA" in texte_pdf(octets).upper(), "Bénédicte Tshala, sans tuteur, manque au PDF.")
    a.fermer()
    tdb(a)
    _, octets = telecharge(a, lambda: toucher(a, "PDF", exact=True), STATS + r"classes\.pdf", b"%PDF")
    a.verifie("468" in texte_pdf(octets), "Le PDF des classes ne porte pas 468.")
    a.fermer()


@scenario("la réinscription suit les anciens élèves", "ins-tdb", "reinscription", ordre=17)
def tb7(a):
    tdb(a, onglet="reinscription")
    montre(a, "404", "331", "82 % des attendus", "J - 10".replace("-", "–"), re.compile(r"^64 élèves · pas encore réinscrit"))
    toucher(a, "3ème primaire", 1)  # la première est la classe visée par la 2ème
    montre(a, re.compile(r"^12 élèves · .*3ème primaire"))
    toucher(a, "Ouvrir la Réinscription")
    a.attendre(lambda: "inscriptions-dashboard" not in a.adresse(), "la page Réinscription")


@scenario("une école sans élève le dit et mène à la première inscription", "ins-tdb", "vide", ordre=18)
def tb8(a):
    ouvrir(a, TDB, "Aucun élève inscrit pour l'instant")
    toucher(a, "Ouvrir Première inscription")
    montre(a, "Rechercher un élève", "Nouvelle inscription")


@scenario("qui n'a pas le droit ne voit pas le tableau", "ins-tdb", "prefet", ordre=19)
def tb10(a):
    rang = a.relais.rang()
    a.aller(TDB)
    a.attendre(lambda: a.adresse() != TDB or any("Accès" in t for t in lit(a)), "le refus")
    cache(a, "élèves inscrits", "À traiter")
    a.verifie(not a.relais.passages(STATS, rang), "Le préfet a lu les statistiques.")
    code, _ = api("GET", "/enrollment-stats/overview", role="PREFET")
    a.verifie(code == 403, f"Le serveur répond {code} au préfet.")


@scenario("la comptable lit le tableau sans pouvoir inscrire", "ins-tdb", "comptabilite", ordre=19)
def tb10b(a):
    tdb(a)
    montre(a, "468")
    code, _ = api("GET", "/enrollment-stats/overview", role="COMPTABILITE")
    a.verifie(code == 200, f"Le serveur répond {code} à la comptable.")


@scenario("sans réseau, les derniers chiffres restent, datés", "ins-tdb", "direction", ordre=60)
def tb11(a):
    tdb(a)
    montre(a, "468")
    a.aller("/home")
    a.relais.debrancher()
    try:
        a.aller(TDB)
        montre(a, "Hors ligne · chiffres du", "468", delai=60)
    finally:
        a.relais.retablir()
    # Le réseau revenu, l'écran rouvert relit : le bandeau « Hors ligne » part.
    a.aller("/home")
    a.aller(TDB)
    montre(a, "468")
    a.attendre(lambda: not any("Hors ligne" in x for x in a.textes()), "la fin du « Hors ligne »")
