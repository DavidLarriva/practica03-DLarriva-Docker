# Práctica 03 · Docker · D. Larriva

Apuntes y plantillas **probadas** para resolver el examen de Docker:
- comandos (`run`, `ps`, `stop`, `rm`);
- contenerizar una app **Spring Boot + Nginx + PostgreSQL**, en **una sola imagen** o con **docker compose**;
- publicar en Docker Hub y probar.

## Contenido
| Archivo / carpeta | Para qué |
|---|---|
| [01-pregunta-comandos.md](01-pregunta-comandos.md) | Pregunta de "qué imprime cada comando" + respuesta modelo |
| [02-identificar-caso.md](02-identificar-caso.md) | **Lo primero:** qué pide el enunciado y qué revisar en el código del Ing |
| [03-adaptar-plantilla.md](03-adaptar-plantilla.md) | Pasar la app a PostgreSQL + copiar y ajustar la plantilla |
| [04-build-y-push.md](04-build-y-push.md) | Construir, etiquetar y subir a Docker Hub |
| [05-pruebas-y-capturas.md](05-pruebas-y-capturas.md) | Pruebas funcionales con los comandos de cada captura |
| [06-justificaciones-y-preguntas.md](06-justificaciones-y-preguntas.md) | Párrafos de justificación + preguntas escritas + conclusión |
| [07-errores-comunes.md](07-errores-comunes.md) | Si algo falla: síntoma → causa → solución |
| [08-referencia-dockerfile.md](08-referencia-dockerfile.md) | Instrucciones del Dockerfile, capas, multi-etapa, volúmenes |
| [plantillas/imagen-unica/](plantillas/imagen-unica/Dockerfile) | Plantilla: Nginx + Spring + PostgreSQL en **una** imagen (supervisord) |
| [plantillas/compose/](plantillas/compose/docker-compose.yml) | Plantilla: los mismos 3 servicios en **contenedores separados** |
| [plantillas/web-estatica/](plantillas/web-estatica/Dockerfile) | Plantilla: HTML estático con Nginx |
| [ejemplo-resuelto/inventario/](ejemplo-resuelto/inventario/Dockerfile) | App de inventario **ya resuelta y probada** (imagen única) |

---

# Cómo usar este repo en el examen

### Bloque A · Leer el enunciado e identificar el caso (2 min)
Abre [02-identificar-caso.md](02-identificar-caso.md), paso 1:
- **Comandos** (`run/ps/stop/rm`) → Bloque B.
- **"Una sola imagen" con web + app + BD** → plantilla `imagen-unica` → Bloques C a G.
- **"Docker compose" / varios contenedores** → plantilla `compose` → Bloques C a G.
- **Solo un HTML** → plantilla `web-estatica`.

### Bloque B · Pregunta de comandos (10 min)
Abre [01-pregunta-comandos.md](01-pregunta-comandos.md):
1. Recorre **cada comando**: qué imprime y por qué (usa la tabla "Situación → qué imprime").
2. Responde las preguntas **aplicando las reglas al caso**. No olvides ningún contenedor, y los estados exactos: `Up`, `Exited (0)`, `Created`.

### Bloque C · Revisar el código del Ing (5 min)
[02-identificar-caso.md](02-identificar-caso.md), pasos 2 y 3. Anota:
- el **puerto** de la app (`server.port`);
- la **versión de Java** (`pom.xml`);
- la **BD** que usa;
- **Maven o Gradle**;
- la **ruta de salud**.

### Bloque D · Adaptar la app y la plantilla (15-20 min)
[03-adaptar-plantilla.md](03-adaptar-plantilla.md):
1. `pom.xml` → driver de PostgreSQL.
2. `application.properties` → url/usuario/contraseña con `${VAR:valor}`.
3. Copia la plantilla a la raíz de la app y cambia cada **`CAMBIAR`**.
4. Si dudas, compara con [ejemplo-resuelto/inventario/](ejemplo-resuelto/inventario/Dockerfile).

📸 **Captura 1:** la estructura de archivos. 📸 **Captura 2:** el contenido de cada archivo de configuración.

### Bloque E · Build y Docker Hub (10 min)
[04-build-y-push.md](04-build-y-push.md):
```bash
docker build -t USUARIO/inventario:1.0 -t USUARIO/inventario:latest .
docker login
docker push USUARIO/inventario:1.0 && docker push USUARIO/inventario:latest
```
📸 Capturas 3, 4 y 5. Pon el repositorio en **Public** y llena el README en Docker Hub.

### Bloque F · Pruebas como un tercero (10-15 min)
[05-pruebas-y-capturas.md](05-pruebas-y-capturas.md):
1. Borra lo local.
2. `docker run` desde Hub.
3. Nginx: `Server: nginx` + `supervisorctl status`.
4. CRUD.
5. `psql`.
6. Persistencia (`stop/start` y `rm` + run con el mismo volumen).

📸 Capturas 6 a 9. Si algo falla → [07-errores-comunes.md](07-errores-comunes.md).

### Bloque G · Informe (15 min)
[06-justificaciones-y-preguntas.md](06-justificaciones-y-preguntas.md):
- un párrafo por cada decisión (imagen base, multi-etapa, gestor de procesos, BD, persistencia);
- las 3 preguntas escritas;
- la conclusión de producción.

> La nota del profe del ciclo anterior: *"una imagen que funciona pero sin justificaciones obtiene máximo 6/12"*. **No te saltes el Bloque G.**

---

## Prueba rápida de que todo funciona (ejemplo resuelto)
```bash
cd ejemplo-resuelto/inventario
docker build -t inventario:test .
docker run -d --name inventario -p 8080:80 -v inventario_data:/var/lib/postgresql/data inventario:test
curl http://localhost:8080/health          # tras ~20 s: {"status":"UP",...}
```
