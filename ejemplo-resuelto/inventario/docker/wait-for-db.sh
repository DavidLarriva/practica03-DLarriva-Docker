#!/bin/sh
# Espera a que PostgreSQL acepte conexiones y luego ejecuta el comando recibido.
until pg_isready -h localhost -p 5432 -q; do
    echo ">> Esperando a PostgreSQL..."
    sleep 1
done
exec "$@"
