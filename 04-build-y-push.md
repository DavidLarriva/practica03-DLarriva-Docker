# 04 · Build, etiquetado y publicación en Docker Hub

## Build (desde la carpeta donde está el Dockerfile)
```bash
docker build -t USUARIO/inventario:1.0 -t USUARIO/inventario:latest .
```
- `USUARIO` = tu usuario de Docker Hub (sin él, el push falla).
- Formato del nombre: `usuario/repositorio:tag`. Pon una versión fija (`1.0`) **y además** `latest`.
- `.` = el contexto: la carpeta actual.
- 📸 **Captura 3:** el build completo hasta `naming to docker.io/USUARIO/inventario`.

Si ya la construiste con otro nombre: `docker tag inventario USUARIO/inventario:1.0`

## Publicar
```bash
docker login
docker push USUARIO/inventario:1.0
docker push USUARIO/inventario:latest
```
- 📸 **Captura 4:** el push terminado.
- En hub.docker.com → tu repositorio → que diga **Public**. Rellena el README (ver la pregunta de Docker Hub en el 06).
- 📸 **Captura 5:** el repositorio visible en Docker Hub.

## ⚠️ Mac con chip Apple (M1/M2/M3)
Tu imagen sale `arm64`. Si el profe prueba en una PC `amd64`, **no le funcionará**. Para publicar las dos arquitecturas:
```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  -t USUARIO/inventario:1.0 -t USUARIO/inventario:latest --push .
```
(Esto construye **y** sube en un solo paso.)

## Caso compose
Solo subes la imagen de la app:
```bash
docker compose build
docker tag NOMBRECARPETA-app USUARIO/inventario-app:1.0
docker push USUARIO/inventario-app:1.0
```
Y en `docker-compose.yml` cambias `build: .` por `image: USUARIO/inventario-app:1.0`.
