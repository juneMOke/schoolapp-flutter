"""Les mains et les yeux du TNRA : des ordres simples envoyés à l'application."""
import json
import os
import re
import signal
import subprocess
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

DONNEES = Path(os.environ.get("TNRA_DONNEES", Path.home() / ".local/share/eteelo-tnra"))
REFERENCES = DONNEES / "references"
JOURNAL = Path(os.environ.get("TNRA_CACHE", Path.home() / ".cache/eteelo-tnra")) / "serveur.log"

FORMATS = {"poste": (1440, 1100), "tablette": (1024, 768), "telephone": (360, 740)}

# Ce qui change d'un jour à l'autre est caché avant de comparer deux captures.
MOUVANT = re.compile(
    r"à jour|il y a|à l.instant|\d{1,2}[:h]\d{2}|\d{1,2}/\d{1,2}/\d{4}"
    r"|\d{1,2}(er)? (janv|févr|mars|avr|mai|juin|juil|août|sept|oct|nov|déc)", re.I)


def _sans_coquille(image):
    """Cache le logo de l'école et le voyant de synchronisation : ils arrivent
    plus ou moins vite, et ne disent rien de la page."""
    image = image.copy()
    if image.width >= 1000:
        cache = ImageDraw.Draw(image)
        cache.rectangle((20, 20, 62, 62), fill=(128, 128, 128))
        cache.rectangle((image.width - 335, 20, image.width - 188, 48), fill=(128, 128, 128))
    return image


# Au-delà de cette part de pixels différents, l'écran a changé.
TOLERANCE = 0.0005


class Echec(Exception):
    """Ce que l'écran montre n'est pas ce qui est attendu."""


class Appli:
    def __init__(self, dossier):
        self.dossier = Path(dossier)
        self.url = f"http://127.0.0.1:{os.environ.get('TNRA_PORT', '8798')}/"
        self.nom = ""
        self.captures = []
        self.ecarts = []
        self.ecole = None
        self.relais = None  # le réseau, si TNRA_PORT_RELAIS est réglé

    # ── Ordres ──
    def ordre(self, chemin, **q):
        url = self.url + chemin + "?" + urllib.parse.urlencode(q)
        try:
            with urllib.request.urlopen(url, timeout=40) as r:
                return r.read().decode().rstrip("\n")
        except urllib.error.HTTPError as e:
            raise Echec(f"L'application a refusé « {chemin} {q} » : {e.read().decode()[:300]}")

    def demarree(self, delai=60):
        fin = time.time() + delai
        while time.time() < fin:
            try:
                if self.adresse() == "/login":
                    return
            except (OSError, Echec):
                pass
            time.sleep(1)
        raise Echec("L'application ne s'est pas ouverte sur la connexion.")

    def redemarrer(self):
        """Ferme l'application d'un coup, comme une panne de batterie, et la
        rouvre avec ses données."""
        groupe = int(Path(os.environ["TNRA_GROUPE"]).read_text())
        os.killpg(groupe, signal.SIGKILL)
        self.attendre(lambda: not self._repond(), "l'arrêt de l'application", 20)
        subprocess.Popen(["bash", os.environ["TNRA_LANCER"]])
        self.attendre(self._repond, "le redémarrage", 90)
        self.ecole = None if self.adresse() == "/login" else self.ecole

    def installer(self, donnees, version=None):
        """Repart sur l'appareil `donnees` (un nom ; neuf la première fois), avec
        l'application en cours d'essai ou une autre `version` (son exécutable)."""
        temp = Path(os.environ["TNRA_TEMP"])
        (temp / donnees).mkdir(exist_ok=True)
        lignes = [f"export XDG_DATA_HOME={temp / donnees}"] + ([f"APPLI_VUE={version}"] if version else [])
        (temp / "installation").write_text("\n".join(lignes) + "\n")
        self.redemarrer()

    def _repond(self):
        try:
            return bool(self.adresse())
        except (OSError, Echec):
            return False

    def fichier(self, chemin):
        """Le fichier que rendra la prochaine photo ou le prochain choix."""
        self.ordre("fichier", **({"path": str(chemin)} if chemin else {}))

    def lien(self):
        """Le dernier lien externe demandé (WhatsApp, téléphone), ou « ». Il ne s'ouvre jamais."""
        return self.ordre("lien").strip()

    def adresse(self):
        return self.ordre("where")

    def aller(self, page, **question):
        """Ouvre une adresse (« /home/boutique-stock »), ou une page Résultats
        par son nom court : tableau, saisie, classe, palmares…"""
        q = "?" + urllib.parse.urlencode(question) if question else ""
        self.ordre("go", to=(page if page.startswith("/") else f"/home/resultats-{page}") + q)

    def fermer(self):
        """Referme toute fenêtre restée ouverte par-dessus la page."""
        self.ordre("fermer")

    def menu(self, deplie):
        """Déplie ou réduit le menu latéral (à partir de 1100 px de large)."""
        def fait():
            return ("Tableau de bord scolaire" in self.textes()) == deplie
        for _ in range(3):  # juste après une connexion, le premier appui se perd
            if fait():
                return
            self.toucher_point(*((41, 41) if deplie else (232, 41)))
            time.sleep(1)
        self.attendre(fait, "le menu " + ("déplié" if deplie else "réduit"), 10)

    def format(self, nom, texte=1):
        w, h = FORMATS[nom] if isinstance(nom, str) else nom
        self.ordre("size", w=w, h=h, ts=texte)

    def toucher(self, texte, n=0):
        """Touche un texte affiché ; attend qu'il apparaisse. `n` départage les
        textes identiques, dans l'ordre de l'écran ; -1 = le dernier, donc celui
        de la fenêtre ouverte par-dessus la page."""
        self.voit(texte)
        if n < 0:
            vus = self.textes()
            n += sum(t.strip() == texte for t in vus) or sum(texte in t for t in vus)
        r = self.ordre("tap", text=texte, n=n)
        if r.startswith("INTROUVABLE"):
            raise Echec(f"Rien à toucher : « {texte} ».")

    def toucher_point(self, x, y):
        self.ordre("tap", x=x, y=y)

    def taper(self, texte, champ=None):
        self.ordre("type", text=texte, **({} if champ is None else {"n": champ}))

    def champs(self):
        """Le contenu des champs de saisie, au même rang que `taper`. Les textes
        affichés, eux, comptent aussi les exemples masqués des champs."""
        return [l[1:] for l in self.ordre("champs").splitlines() if l.startswith("=")]

    def lignes(self):
        """Les textes affichés : [(x, y, largeur, hauteur, texte)]."""
        out = []
        for ligne in self.ordre("texts").splitlines():
            m = re.match(r"(-?\d+),(-?\d+) (\d+)x(\d+) \| (.*)", ligne)
            if m:
                out.append((*map(int, m.groups()[:4]), m[5]))
        return out

    def textes(self):
        return [t for *_, t in self.lignes()]

    def session(self):
        """{ecole, jeton: {uid, ecole}, attente, erreurs} : l'école ouverte sur
        l'appareil, celle du jeton, et ce qui attend de partir."""
        return json.loads(self.ordre("session"))

    def survoler(self, x, y):
        self.ordre("survol", x=x, y=y)

    def glisser(self, depart, arrivee, doigt=False):
        """Glisse d'un point à un autre ; au doigt, après un appui long."""
        (x, y), (x2, y2) = depart, arrivee
        self.ordre("glisser", x=x, y=y, x2=x2, y2=y2, **({"touch": 1} if doigt else {}))

    # ── Attentes et contrôles ──
    def attendre(self, condition, quoi, delai=45):
        fin = time.time() + delai
        while True:
            valeur = condition()
            if valeur:
                return valeur
            if time.time() > fin:
                raise Echec(f"Attendu pendant {delai} s, jamais vu : {quoi}.")
            time.sleep(0.4)

    def voit(self, texte, delai=45):
        """Un texte (ou un motif re.compile) finit par s'afficher."""
        def la():
            for t in self.textes():
                if texte.search(t) if isinstance(texte, re.Pattern) else texte in t:
                    return t
        nom = texte.pattern if isinstance(texte, re.Pattern) else texte
        return self.attendre(la, f"« {nom} »", delai)

    def ne_voit_plus(self, texte, delai=45):
        self.attendre(lambda: not any(texte in t for t in self.textes()),
                      f"la disparition de « {texte} »", delai)

    def ne_voit_pas(self, motif):
        vus = [t for t in self.textes() if re.search(motif, t, re.I)]
        if vus:
            raise Echec(f"Ne devrait pas s'afficher ({motif}) : {vus[:5]}")

    def verifie(self, condition, message):
        if not condition:
            raise Echec(message)

    def aucune_erreur(self):
        """Ni exception, ni débordement depuis le dernier contrôle."""
        e = self.ordre("errors")
        if e != "aucune":
            raise Echec("Erreurs dans l'application : " + e[:600])

    def base(self, requete):
        """Lit la base du TNRA (jamais celle de la recette)."""
        assert re.match(r"\s*(select|with)\b", requete, re.I), "lecture seulement"
        r = subprocess.run(
            ["docker", "exec", os.environ["TNRA_PG_CONTENEUR"], "psql", "-U",
             os.environ["TNRA_PG_USER"], "-d", os.environ["TNRA_BASE"], "-Atc", requete],
            capture_output=True, text=True, timeout=60)
        if r.returncode:
            raise Echec("Base : " + r.stderr[:300])
        return r.stdout.strip()

    def appels(self, chemin, depuis=0):
        """Les réponses du serveur à `chemin` : [(code, ms)], dans l'ordre."""
        vus = re.findall(rf"GET /api/v1/{re.escape(chemin)} -> (\d+) \((\d+) ms\)", JOURNAL.read_text(errors="replace"))
        return [(int(c), int(ms)) for c, ms in vus][depuis:]

    # ── Connexion ──
    def connexion(self, ecole):
        if self.ecole == ecole and self.adresse().split("?")[0] != "/login":
            return
        self.fermer()  # une fenêtre laissée par un échec prendrait l'appui
        self.format("poste")
        if self.adresse() != "/login":
            self.deconnexion()
        self.voit("Se connecter")
        self.taper(os.environ[f"TNRA_{ecole.upper()}_EMAIL"], champ=0)
        self.taper(os.environ.get(f"TNRA_{ecole.upper()}_MOT_DE_PASSE") or os.environ["TNRA_MOT_DE_PASSE"], champ=1)
        self.toucher("Se connecter")
        # Un compte à plusieurs écoles, ou l'équipe ETEELO, arrive sur la liste.
        self.attendre(lambda: self.adresse() in ("/home", "/ecoles"), "l'arrivée après la connexion", 60)
        self.ecole = ecole

    def deconnexion(self):
        if self.adresse().split("?")[0] != "/ecoles":
            self.ordre("go", to="/home")
            self.voit("Accueil")
        else:
            self.ordre("go", to="/ecoles")  # ferme une fiche, tenue par l'adresse
            time.sleep(1)
        if any("à arbitrer" in t for t in self.textes()):
            self.toucher("Traité")  # l'alerte d'argent descend toute la barre
            time.sleep(1)
        self.toucher_point(1331, 34)  # la même place dans les deux barres
        self.attendre(lambda: self.adresse() == "/login", "la déconnexion")
        self.ecole = None

    # ── Captures ──
    def _photo(self):
        with tempfile.NamedTemporaryFile(suffix=".png") as f:
            self.ordre("shot", path=f.name)
            return Image.open(f.name).convert("RGB").copy()

    def charge(self, delai=60):
        """Attend que plus rien ne charge : ni squelette, ni copie en attente."""
        self.attendre(lambda: self.ordre("skeletons") == "0"
                      and not any("mise à jour en cours" in t for t in self.textes()),
                      "la fin du chargement", delai)

    def _photo_stable(self):
        """Deux photos identiques de suite, sans rien qui charge autour.

        Une lecture peut partir juste après une autre, et finir entre une photo
        et le contrôle : on contrôle donc avant et après chacune.
        """
        avant = None
        for _ in range(40):
            self.charge()
            photo = self._photo()
            if self.ordre("skeletons") != "0":
                avant = None
            elif avant is not None and ImageChops.difference(avant, photo).getbbox() is None:
                return photo
            else:
                avant = photo
            time.sleep(0.7)
        raise Echec("La page n'a jamais fini de charger ou de bouger.")

    def capture(self, nom):
        """Compare l'écran à sa capture de référence, ou la propose."""
        image = self._photo_stable()
        cache = ImageDraw.Draw(image)
        for x, y, w, h, t in self.lignes():
            if MOUVANT.search(t):
                cache.rectangle((x - 2, y - 2, x + w + 2, y + h + 2), fill=(128, 128, 128))
        fichier = f"{nom}.png"
        image.save(self.dossier / fichier)
        reference = REFERENCES / fichier
        if not reference.exists():
            self.captures.append({"nom": nom, "etat": "nouvelle"})
            return
        avant = Image.open(reference).convert("RGB")
        avant.save(self.dossier / f"{nom}.reference.png")
        if avant.size != image.size:
            part = 1.0
        else:
            delta = ImageChops.difference(_sans_coquille(avant), _sans_coquille(image)).convert("L").point(lambda v: 255 if v > 24 else 0)
            part = delta.histogram()[255] / (image.width * image.height)
            if part > TOLERANCE:
                montre = Image.blend(image, Image.new("RGB", image.size, "white"), 0.6)
                montre.paste((214, 40, 40), mask=delta)
                montre.save(self.dossier / f"{nom}.ecart.png")
        etat = "ecart" if part > TOLERANCE else "ok"
        self.captures.append({"nom": nom, "etat": etat, "part": part})
        if etat == "ecart":
            # Le parcours continue : un écart visuel ne cache pas la suite.
            self.ecarts.append(f"« {nom} » a changé ({part:.2%} de l'image).")

    # ── Maquettes ──
    def maquette(self, nom, image, defile=0, texte=1, fige=True, souris=None):
        """Prend l'écran au format de sa maquette (dans TNRA_MAQUETTES, hors du
        dépôt) et garde ses textes : `tnra/maquette.py` les compare ensuite.
        Une image « page entière » donne un écran aussi haut qu'elle ; `defile`
        est un nombre de points, ou la fonction qui le calcule une fois au format.
        `souris` : où la poser une fois au format (sinon une bulle peut s'ouvrir)."""
        dossier = os.environ.get("TNRA_MAQUETTES")
        if not dossier:
            return
        modele = Path(dossier) / f"{image}.jpg"
        self.format(Image.open(modele).size, texte)
        if defile:
            self.ordre("scroll", dy=defile() if callable(defile) else defile)
        if souris:
            self.survoler(*souris)
        # Un écran qui charge bat sans fin : il se prend tel quel.
        photo = self._photo_stable() if fige else self._photo()
        photo.save(self.dossier / f"{nom}.png")
        (self.dossier / f"{nom}.textes").write_text(self.ordre("texts"))
        with open(self.dossier / "maquettes.txt", "a") as f:
            f.write(f"{nom}\t{modele}\n")
        self.aucune_erreur()
