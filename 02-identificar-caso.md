# 02 · Identificar el caso (lo primero que haces en el examen)

## Paso 1: ¿qué pide el enunciado?
| Si el enunciado dice... | Es el caso | Usa |
|---|---|---|
| "qué imprime cada comando", `docker run/ps/stop/rm` | Comandos | [01-pregunta-comandos.md](01-pregunta-comandos.md) |
| "**una sola imagen** / imagen **única** que ejecute simultáneamente web + app + BD" | Imagen única | [plantillas/imagen-unica/](plantillas/imagen-unica/Dockerfile) |
| "varios contenedores", "**docker compose**", "un servicio por contenedor", "orqueste" | Compose | [plantillas/compose/](plantillas/compose/docker-compose.yml) |
| "página estática", "sirva un HTML con Nginx" | Web estática | [plantillas/web-estatica/](plantillas/web-estatica/Dockerfile) |
| "publique en Docker Hub" | Push | [04-build-y-push.md](04-build-y-push.md) |
| "demuestre que funciona", "capturas", "persisten" | Pruebas | [05-pruebas-y-capturas.md](05-pruebas-y-capturas.md) |
| "justifique", "por qué eligió", preguntas escritas | Teoría | [06-justificaciones-y-preguntas.md](06-justificaciones-y-preguntas.md) |

## Paso 2: revisa el código que te dan (5 min) y anota esto
| Abre | Busca | Anota |
|---|---|---|
| `src/main/resources/application.properties` (o `.yml`) | `server.port=` | Puerto de la app: ____ (en el examen era **5000**) |
| `application.properties` | `spring.datasource.url=` | BD actual: H2 / MySQL / Postgres / ninguna |
| `pom.xml` | `<java.version>` | Java: ____ (17 / 21) |
| `pom.xml` | dependencias `h2`, `postgresql`, `mysql` | Driver presente: ____ |
| ¿Existe `pom.xml` o `build.gradle`? | | Maven / Gradle |
| Controladores (`@GetMapping`, `@RequestMapping`) | rutas | Salud: `/health` · CRUD: `/api/...` |

## Paso 3: según lo que anotaste
| Encontraste | Haz |
|---|---|
| BD en **H2** | Cámbiala a PostgreSQL → [03-adaptar-plantilla.md](03-adaptar-plantilla.md#a-cambiar-la-app-a-postgresql) |
| Ya usa **PostgreSQL** | Solo revisa que url/usuario/contraseña coincidan con el `ENV` del Dockerfile |
| Usa **MySQL** | Puedes cambiarla a PostgreSQL (lo más fácil, la plantilla ya está probada) y justificarlo |
| Puerto ≠ 5000 | Cambia el puerto en `nginx.conf` (y `EXPOSE` en compose) |
| Java 21 | `maven:3.9-eclipse-temurin-21` y `openjdk21-jre-headless` (o `eclipse-temurin:21-jre`) |
| **Gradle** | Etapa 1: `FROM gradle:8-jdk17 AS build` · `COPY . .` · `RUN gradle bootJar --no-daemon` · jar en `build/libs/*.jar` |
| Ruta de salud distinta | Cámbiala en el `HEALTHCHECK` y en tus pruebas |
