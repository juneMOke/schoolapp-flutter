"""Le réseau du TNRA : un relais entre l'application et le serveur, qui sait
tomber en panne sur commande. Le serveur, lui, n'en sait rien.

    relais.couper()                       chaque requête est raccrochée
    relais.debrancher()                   plus aucun réseau : connexion refusée
    relais.perdre_reponse("sync/staff")   le serveur écrit, l'app ne le sait pas
    relais.repondre(503, "sync/staff")    une panne passagère
    relais.retenir("staff-stats")          une lecture qui n'en finit pas
    relais.garder("auth/refresh")          le serveur répond, l'app l'apprend plus tard
    relais.liberer()                       la réponse gardée arrive enfin
    relais.repondre(403, "sync/", entetes={…}, corps={…})   un refus choisi
    relais.retablir()                     tout redevient normal

Chaque panne vise les n prochaines requêtes dont « MÉTHODE chemin » contient
le motif : `POST .*/sync/staff-members$` épargne la descente."""
import base64
import http.client
import json
import re
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

A_NE_PAS_RELAYER = {"connection", "keep-alive", "transfer-encoding", "content-length", "host"}


def porteur(entetes):
    """(compte, école) lus dans le jeton d'une requête ; le jeton lui-même n'est
    jamais gardé."""
    jeton = (entetes.get("Authorization") or "").removeprefix("Bearer ").split(".")
    if len(jeton) != 3:
        return None, None
    try:
        dit = json.loads(base64.urlsafe_b64decode(jeton[1] + "=" * (-len(jeton[1]) % 4)))
    except ValueError:
        return None, None
    return dit.get("uid"), dit.get("schoolId")


class Relais:
    def __init__(self, port, port_serveur):
        self.port_serveur = port_serveur
        self._verrou = threading.Lock()
        self._coupe = False
        self._pannes = []
        self.vus = []
        self.porteurs = []  # au même rang que `vus` : (compte, école, X-School-Id)
        self.pdf = []  # [(chemin, octets, Content-Disposition)] : ce que l'app a reçu
        self._liens = set()  # les connexions que l'app garde ouvertes
        relais = self

        class Main(BaseHTTPRequestHandler):
            protocol_version = "HTTP/1.1"

            def setup(self):
                super().setup()
                relais._liens.add(self.connection)

            def finish(self):
                relais._liens.discard(self.connection)
                super().finish()

            def _passer(self):
                relais._traiter(self)

            do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = do_HEAD = do_OPTIONS = _passer

            def log_message(self, *_):
                pass

        self._port, self._main, self._http = port, Main, None
        self._ecouter()

    def _ecouter(self):
        if self._http:
            return
        self._http = ThreadingHTTPServer(("127.0.0.1", self._port), self._main)
        self._http.daemon_threads = True
        threading.Thread(target=self._http.serve_forever, args=(0.1,), daemon=True).start()

    # ── Ordres ──
    def couper(self):
        with self._verrou:
            self._coupe = True

    def debrancher(self):
        """Hors ligne pour de bon : la connexion est REFUSÉE. `couper`, lui,
        l'accepte puis raccroche — l'app y voit une réponse perdue."""
        self.couper()
        if self._http:
            self._http.shutdown()
            self._http.server_close()
            self._http = None
            for lien in list(self._liens):
                try:
                    lien.shutdown(2)
                except OSError:
                    pass

    def retablir(self):
        with self._verrou:
            self._coupe, self._pannes = False, []
        self._ecouter()

    def perdre_reponse(self, motif, fois=1):
        self._panne("perdre", motif, fois, None)

    def repondre(self, code, motif, fois=1, entetes=None, corps=None):
        self._panne("repondre", motif, fois, code, entetes=entetes, corps=corps)

    def retenir(self, motif, fois=50):
        """Garde ces lectures en attente jusqu'à `retablir` (écran qui charge)."""
        self._panne("retenir", motif, fois, None)

    def garder(self, motif, fois=1):
        """Le serveur traite la requête tout de suite ; sa réponse attend
        `liberer`. C'est la réponse d'une école qui arrive quand une autre est
        ouverte."""
        self._panne("garder", motif, fois, None)

    def gardees(self):
        """Combien de réponses attendent en ce moment."""
        with self._verrou:
            return sum(p.get("en_attente", 0) for p in self._pannes)

    def liberer(self):
        with self._verrou:
            self._pannes = [p for p in self._pannes if p["sorte"] != "garder"]

    def rang(self):
        """À noter avant un geste, pour ne relire que ce qui le suit."""
        with self._verrou:
            return len(self.vus)

    def passages(self, motif="", depuis=0):
        """[(méthode, chemin, issue, compte, école du jeton, X-School-Id)] des
        requêtes notées depuis ce rang."""
        with self._verrou:
            return [(v[0], v[1], v[3], *q) for v, q in list(zip(self.vus, self.porteurs))[depuis:]
                    if re.search(motif, f"{v[0]} {v[1]}")]

    def appels(self, motif, depuis=0):
        """[(méthode, chemin, corps, issue)] dont le chemin contient le motif ;
        l'issue est le code rendu à l'app, « coupé » ou « perdu <code> »."""
        with self._verrou:
            return [v for v in self.vus if re.search(motif, f"{v[0]} {v[1]}")][depuis:]

    def _panne(self, sorte, motif, fois, code, **suite):
        with self._verrou:
            self._pannes.append({"sorte": sorte, "motif": motif, "reste": fois, "code": code, **suite})

    def _prochaine(self, chemin):
        with self._verrou:
            if self._coupe:
                return {"sorte": "couper"}
            for p in self._pannes:
                if p["reste"] > 0 and re.search(p["motif"], chemin):
                    p["reste"] -= 1
                    return p
        return None

    def _noter(self, main, corps, issue):
        with self._verrou:
            self.vus.append((main.command, main.path, corps, issue))
            self.porteurs.append((*porteur(main.headers), main.headers.get("X-School-Id")))

    # ── Passage ──
    def _traiter(self, main):
        corps = main.rfile.read(int(main.headers.get("Content-Length") or 0))
        panne = self._prochaine(f"{main.command} {main.path}")
        sorte = panne and panne["sorte"]
        if sorte == "couper":
            self._noter(main, corps, "coupé")
            return self._raccrocher(main)
        fin = time.time() + 60
        while sorte == "retenir" and panne in self._pannes and time.time() < fin:
            time.sleep(0.2)
        if sorte == "repondre":
            self._noter(main, corps, panne["code"])
            if panne.get("corps") is not None or panne.get("entetes"):
                return self._rendre(main, panne["code"],
                                    [("Content-Type", "application/json"), *(panne.get("entetes") or {}).items()],
                                    json.dumps(panne.get("corps") or {}).encode())
            texte = json.dumps({"status": panne["code"], "message": "Panne du relais TNRA",
                                **({"incidentId": "ETL-500-TR22"} if panne["code"] >= 500 else {})}).encode()
            return self._rendre(main, panne["code"], [("Content-Type", "application/json")], texte)
        try:
            lien = http.client.HTTPConnection("127.0.0.1", self.port_serveur, timeout=90)
            entetes = {k: v for k, v in main.headers.items() if k.lower() not in A_NE_PAS_RELAYER}
            lien.request(main.command, main.path, body=corps or None, headers=entetes)
            r = lien.getresponse()
            reponse = r.read()
            lien.close()
        except OSError:
            self._noter(main, corps, "serveur muet")
            return self._raccrocher(main)
        if sorte == "perdre":
            self._noter(main, corps, f"perdu {r.status}")
            return self._raccrocher(main)
        self._noter(main, corps, r.status)
        if sorte == "garder":
            with self._verrou:
                panne["en_attente"] = panne.get("en_attente", 0) + 1
            fin = time.time() + 60
            while panne in self._pannes and time.time() < fin:
                time.sleep(0.05)
        if reponse[:5] == b"%PDF-":
            with self._verrou:
                self.pdf.append((main.path, reponse, r.getheader("Content-Disposition") or ""))
        self._rendre(main, r.status,
                     [(k, v) for k, v in r.getheaders() if k.lower() not in A_NE_PAS_RELAYER], reponse)

    @staticmethod
    def _rendre(main, code, entetes, corps):
        main.send_response_only(code)
        for k, v in entetes:
            main.send_header(k, v)
        main.send_header("Content-Length", str(len(corps)))
        main.end_headers()
        if main.command != "HEAD":
            main.wfile.write(corps)

    @staticmethod
    def _raccrocher(main):
        """Ferme sans un mot, comme un réseau qui tombe."""
        main.close_connection = True
        try:
            main.connection.shutdown(2)
        except OSError:
            pass
