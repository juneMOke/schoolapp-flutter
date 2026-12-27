# PostgreSQL du TNRA dont l'heure se règle (voir horloge.sh) : l'image officielle et horloge.c.
FROM postgres:16-alpine AS fabrique
RUN apk add --no-cache gcc musl-dev
COPY horloge.c /
RUN gcc -shared -fPIC -O2 -o /horloge.so /horloge.c
FROM postgres:16-alpine
COPY --from=fabrique /horloge.so /usr/local/lib/horloge.so
