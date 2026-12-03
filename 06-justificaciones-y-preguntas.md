# 06 · Justificaciones y preguntas escritas (la MITAD de la nota)

> Copia, adapta a lo que hiciste y escríbelo con tus palabras.

## Justificaciones técnicas: caso IMAGEN ÚNICA

**Imagen base: `alpine:3.20` (final) + `maven:3.9-eclipse-temurin-17` (compilación).**
Alpine pesa ~8 MB y su gestor `apk` trae, en repositorios oficiales, todo lo que necesito: el JRE 17, Nginx, PostgreSQL 16 y Supervisor. Así instalo los tres servicios en una sola capa y con versiones coherentes. Partir de `nginx`, `postgres` o `eclipse-temurin` daría solo uno de los tres servicios, y Ubuntu/Debian haría la imagen varios cientos de MB más pesada. Instalo el **JRE** y no el JDK porque para ejecutar no hace falta el compilador.

**Estrategia de build: multi-etapa.**
La primera etapa usa la imagen oficial de Maven para compilar el `.jar`; la etapa final solo copia ese `.jar` (`COPY --from=build`). La imagen publicada no contiene Maven, el JDK, la caché de dependencias ni el código fuente: es más pequeña, más segura (menos superficie de ataque y el código no queda expuesto) y reproducible, porque quien construye no necesita Maven ni Java. Con una sola etapa, todo eso viajaría en la imagen.

**Gestor de procesos: supervisord.**
Un contenedor tiene un solo proceso principal (PID 1): si termina, el contenedor se detiene. Como la imagen debe ejecutar tres servicios, supervisord es el PID 1 y los arranca en orden (`priority`: PostgreSQL → app → Nginx), los reinicia si fallan (`autorestart`) y manda sus logs a stdout para que `docker logs` funcione. Un script con `&` no reinicia procesos caídos, y el contenedor seguiría "Up" aunque la app estuviera muerta.

**Motor de base de datos: PostgreSQL 16.**
Es una base de datos cliente-servidor real, transaccional (ACID), con soporte oficial en Spring Data JPA, y la misma que se usaría en producción. H2 o SQLite son embebidas: viven dentro del proceso Java, no serían un tercer servicio y no sirven para varias instancias. Implicaciones: hay que inicializarla la primera vez (`initdb` + usuario + base, en `entrypoint.sh`), esperar a que acepte conexiones antes de arrancar Spring (`wait-for-db.sh` con `pg_isready`) y usa más RAM que una base embebida.

**Persistencia.**
Los datos de PostgreSQL están en `/var/lib/postgresql/data`, declarada con `VOLUME` y montada con un **volumen con nombre** (`-v inventario_data:/var/lib/postgresql/data`). El volumen vive fuera del ciclo de vida del contenedor: sobrevive a `stop/start` e incluso a `docker rm` y a crear un contenedor nuevo. `entrypoint.sh` detecta si ya existe `PG_VERSION` y, en ese caso, no reinicializa. Sin volumen, los datos quedarían en la capa escribible del contenedor y se perderían al borrarlo.

**Puertos.**
Solo se publica el 80 (Nginx). Spring (5000) y PostgreSQL (5432) escuchan solo dentro del contenedor, así que Nginx es el único punto de entrada y la BD no queda expuesta.

## Justificaciones: caso COMPOSE (si te lo piden)
- **Un servicio por contenedor:** cada uno escala, se actualiza y falla por separado. Es la práctica recomendada.
- **Imágenes oficiales** `postgres:16-alpine` y `nginx:alpine` para la BD y el proxy: mantenidas, livianas y probadas. Solo construyo la imagen de la app.
- **`depends_on` con `condition: service_healthy`:** la app espera a que la BD responda (`pg_isready`), no solo a que el contenedor exista.
- **Red interna de compose:** los servicios se llaman por su nombre (`db`, `app`). Solo Nginx publica un puerto.
- **Volumen con nombre `pgdata`:** los datos persisten a `docker compose down` (sin `-v`).

## Pregunta: ¿qué ventaja da el orden de los COPY? ¿Y en orden inverso?
Primero copio `pom.xml` y descargo las dependencias (`mvn dependency:go-offline`), y después copio `src/` y compilo. Docker guarda cada instrucción como una capa en caché y solo rehace desde la primera que cambió: si modifico el código, la capa de dependencias se reutiliza (CACHED) y el build pasa de ~40 s a ~3 s. En **orden inverso** (copiar todo y después las dependencias), cualquier cambio en el código invalida la caché desde ese `COPY`, y Maven vuelve a descargar todas las dependencias en cada build: más lento y con más consumo de red.

## Pregunta: ¿qué información poner en Docker Hub?
En el README/Overview del repositorio:
- qué hace la imagen (API de inventario + Nginx + PostgreSQL);
- el **comando para ejecutarla**: `docker run -d -p 8080:80 -v inventario_data:/var/lib/postgresql/data USUARIO/inventario:1.0`;
- el **puerto** expuesto (80);
- los **endpoints** (`GET /health`, CRUD en `/api/productos`) con un JSON de ejemplo;
- las **variables de entorno** configurables (`DB_USER`, `DB_PASSWORD`, `DB_NAME`) con sus valores por defecto;
- el **volumen** que hay que montar para persistir los datos;
- los **tags** disponibles (`1.0`, `latest`), las **arquitecturas** (amd64/arm64) y los requisitos (RAM) y cómo ver el estado (`docker logs`, healthcheck).

## Pregunta: Spring tarda 15 s y Nginx 1 s, ¿qué problema hay y cómo se resuelve?
**Problema:** Nginx acepta peticiones en 1 s, pero Spring no escucha en el 5000 hasta los 15 s. Durante ese tiempo los clientes reciben **502 Bad Gateway**, y si alguien solo comprueba que el contenedor está "Up", lo da por listo cuando no lo está. Lo mismo pasa entre Spring y PostgreSQL: si Spring arranca antes que la BD, falla con `Connection refused`.

**Soluciones (aplicadas):**
1. **`HEALTHCHECK`** en el Dockerfile (`curl -f http://localhost/health`, `--start-period=40s`): Docker marca el contenedor como `healthy` solo cuando toda la cadena Nginx → Spring → BD responde, y un orquestador puede esperar a ese estado.
2. **Nginx:** `error_page 502 504` → devuelve **503 con `Retry-After`** ("iniciando") en lugar de un 502 confuso.
3. **Orden:** `priority` de supervisord + `wait-for-db.sh` (`pg_isready`), para que Spring no arranque antes que PostgreSQL.

Otras válidas: arrancar Nginx solo cuando `/health` responda, o `proxy_next_upstream` con reintentos.

## Conclusión: ¿qué cambiarías en producción con múltiples instancias?
- **Separar los servicios:** un contenedor por servicio (compose o Kubernetes). La imagen única con varias réplicas crearía **una BD distinta por réplica** y los datos quedarían inconsistentes.
- **BD fuera y compartida:** PostgreSQL gestionado (RDS, Cloud SQL) o un StatefulSet con backups. La app, **sin estado**.
- **Balanceador de carga** delante de N réplicas de la app.
- **Secretos fuera de la imagen:** `ENV DB_PASSWORD` queda grabado en la imagen (Docker avisa con `SecretsUsedInArgOrEnv`). Usar Docker/K8s secrets o variables inyectadas al desplegar.
- **Usuario no root**, health checks de readiness/liveness y límites de CPU y RAM.
- **Imagen multi-arquitectura** (`buildx`), tags por versión y escaneo de vulnerabilidades.
- **Logs y métricas centralizados** (ELK, Prometheus o Grafana).
