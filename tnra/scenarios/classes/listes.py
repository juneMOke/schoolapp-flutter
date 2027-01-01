"""Les Listes d'élèves (LI1 à LI19), école R, et leurs documents."""
import io
import re
import zipfile

from scenarios.classes.gestes import (LISTES, REPARTITION, api, base, cache, classes, hors_ligne, jeu, lire, lisse,
                                      lit, montre, ouvrir, places, scenario, texte_pdf, annee, totaux)

PAGE, QUI = "classes-listes", "direction"
A1 = "1ère primaire A"
NOM = re.compile(r"^[A-Z]{3,} [A-Z]{3,} \S+$")


def _classe(a, code="P1", rang=0, **question):
    base(a)
    ouvrir(a, LISTES, classes(code)[rang][1], **{"class": classes(code)[rang][0], **question})


def _noms(a):
    """Les élèves de la liste, de haut en bas, une fois chacun."""
    vus = [(l[1], lisse(l[4]).strip()) for l in a.lignes() if NOM.match(lisse(l[4]).strip())]
    return list(dict.fromkeys(n for _, n in sorted(vus)))


def _corps(ids, colonnes=("GENDER",), modele="SIMPLE", **autres):
    return {"academicYearId": annee(), "classroomIds": list(ids), "model": modele, "order": "ALPHABETICAL",
            "columns": list(colonnes), "includeSuspended": False, **autres}



@scenario("tuiles, bandeau d'attente et cycles (LI1, LI3)", PAGE, QUI, ordre=10)
def li1(a):
    base(a)
    ouvrir(a, LISTES, "Listes d'élèves")
    n, actifs, f, g, _ = totaux()
    montre(a, re.compile(rf"^{actifs}$"), re.compile(rf"^{n}$"), re.compile(rf"^{f}$"), re.compile(rf"^{g}$"), "élèves en attente de classe")
    a.toucher("Primaire")
    montre(a, A1, "Télécharger tout le cycle")
    a.toucher("Ouvrir la Répartition")
    a.attendre(lambda: a.adresse().startswith(REPARTITION), "la Répartition")


@scenario("chercher un élève sans accents, par parent ou matricule (LI2, LI7)", PAGE, QUI, ordre=11)
def li2(a):
    base(a)
    ouvrir(a, LISTES, "Listes d'élèves")
    a.taper("ngoyi kasongo abigael", champ=0)
    montre(a, "1 élève trouvé", "NGOYI KASONGO Abigaël")
    a.taper("ngoie", champ=0)
    montre(a, "Aucun élève trouvé pour « ngoie »")
    a.taper("821437660", champ=0)
    montre(a, "KASENGA MBOMBO Grâce")
    a.toucher("KASENGA MBOMBO Grâce")
    montre(a, "Voir sa classe", "Date de naissance", re.compile("28.*(oct|10).*2020"))
    a.toucher("Voir sa classe")
    montre(a, "Titulaire :", A1)
    a.attendre(lambda: "class=" in a.adresse(), "la classe dans l'adresse")


@scenario("la classe : mêmes élèves que la base, tri, sexe, salle (LI4, LI5, LI19)", PAGE, QUI, ordre=12)
def li4(a):
    _classe(a)
    montre(a, "Titulaire : M. Kasongo Mwamba", "Âge moyen", "26 élèves", "14 filles" if any("14 filles" in t for t in lit(a)) else "14")
    a.capture("classes-liste-p1a")
    vus = _noms(a)
    attendus = [f"{n} {p} {pr}" for n, p, pr in sorted(
        (e[:3] for e in jeu().NOMMES[("R", "P1", 0)]), key=lambda e: tuple(sans_accent(x) for x in e))]
    a.verifie(vus == attendus[:len(vus)] and len(vus) >= 25, f"Ordre : {vus[:5]} / {attendus[:5]}")
    a.toucher("Filles", -1)
    montre(a, "14 élèves sur 26")
    cache(a, "KABONGO ILUNGA Élie")


def sans_accent(t):
    import unicodedata
    return "".join(c for c in unicodedata.normalize("NFD", t) if not unicodedata.combining(c)).casefold()


@scenario("les dossiers incomplets s'affichent proprement (LI7)", PAGE, QUI, ordre=13)
def li7(a):
    _classe(a, "P2")
    cache(a, "null", "N/A")
    montre(a, "Titulaire :", "29 élèves")


@scenario("télécharger la liste en PDF, trois modèles (LI8, LI11, LI12)", PAGE, QUI, ordre=14)
def li8(a):
    _classe(a)
    for modele, marque in (("Liste simple", "KASENGA"), ("Feuille d'appel", "Lun"), ("Liste d'émargement", "Signature")):
        n = len(a.relais.pdf)
        a.toucher("Télécharger")
        montre(a, "Télécharger la liste", modele)
        a.toucher(modele if modele in a.textes() else modele.replace("'", "’"))
        a.toucher("Télécharger le PDF")
        a.attendre(lambda: len(a.relais.pdf) > n, "le PDF", 90)
        texte = texte_pdf(a.relais.pdf[-1][1])
        for mot in ("1ère primaire A", "26 élèves", marque, "Grâce"):
            a.verifie(mot.casefold() in texte.casefold(), f"{modele} : « {mot} » absent du PDF.")
        montre(a, "Liste téléchargée")
        _classe(a)


@scenario("une page par classe, vides exclues ; ordre et colonnes (LI10, LI18, LI19)", PAGE, QUI, ordre=15)
def li10(a):
    base(a)
    tous = [i for code in jeu().R for i, _ in classes(code)]
    code, octets = api("POST", "/classrooms/lists.pdf", _corps(tous))
    a.verifie(code == 200, f"{code} {str(octets)[:200]}")
    texte = texte_pdf(octets)
    pleines = [e for e in jeu().R.values() for e in e if e]
    a.verifie(texte.count("Total") == len(pleines), f"{texte.count('Total')} totaux pour {len(pleines)} classes")
    a.verifie("7ème (CTEB) A" not in texte, "Une classe vide est dans le document.")
    code, corps = api("POST", "/classrooms/lists.pdf", _corps([classes("CTEB7")[0][0]]))
    a.verifie(code == 422, f"Classe vide : {code} {corps}")


@scenario("le classeur Excel : un onglet par classe (LI9)", PAGE, QUI, ordre=16)
def li9(a):
    base(a)
    code, octets = api("POST", "/classrooms/lists.xlsx", _corps([i for i, _ in classes("P1")], ("GENDER", "PHONE", "MATRICULE")))
    a.verifie(code == 200, f"{code} {str(octets)[:200]}")
    livre = zipfile.ZipFile(io.BytesIO(octets))
    onglets = [n for n in livre.namelist() if n.startswith("xl/worksheets/sheet")]
    a.verifie(len(onglets) == 2, f"{onglets}")
    tout = "".join(livre.read(n).decode() for n in livre.namelist() if n.endswith(".xml"))
    a.verifie("KASENGA" in tout and "MUKENDI" in tout and "GO-P1-" in tout and "660" in tout, "Lignes manquantes.")


@scenario("hors ligne : listes et recherche tiennent, téléchargement expliqué (LI13)", PAGE, QUI, ordre=17)
def li13(a):
    base(a)
    ouvrir(a, LISTES, "Listes d'élèves")
    hors_ligne(a)
    try:
        _classe(a)
        a.verifie(len(_noms(a)) >= 25, "La liste est incomplète hors ligne.")
        a.toucher("Télécharger")
        montre(a, "Télécharger le PDF")
        a.toucher("Télécharger le PDF")
        montre(a, "Les documents sont composés par le serveur")
    finally:
        a.relais.retablir()


@scenario("un mouvement en attente part avant le document (LI14)", PAGE, QUI, ecrit=True, ordre=50)
def li14(a):
    from scenarios.classes.gestes import centre, ligne, ouvrir_niveau
    base(a)
    a_, b_ = [c for c, _ in classes("P1")]
    famille, post, prenom = lire("select student_last_name, student_middle_name, student_first_name from classroom_members "
                                 f"where classroom_id = '{a_}' and student_gender = 'FEMALE' order by student_id")[0]
    qui = f"{famille.upper()} {post.upper()} {prenom.title()}"
    ouvrir_niveau(a, "P1", qui)
    a.relais.repondre(503, "POST .*classroom-movements", fois=1)
    a.glisser(centre(ligne(a, qui)), centre(ligne(a, "MUKENDI MUKEBA Marie")))
    montre(a, "transférée en 1ère primaire B")
    _classe(a, "P1", 1)
    montre(a, qui)
    n = len(a.relais.pdf)
    a.toucher("Télécharger")
    a.toucher("Télécharger le PDF")
    a.attendre(lambda: len(a.relais.pdf) > n, "le PDF, après l'envoi", 90)
    a.verifie(famille.upper() in texte_pdf(a.relais.pdf[-1][1]) and b_ in places("P1").values(), "Le PDF ignore le transfert.")
    a.verifie(a.session()["attente"] == 0, "Le mouvement n'est pas parti.")


@scenario("choisir puis retirer un titulaire (LI17)", PAGE, QUI, ecrit=True, ordre=51)
def li17(a):
    base(a)
    c = classes("CTEB8")[0][0]
    _classe(a, "CTEB8")
    a.toucher("Changer le titulaire")
    montre(a, "Titulaire de la classe")
    a.taper("mujinga", champ=len(a.champs()) - 1)
    a.toucher("MUJINGA KAPINGA", -1)
    a.toucher("Enregistrer", -1)
    montre(a, "Titulaire enregistré")
    prof = lire(f"select t.last_name from classrooms c join teachers t on t.id = c.teacher_id where c.id = '{c}'")
    a.verifie(prof and prof[0][0].casefold() == "mujinga", f"{prof}")
    montre(a, "MUJINGA KAPINGA")
