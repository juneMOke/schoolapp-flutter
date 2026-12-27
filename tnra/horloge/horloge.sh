#!/usr/bin/env bash
# Le TNRA à une date simulée : PostgreSQL à part, et base de référence remplie jour par jour.
#   ./tnra/horloge/horloge.sh postgres       démarre le PostgreSQL à l'heure réglable
#   ./tnra/horloge/horloge.sh jeu tresorerie refait la base de référence avec tnra/jeux/tresorerie.py
#   ./tnra/horloge/horloge.sh arreter        arrête ce PostgreSQL (ses bases restent)
# Avec TNRA_DATE et TNRA_CONFIG (voir le README). Ensuite : ./tnra/tnra.sh --module=…
set -euo pipefail
. "$(dirname "$0")/../commun.sh"
lire_config
[ -n "${TNRA_DATE:-}" ] || stop "TNRA_DATE manque (« 2026-10-22 14:00 »)."
[ "$TNRA_PG_CONTENEUR" != "${TNRA_PG_SOURCE:?}" ] || stop "Il faut un PostgreSQL à part : TNRA_PG_CONTENEUR."
mkdir -p "$TNRA_DONNEES" "$TNRA_CACHE"
regler_horloge
env_serveur() { grep "^$1=" "$TNRA_BACK_ENV" | cut -d= -f2-; }

demarrer_postgres() {
  if ! docker start "$TNRA_PG_CONTENEUR" >/dev/null 2>&1; then
    docker build -q -t eteelo-tnra-pg-horloge "$TNRA_DEPOT/tnra/horloge" >/dev/null
    POSTGRES_PASSWORD=$(env_serveur POSTGRES_PASSWORD) docker run -d --name "$TNRA_PG_CONTENEUR" \
      -p "127.0.0.1:$TNRA_PG_PORT:5432" --shm-size=256m -e POSTGRES_PASSWORD -e POSTGRES_USER="$TNRA_PG_USER" \
      -v "$TNRA_HORLOGE:/horloge:ro" -v "$TNRA_PG_CONTENEUR:/var/lib/postgresql/data" \
      -e LD_PRELOAD=/usr/local/lib/horloge.so -e TNRA_DECALAGE_FICHIER=/horloge/decalage eteelo-tnra-pg-horloge >/dev/null
  fi
  local i
  for i in $(seq 60); do
    docker exec "$TNRA_PG_CONTENEUR" psql -h 127.0.0.1 -U "$TNRA_PG_USER" -d postgres -Atc 'select 1' >/dev/null 2>&1 && return
    sleep 1
  done
  stop "PostgreSQL ne répond pas (docker logs $TNRA_PG_CONTENEUR)."
}

case ${1:-} in
  postgres) demarrer_postgres; dire "PostgreSQL à l'heure du $(sql 'select now()')" ;;
  arreter) docker stop "$TNRA_PG_CONTENEUR" >/dev/null ;;
  jeu)
    JEU=$TNRA_DEPOT/tnra/jeux/${2:?quel jeu ?}.py
    [ -f "$TNRA_DONNEES/serveur.jar" ] || stop "Lancer d'abord : ./tnra/preparer.sh serveur"
    exiger_memoire 4000
    demarrer_postgres
    dire "1/3 Base de départ : copie de $TNRA_BASE_SOURCE (seulement lue)"
    sql "DROP DATABASE IF EXISTS $BASE_JEU WITH (FORCE)"; sql "CREATE DATABASE $BASE_JEU"
    docker exec "$TNRA_PG_SOURCE" pg_dump -U "$TNRA_PG_USER" "$TNRA_BASE_SOURCE" \
      | docker exec -i "$TNRA_PG_CONTENEUR" psql -v ON_ERROR_STOP=1 -q -U "$TNRA_PG_USER" -d "$BASE_JEU" >/dev/null
    dire "2/3 Jeu $2"
    export TNRA_BASE_JEU=$BASE_JEU TNRA_PORT_SERVEUR=${TNRA_PORT_SERVEUR:-8090}
    ! ss -ltnH "sport = :$TNRA_PORT_SERVEUR" | grep -q . || stop "Le port $TNRA_PORT_SERVEUR est déjà pris."
    (
      while IFS= read -r l; do k=${l%%=*}; [[ $l == *=* && $k =~ ^[A-Z_]+$ ]] && export "$k=${l#*=}"; done < "$TNRA_BACK_ENV"
      export POSTGRES_DB=$BASE_JEU POSTGRES_PORT=$TNRA_PG_PORT DB_URL="jdbc:postgresql://localhost:$TNRA_PG_PORT/$BASE_JEU"
      export WHATSAPP_PROVIDER=noop TWILIO_ACCOUNT_SID= TWILIO_AUTH_TOKEN= TWILIO_FROM_NUMBER=
      export PARENT_PUSH_VAPID_PUBLIC_KEY= PARENT_PUSH_VAPID_PRIVATE_KEY= ANNOUNCEMENTS_SCHEDULER_ENABLED=false
      export SPRING_PROFILES_ACTIVE=dev SPRING_FLYWAY_OUT_OF_ORDER=true SERVER_PORT=$TNRA_PORT_SERVEUR
      # Le jeu traverse des semaines : une connexion doit tenir d'un bout à l'autre.
      export JWT_ACCESS_TOKEN_EXPIRATION_MS=31536000000
      sous_horloge java -Xmx1200m -XX:TieredStopAtLevel=1 -Duser.timezone=UTC -jar "$TNRA_DONNEES/serveur.jar"
    ) > "$TNRA_CACHE/serveur.log" 2>&1 &
    PID=$!; trap 'kill $PID 2>/dev/null || true; wait 2>/dev/null || true' EXIT
    for _ in $(seq 600); do
      curl -sf -m 3 "localhost:$TNRA_PORT_SERVEUR/actuator/health" >/dev/null && break
      kill -0 $PID 2>/dev/null || { tail -15 "$TNRA_CACHE/serveur.log"; stop "Le serveur s'est arrêté."; }
      sleep 1
    done
    PYTHONDONTWRITEBYTECODE=1 python3 "$JEU"
    kill $PID; wait $PID 2>/dev/null || true
    dire "3/3 La base du jeu devient la référence"
    sql "DROP DATABASE IF EXISTS $BASE_REF WITH (FORCE)"; sql "CREATE DATABASE $BASE_REF TEMPLATE $BASE_JEU" ;;
  *) sed -n 2,7p "$0"; exit 1 ;;
esac
