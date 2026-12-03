# =====================================================================
# PLANTILLA: UNA sola imagen con Nginx + Spring Boot + PostgreSQL
# Busca "CAMBIAR" y ajusta segun el codigo que te entreguen.
# =====================================================================

# ---------- ETAPA 1: compilar el .jar (no llega a la imagen final) ----------
# CAMBIAR: la version de Java debe coincidir con <java.version> del pom.xml (17, 21...)
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build

# Primero el pom.xml + dependencias -> capa cacheada (pregunta del examen)
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
# Despues el codigo (cambia seguido)
COPY src ./src
RUN mvn -B -q package -DskipTests

# ---------- ETAPA 2: imagen final (solo lo necesario para ejecutar) ----------
FROM alpine:3.20

# CAMBIAR: openjdk17-jre-headless -> openjdk21-jre-headless si la app usa Java 21
RUN apk add --no-cache \
        openjdk17-jre-headless \
        nginx \
        postgresql16 \
        postgresql16-client \
        supervisor \
        su-exec \
        curl

# CAMBIAR: deben coincidir con application.properties
ENV DB_NAME=inventario \
    DB_USER=inventario \
    DB_PASSWORD=inventario123 \
    PGDATA=/var/lib/postgresql/data

COPY docker/nginx.conf       /etc/nginx/http.d/default.conf
COPY docker/supervisord.conf /etc/supervisord.conf
COPY docker/entrypoint.sh    /usr/local/bin/entrypoint.sh
COPY docker/wait-for-db.sh   /usr/local/bin/wait-for-db.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/wait-for-db.sh

# *.jar funciona con cualquier nombre de jar (inventario-0.0.1-SNAPSHOT.jar, app.jar...)
COPY --from=build /build/target/*.jar /app/app.jar

VOLUME ["/var/lib/postgresql/data"]
EXPOSE 80

# CAMBIAR: la ruta de salud de la app (/health, /actuator/health...)
HEALTHCHECK --interval=10s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -fs http://localhost/health || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
