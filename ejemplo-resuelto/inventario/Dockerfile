# =====================================================================
# ETAPA 1: compilar la app con Maven (esta etapa NO llega a la imagen final)
# =====================================================================
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build

# 1) Primero solo el pom.xml y bajar dependencias -> capa cacheada.
#    Si solo cambia el codigo, Docker reutiliza esta capa y no baja todo de nuevo.
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

# 2) Despues el codigo fuente (cambia seguido)
COPY src ./src
RUN mvn -B -q package -DskipTests

# =====================================================================
# ETAPA 2: imagen final (solo lo necesario para EJECUTAR)
# =====================================================================
FROM alpine:3.20

# JRE (no JDK), Nginx, PostgreSQL y Supervisor en una sola capa
RUN apk add --no-cache \
        openjdk17-jre-headless \
        nginx \
        postgresql16 \
        postgresql16-client \
        supervisor \
        su-exec \
        curl

# Variables de entorno: credenciales de la BD (se pueden sobreescribir con -e)
ENV DB_NAME=inventario \
    DB_USER=inventario \
    DB_PASSWORD=inventario123 \
    PGDATA=/var/lib/postgresql/data

# Archivos de configuracion
COPY docker/nginx.conf       /etc/nginx/http.d/default.conf
COPY docker/supervisord.conf /etc/supervisord.conf
COPY docker/entrypoint.sh    /usr/local/bin/entrypoint.sh
COPY docker/wait-for-db.sh   /usr/local/bin/wait-for-db.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/wait-for-db.sh

# El .jar compilado en la etapa 1
COPY --from=build /build/target/*.jar /app/app.jar

# Los datos de PostgreSQL viven en un volumen -> sobreviven al contenedor
VOLUME ["/var/lib/postgresql/data"]

# Solo Nginx (80) es el punto de entrada. 5000 y 5432 quedan internos.
EXPOSE 80

# Docker marca el contenedor "healthy" cuando la cadena completa responde
HEALTHCHECK --interval=10s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -fs http://localhost/health || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
