"""Cours, vague 2 : Cours ▸ Mes cours et la leçon au journal, vus par l'enseignant et vérifiés dans la base du serveur.

Dans l'ordre de `ordre` (`ecrit` les garde ensemble) : le chapitre ajouté en M3 sert aux suivants."""
from scenarios import scenario
from scenarios.cours.gestes import (ALGEBRE, AUJOURDHUI, JOURNAL, SEPTIEME, SEPTIEME_B, attend_base, couper_reseau, cours, lignes,
                                    lit, montre, ouvrir, pause, rendre_reseau, tout_parti)
from scenarios.cours.programmes import direction, maths

MES_COURS = "/home/course-programme"
AIRES, LECONS = "Les aires", ["Aire du rectangle", "Aire du triangle", "Aire du disque"]


def ouvrir_cours(a, attendu="Programme", **q):
    ouvrir(a, MES_COURS, attendu, programme=maths(), **q)


def chapitre_en_base(a, champ):
    return a.base(f"select {champ} from programme_chapitre where titre = '{AIRES}' and programme_id = '{maths()}'")


def seance(a, champ):
    return a.base(f"select {champ} from journal_seance where cours_id = '{cours()}' and date_seance = '{AUJOURDHUI}'")


@scenario("M1 Mes cours : un cours par niveau, pour mes classes", "course-programme", "enseignant", ordre=80)
def liste(a):
    ouvrir(a, MES_COURS)
    montre(a, "Tous mes cours", delai=120)  # la toute première descente de ce compte : 40 cours
    montre(a, "Mathématiques", "Où en sont vos classes")
    a.capture("cours-m1-liste")


@scenario("M2 Le cours ouvert : les chapitres, dans l'ordre de l'école", "course-programme", "enseignant", ordre=81)
def cours_ouvert(a):
    ouvrir_cours(a, "L'école fixe l'ordre")
    attendus = [t for t, in lignes(a, f"select titre from chapitre where cours_id = '{cours()}'")]
    a.verifie(attendus, "Aucun chapitre en Algèbre.")
    for titre in attendus[:5]:
        montre(a, titre)
    a.capture("cours-m2-cours")


@scenario("M3 Un chapitre ajouté hors ligne part au retour du réseau, pour les deux classes", "course-programme", "enseignant", ecrit=True, ordre=82)
def ajouter(a):
    ouvrir_cours(a, "Ajouter un chapitre")
    tout_parti(a)
    couper_reseau(a)
    try:
        a.toucher("Ajouter un chapitre")
        montre(a, "Nouveau chapitre")
        if "Choisir" in " ".join(lit(a)):
            a.toucher("Choisir", -1)
            a.toucher(ALGEBRE, -1)
        a.taper(AIRES, champ=0)
        a.taper("Calculer l'aire d'une figure simple", champ=1)
        a.taper("\n".join(LECONS), champ=2)
        a.toucher("Exposé magistral")
        a.capture("cours-m3-formulaire")
        a.toucher("Créer le chapitre", -1)
        montre(a, "Chapitre ajouté pour", "Sur la tablette")
        a.verifie(chapitre_en_base(a, "count(*)") == "0", "Parti sans réseau ?")
        a.redemarrer()
        ouvrir_cours(a, AIRES)
    finally:
        rendre_reseau(a)
    attend_base(a, lambda: chapitre_en_base(a, "origine"), "ENSEIGNANT", "le chapitre en base", 90)
    tout_parti(a)
    a.ne_voit_plus("Sur la tablette")
    classes = lignes(a, "select k.name from chapitre e join cours c on c.id = e.cours_id join classrooms k on k.id = c.classroom_id "
                        f"where e.titre = '{AIRES}' order by 1")
    a.verifie([c for c, in classes] == [SEPTIEME, SEPTIEME_B], f"Classes servies : {classes}")
    lecons = a.base("select string_agg(l.titre, ',' order by l.ordre) from lecon l join programme_chapitre c on c.id = l.chapitre_id "
                    f"where c.titre = '{AIRES}'")
    a.verifie(lecons == ",".join(LECONS), f"Leçons en base : {lecons}")
    montre(a, "Ajouté par vous")
    a.capture("cours-m3-ajoute")


@scenario("M4 Le chapitre et ses leçons se lisent en fenêtre", "course-programme", "enseignant", ecrit=True, ordre=83)
def apercu(a):
    ouvrir_cours(a, AIRES)
    a.toucher(AIRES)
    montre(a, *LECONS, "Ouvrir le chapitre")
    a.capture("cours-m4-chapitre")
    a.toucher("Ouvrir le chapitre", -1)
    montre(a, LECONS[0], "Ne pas traiter", "Partir d'un plan type")
    a.toucher("Suivi des classes")
    montre(a, "Calculer l'aire d'une figure simple")
    a.toucher("Préparation", -1)
    montre(a, "Exposé magistral")
    a.capture("cours-m4-preparation")


@scenario("M5 Au journal : la leçon se choisit, se termine, et la classe avance", "class-journal", "enseignant", ecrit=True, ordre=84)
def lecon_au_journal(a):
    ouvrir(a, JOURNAL, "Mardi 12 janvier", jour=AUJOURDHUI)
    tout_parti(a)
    if "Compléter" in lit(a):  # S12 a déjà rempli cette séance
        a.toucher("Compléter")
    else:
        a.toucher("Algèbre")
        a.toucher("Remplir", -1)
    if any("Écrire librement" in t for t in lit(a)):
        a.toucher("Écrire librement")
    montre(a, "Chapitre du programme")
    pause(2)  # la fenêtre propose le chapitre prévu juste après s'être ouverte
    vus = lit(a)
    a.toucher(vus[vus.index("Chapitre du programme") + 1], -1)  # le choix du moment
    a.toucher(AIRES, -1)
    montre(a, LECONS[0], "Leçon terminée avec cette séance")
    a.toucher("Leçon terminée avec cette séance")
    a.capture("cours-m5-saisie")
    pause(2)
    tout_parti(a)
    attend_base(a, lambda: seance(a, "(select titre from lecon where id = lecon_id) || '|' || lecon_terminee"), f"{LECONS[0]}|true",
                "la leçon en base")
    ouvrir_cours(a, AIRES)
    montre(a, "1 sur 3 leçons")
    a.capture("cours-m5-avancement")


@scenario("M6 L'avancement calculé sur la tablette égale celui du serveur", "course-programme", "enseignant", ecrit=True, ordre=85)
def avancement(a):
    ouvrir(a, MES_COURS, "Tous mes cours")
    lu = direction("GET", f"/{maths()}")[1]["parClasse"]
    noms = dict(lignes(a, "select id, name from classrooms"))
    compares = [c["vu"] for c in lu if noms.get(c["classroomId"]) in (SEPTIEME, SEPTIEME_B) and c["commence"] and c["vu"] is not None]
    a.verifie(compares and max(compares) > 0, f"Rien à comparer : {lu}")
    for vu in compares:
        montre(a, f"{vu} %")
    # Le chapitre ajouté ici est redescendu : sa fiche se modifie.
    ouvrir_cours(a, AIRES)
    a.toucher(AIRES, -1)
    a.toucher("Ouvrir le chapitre", -1)
    montre(a, "Partir d'un plan type")
    a.ne_voit_plus("se télécharge")


@scenario("M7 Sans cours : l'écran le dit", "course-programme", "sanscours", ordre=86)
def sans_cours(a):
    ouvrir(a, MES_COURS, "Aucun cours pour le moment")
