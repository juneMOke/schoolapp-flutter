"""Cours, vague 2 : l'écran Chapitre de l'enseignant, vérifié dans la base du serveur.

Il suit `mes_cours` : le chapitre ajouté en M3, dont la première leçon est terminée en M5."""
from scenarios import scenario
from scenarios.cours.gestes import ALGEBRE, attend_base, cache, couper_reseau, cours, lit, montre, pause, rendre_reseau, tout_parti
from scenarios.cours.mes_cours import AIRES, LECONS, ouvrir_cours
from scenarios.cours.programmes import direction

OBJECTIF, VOLUMES = "Calculer l'aire d'une figure simple", "Les volumes"


def chapitre(a):
    return a.base(f"select id from programme_chapitre where titre = '{AIRES}'")


def lecon(a, rang):
    return a.base(f"select id from lecon where chapitre_id = '{chapitre(a)}' and titre = '{LECONS[rang]}'")


def ouvrir_chapitre(a, attendu=AIRES, rang=None, **q):
    if rang is not None:
        q["lecon"] = lecon(a, rang)
    ouvrir_cours(a, attendu, chapitre=chapitre(a), **q)


def suivi(a, rang, champ):
    return a.base(f"select {champ} from lecon_suivi where lecon_id = '{lecon(a, rang)}' and cours_id = '{cours()}'")


def blocs(a, rang):
    return a.base(f"select coalesce(jsonb_path_query_array(blocs, '$[*].*')::text, '') from lecon_version where lecon_id = '{lecon(a, rang)}'")


@scenario("C1 Le chapitre s'ouvre sur la leçon où en est la classe", "course-programme", "enseignant", ecrit=True, ordre=87)
def lecture(a):
    a.redemarrer()  # M3 a coupé le réseau : un cycle neuf dit s'il manque encore un flux
    ouvrir_chapitre(a)
    montre(a, *LECONS, "Ne pas traiter", "Cette leçon n'est pas encore rédigée")
    tout_parti(a)
    montre(a, "À jour", delai=90)
    a.capture("cours-c1-lecons")
    a.toucher("Suivi des classes")
    montre(a, "Leçons faites", "Objectifs atteints", "Évaluations sur ce chapitre")
    a.capture("cours-c1-suivi")


@scenario("C2 Une leçon rédigée hors ligne survit au redémarrage et arrive au serveur", "course-programme", "enseignant", ecrit=True, ordre=88)
def rediger(a):
    ouvrir_chapitre(a, LECONS[1], rang=1)
    tout_parti(a)
    couper_reseau(a)
    try:
        a.toucher("Partir d’un plan type")
        montre(a, "Terminer")
        a.taper("Un champ coupé en deux : [[1/2]] chacun", champ=1)
        pause(2)
        a.toucher("Terminer")
        montre(a, "Un champ coupé en deux")
        cache(a, "[[1/2]]")
        a.capture("cours-c2-redigee")
        a.redemarrer()
        ouvrir_chapitre(a, "Un champ coupé en deux", rang=1)
    finally:
        rendre_reseau(a)
    tout_parti(a, 90)
    a.attendre(lambda: "[[1/2]] chacun" in blocs(a, 1), "la leçon rédigée en base")


@scenario("C3 « Ne pas traiter » : la direction demande de reprendre, l'enseignant reprend", "course-programme", "enseignant", ecrit=True, ordre=89)
def ne_pas_traiter(a):
    ouvrir_chapitre(a, LECONS[2], rang=2)
    a.toucher("Ne pas traiter")
    montre(a, "Pour quelles classes ?")
    vus = lit(a)
    a.toucher(a.textes()[vus.index("Pour quelles classes ?") + 1], -1)
    a.toucher("Manque de temps", -1)
    a.capture("cours-c3-fenetre")
    a.toucher("Confirmer")
    attend_base(a, lambda: suivi(a, 2, "non_traitee || '|' || lower(motif)"), "true|manque de temps", "le motif en base")
    tout_parti(a)
    montre(a, "Motif : manque de temps", "Remettre")
    code, corps = direction("PUT", f"/lecons-non-traitees/{lecon(a, 2)}/{cours()}",
                            {"decision": "REPRISE_DEMANDEE", "message": "Le compas est arrivé"})
    a.verifie(code == 200, f"Décision refusée : {code} {corps}")
    a.redemarrer()
    ouvrir_chapitre(a, "Le compas est arrivé", rang=2)
    a.capture("cours-c3-reprise")
    a.toucher("D’accord, je la reprends")
    attend_base(a, lambda: suivi(a, 2, "non_traitee"), "f", "la leçon remise en base")
    tout_parti(a)
    a.ne_voit_plus("Le compas est arrivé")


@scenario("C4 Un objectif coché pour une classe arrive au serveur", "course-programme", "enseignant", ecrit=True, ordre=90)
def objectif(a):
    ouvrir_chapitre(a, "Objectifs atteints", partie="tracking")
    x, l = next((x, l) for x, _, l, _, t in a.lignes() if t == "7ème Année")
    y, h = next((y, h) for _, y, _, h, t in a.lignes() if t.replace("’", "'") == OBJECTIF)
    a.toucher_point(x + l // 2, y + h // 2)
    attend_base(a, lambda: a.base(f"select string_agg(cours_id || '|' || atteint, ',') from objectif_atteint where chapitre_id = '{chapitre(a)}'"),
                f"{cours()}|true", "l'objectif en base")
    tout_parti(a)
    a.capture("cours-c4-objectif")


@scenario("C5 Préparer : une leçon de plus et une note", "course-programme", "enseignant", ecrit=True, ordre=91)
def preparer(a):
    ouvrir_chapitre(a, "Préparer")
    a.toucher("Préparer")
    montre(a, "Le chapitre", LECONS[0])
    cache(a, "Supprimer le chapitre")  # commencé au journal : il reste
    rang = next(i for i, c in enumerate(a.champs()) if LECONS[0] in c)
    a.taper("\n".join([*LECONS, "Aire du trapèze"]), champ=rang)
    a.toucher("Enregistrer", -1)
    attend_base(a, lambda: a.base("select string_agg(titre, ',' order by ordre) from lecon where chapitre_id = "
                                  f"'{chapitre(a)}'"), ",".join([*LECONS, "Aire du trapèze"]), "les leçons en base")
    tout_parti(a)
    # Ce qui était écrit et coché tient : les leçons gardent leur identité.
    a.verifie("[[1/2]] chacun" in blocs(a, 1), "La leçon rédigée a été perdue.")
    ouvrir_chapitre(a, "Mes notes", partie="preparation")
    a.toucher("Ajouter")
    a.taper("Apporter le compas", champ=0)
    a.toucher("Enregistrer", -1)
    montre(a, "Apporter le compas", "Mes notes (1)")
    tout_parti(a)
    a.capture("cours-c5-preparation")


@scenario("C6 Un chapitre jamais commencé se supprime, de la tablette et du serveur", "course-programme", "enseignant", ecrit=True, ordre=92)
def supprimer(a):
    def en_base():
        return a.base(f"select id from programme_chapitre where titre = '{VOLUMES}'")

    ouvrir_cours(a, "Ajouter un chapitre")
    a.toucher("Ajouter un chapitre")
    montre(a, "Nouveau chapitre")
    if "Choisir" in " ".join(lit(a)):
        a.toucher("Choisir", -1)
        a.toucher(ALGEBRE, -1)
    a.taper(VOLUMES, champ=0)
    a.toucher("Créer le chapitre", -1)
    a.attendre(en_base, "le chapitre en base")
    tout_parti(a)
    ouvrir_cours(a, VOLUMES, chapitre=en_base())
    a.toucher("Préparer")
    a.toucher("Supprimer le chapitre")
    montre(a, "quittent toutes vos classes")
    a.capture("cours-c6-confirmer")
    a.toucher("Supprimer", -1)
    attend_base(a, en_base, "", "le chapitre parti de la base")
    tout_parti(a)
    a.ne_voit_plus(VOLUMES)
