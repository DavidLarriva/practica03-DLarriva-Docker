#!/bin/sh
# Se ejecuta cada vez que arranca el contenedor.
# 1) Si el volumen de datos esta vacio, inicializa PostgreSQL y crea la BD.
# 2) Arranca supervisord, que levanta postgres, la app y nginx.
set -e

mkdir -p "$PGDATA" /run/postgresql
chown -R postgres:postgres "$PGDATA" /run/postgresql
chmod 700 "$PGDATA"

if [ ! -s "$PGDATA/PG_VERSION" ]; then
    echo ">> Primera ejecucion: inicializando PostgreSQL en $PGDATA"
    su-exec postgres initdb -D "$PGDATA" --auth-local=trust --auth-host=scram-sha-256 >/dev/null

    # Arranque temporal solo por socket local para crear usuario y base
    su-exec postgres pg_ctl -D "$PGDATA" -o "-c listen_addresses=''" -w start >/dev/null
    su-exec postgres psql -v ON_ERROR_STOP=1 -q <<SQL
CREATE USER ${DB_USER} WITH PASSWORD '${DB_PASSWORD}';
CREATE DATABASE ${DB_NAME} OWNER ${DB_USER};
SQL
    su-exec postgres pg_ctl -D "$PGDATA" -m fast -w stop >/dev/null
    echo ">> PostgreSQL inicializado"
else
    echo ">> Datos existentes encontrados en $PGDATA (no se reinicializa)"
fi

# exec: supervisord reemplaza a este script y queda como PID 1
exec /usr/bin/supervisord -c /etc/supervisord.conf
