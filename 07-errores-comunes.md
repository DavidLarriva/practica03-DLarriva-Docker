# 07 · Errores comunes: síntoma → causa → solución

Primero siempre: **`docker logs NOMBRE`** (y `docker ps -a` para ver el estado).

| Síntoma | Causa | Solución |
|---|---|---|
| `port is already allocated` | El puerto del host está ocupado | `docker ps` → `docker rm -f` el que lo usa, o usa otro puerto (`-p 8081:80`) |
| `Conflict. The container name ... is already in use` | Existe un contenedor con ese nombre, aunque esté detenido | `docker rm -f NOMBRE` |
| Cambié el código, hice build y **no cambia nada** | El contenedor sigue usando la imagen vieja | `docker rm -f NOMBRE` + `docker run ...` otra vez |
| `Unable to find image '8081:80'` | Te faltó `-p` | `docker run -d --name X -p 8081:80 IMAGEN` |
| `failed to read dockerfile` / `no such file` | No estás en la carpeta del Dockerfile o te faltó el `.` | `cd` a la carpeta; `docker build -t X .` |
| `COPY failed: ... not found` | El archivo no está en el contexto o está en `.dockerignore` | Revisa las rutas, relativas a la carpeta del build |
| Build: `When using COPY with more than one source file, the destination must be a directory` | `target/*.jar` encontró varios `.jar` | Usa el nombre exacto del jar, o `<finalName>app</finalName>` en el `pom.xml` |
| `curl` responde **502 Bad Gateway** | Spring aún no arranca, o el puerto de `nginx.conf` está mal | Espera unos 20 s; revisa que `proxy_pass` use el puerto de `server.port` |
| `curl` responde **503 STARTING** que no se quita | Spring falla al arrancar | `docker logs` → busca `Exception`. Casi siempre es la conexión a la BD |
| Log: `Connection refused ... 5432` | La app arrancó antes que la BD, o url/usuario no coinciden | Revisa `application.properties` frente a `ENV DB_*` y que se use `wait-for-db.sh` |
| Log: `password authentication failed` | La contraseña no coincide | Mismos valores en `ENV` del Dockerfile y en `application.properties`. ⚠️ Si el volumen ya existía con otra contraseña: `docker volume rm inventario_data` (borra los datos) |
| `supervisorctl status`: un programa en `FATAL` o `BACKOFF` | Ese programa se cae: nginx/postgres en modo daemon, o un error de config | Los programas deben ir en primer plano: `nginx -g "daemon off;"`; revisa con `docker logs` |
| `exec format error` en otra PC | Imagen arm64 (Mac) en una PC amd64 | `docker buildx build --platform linux/amd64,linux/arm64 ... --push .` |
| `denied: requested access to the resource is denied` (push) | Sin login, o la imagen no lleva tu usuario | `docker login`; nombre `USUARIO/imagen:tag` |
| Compose: la app no conecta a la BD | Usaste `localhost` en lugar del nombre del servicio | `jdbc:postgresql://db:5432/...` |
| Compose: los datos desaparecieron | Usaste `docker compose down -v` | `down` sin `-v` conserva los volúmenes |
