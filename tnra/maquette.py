"""Compare une capture de l'application à sa maquette, sans s'arrêter aux
données : chaque texte affiché est cherché dans la maquette par son image.

    python3 tnra/maquette.py <dossier> <capture> <maquette> <textes> [dy]

`textes` : la sortie de l'ordre « texts » du pilote. Sort un résumé, et deux
images : les deux écrans superposés, et les écarts de place.
Demande numpy et opencv (hors des dépendances du TNRA)."""
import re
import sys
from pathlib import Path

import cv2
import numpy as np

PROCHE, SUR = 60, 0.72  # rayon de recherche, corrélation tenue pour sûre


def textes(fichier):
    for l in Path(fichier).read_text().splitlines():
        m = re.match(r"(-?\d+),(-?\d+) (\d+)x(\d+) \| (.*)", l)
        if m:
            yield (*map(int, m.groups()[:4]), m[5])


def encre(img):
    """Le tracé seul : ni la couleur du fond, ni le lissage de la police."""
    g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY).astype(np.float32)
    return g - cv2.GaussianBlur(g, (0, 0), 9)


def compare(dossier, nom, capture, maquette, fichier_textes, haut=68, gauche=0):
    a, m = cv2.imread(str(capture)), cv2.imread(str(maquette))
    # Le menu et la barre du haut ne sont pas ceux de la maquette.
    gauche = gauche or (0 if a.shape[1] < 800 else 280 if a.shape[1] > 1300 else 84)
    ea, em = encre(a), encre(m)
    h, w = min(a.shape[0], m.shape[0]), min(a.shape[1], m.shape[1])
    vus, carte = [], cv2.addWeighted(m[:h, :w], 0.45, np.full((h, w, 3), 255, np.uint8), 0.55, 0)
    for x, y, tw, th, t in textes(fichier_textes):
        if x < gauche or y < haut or y + th > h or x + tw > w or tw < 6 or th < 6 or not t.strip():
            continue
        motif = ea[y:y + th, x:x + tw]
        if motif.std() < 3:
            continue
        x0, y0 = max(0, x - PROCHE), max(0, y - PROCHE)
        zone = em[y0:min(em.shape[0], y + th + PROCHE), x0:min(em.shape[1], x + tw + PROCHE)]
        if zone.shape[0] < th or zone.shape[1] < tw:
            continue
        r = cv2.matchTemplate(zone, motif, cv2.TM_CCOEFF_NORMED)
        _, score, _, (px, py) = cv2.minMaxLoc(r)
        dx, dy = x0 + px - x, y0 + py - y
        ca, cm = (np.median(i[max(0, yy - 1):yy + th + 1, max(0, xx - 1):xx + tw + 1].reshape(-1, 3), 0)
                  for i, xx, yy in ((a, x, y), (m, x + dx, y + dy)))
        ecart_fond = int(np.abs(ca - cm).max())
        vus.append((t.strip(), x, y, tw, th, dx, dy, score, ecart_fond))
        c = (150, 150, 150) if score < SUR else (60, 160, 60) if max(abs(dx), abs(dy)) <= 2 else (30, 30, 220)
        cv2.rectangle(carte, (x, y), (x + tw, y + th), c, 1)
        if score >= SUR and max(abs(dx), abs(dy)) > 2:
            cv2.arrowedLine(carte, (x + tw // 2, y + th // 2), (x + tw // 2 + dx, y + th // 2 + dy), c, 2)
    d = np.abs(a[:h, :w].astype(int) - m[:h, :w]).max(2)
    part = float((d[haut:, gauche:] > 32).mean())
    cv2.imwrite(f"{dossier}/{nom}.places.png", carte)
    cote = np.full((max(a.shape[0], m.shape[0]), a.shape[1] + m.shape[1] + 8, 3), 255, np.uint8)
    cote[:, a.shape[1]:a.shape[1] + 8] = (255, 0, 255)
    cote[:a.shape[0], :a.shape[1]] = a
    cote[:m.shape[0], a.shape[1] + 8:] = m
    cv2.imwrite(f"{dossier}/{nom}.cote.png", cote)
    return vus, part, a.shape, m.shape


def resume(nom, vus, part, sa, sm):
    surs = [v for v in vus if v[7] >= SUR]
    loin = [v for v in surs if max(abs(v[5]), abs(v[6])) > 2]
    print(f"\n### {nom} : app {sa[1]}x{sa[0]}, maquette {sm[1]}x{sm[0]} · pixels différents {part:.1%} · "
          f"{len(surs)}/{len(vus)} textes retrouvés, {len(surs) - len(loin)} en place (±2 px)")
    for t, x, y, tw, th, dx, dy, s, f in loin:
        print(f"  décalé {dx:+},{dy:+} à {x},{y} : {t[:60]}")
    for t, x, y, tw, th, dx, dy, s, f in surs:
        if f > 14:
            print(f"  fond ±{f} à {x},{y} : {t[:60]}")
    print("  non retrouvés :", " | ".join(v[0][:32] for v in vus if v[7] < SUR)[:900])


if __name__ == "__main__":
    d, c, m, t = sys.argv[1:5]
    resume(Path(c).stem, *compare(d, Path(c).stem, c, m, t))
