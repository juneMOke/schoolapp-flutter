#!/usr/bin/env bash
# Prépare le poste : la base de référence et le serveur du TNRA. À relancer
# quand le serveur ou les données de départ doivent changer.
#   ./tnra/preparer.sh            tout
#   ./tnra/preparer.sh serveur    seulement recompiler le serveur
#   ./tnra/preparer.sh base       seulement refaire la base de référence
set -euo pipefail
. "$(dirname "$0")/commun.sh"
QUOI=${1:-tout}

if [ ! -f "$TNRA_CONFIG" ]; then
  mkdir -p "$(dirname "$TNRA_CONFIG")"
  (umask 077; cat > "$TNRA_CONFIG" <<'C'
# Réglages du TNRA sur ce poste. Ne pas copier dans le dépôt.
TNRA_BACK=$HOME/my_project/eteelo-backend
TNRA_BACK_REF=HEAD
TNRA_BACK_ENV=$HOME/my_project/eteelo-backend/.env
TNRA_PG_CONTENEUR=schoolapp-postgres
TNRA_PG_USER=
TNRA_BASE_SOURCE=
# L'école en étapes, et l'école qui mélange trimestres et semestres.
TNRA_ETAPES_EMAIL=
TNRA_MIXTE_EMAIL=
# Un autre compte : TNRA_<NOM>_EMAIL, et TNRA_<NOM>_MOT_DE_PASSE si le sien
# n'est pas le mot de passe commun.
TNRA_MOT_DE_PASSE=
C
  )
  stop "J'ai créé $TNRA_CONFIG : le compléter, puis relancer."
fi
lire_config
mkdir -p "$TNRA_DONNEES" "$TNRA_CACHE"

if [ "$QUOI" = tout ] || [ "$QUOI" = serveur ]; then
  exiger_memoire 3000
  dire "Serveur : compilation d'une copie de $(git -C "$TNRA_BACK" log --oneline -1 "$TNRA_BACK_REF")"
  rm -rf "$TNRA_CACHE/serveur"; mkdir -p "$TNRA_CACHE/serveur"
  git -C "$TNRA_BACK" archive "$TNRA_BACK_REF" | tar -x -C "$TNRA_CACHE/serveur"
  (cd "$TNRA_CACHE/serveur" && MAVEN_OPTS=-Xmx1200m ./mvnw -q -DskipTests package)
  cp "$(find "$TNRA_CACHE/serveur/target" -maxdepth 1 -name '*.jar' ! -name '*sources*' | head -1)" "$TNRA_DONNEES/serveur.jar"
  git -C "$TNRA_BACK" log --oneline -1 "$TNRA_BACK_REF" > "$TNRA_DONNEES/serveur.txt"
  rm -rf "$TNRA_CACHE/serveur"
fi

if [ "$QUOI" = tout ] || [ "$QUOI" = base ]; then
  dire "Base de référence : copie de $TNRA_BASE_SOURCE (seulement lue)"
  # Une source disparue ne laisserait qu'une copie vide : le tube cache l'échec.
  [ "$(sql "SELECT count(*) FROM pg_database WHERE datname = '$TNRA_BASE_SOURCE'")" = 1 ] \
    || stop "La base source « $TNRA_BASE_SOURCE » n'existe pas (TNRA_BASE_SOURCE, $TNRA_CONFIG)."
  sql "DROP DATABASE IF EXISTS $BASE_REF WITH (FORCE)"
  sql "CREATE DATABASE $BASE_REF"
  docker exec "$TNRA_PG_CONTENEUR" sh -c \
    "pg_dump -U '$TNRA_PG_USER' '$TNRA_BASE_SOURCE' | psql -v ON_ERROR_STOP=1 -q -U '$TNRA_PG_USER' -d $BASE_REF" > /dev/null
  [ -n "$(sql "SELECT to_regclass('app_user')" "$BASE_REF")" ] || stop "La copie de $TNRA_BASE_SOURCE a échoué : base vide."
fi
dire "Prêt. Lancer : ./tnra/tnra.sh"
