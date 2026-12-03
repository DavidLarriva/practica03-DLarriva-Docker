# 03 · Adaptar la plantilla al código del Ing

## A) Cambiar la app a PostgreSQL
**`pom.xml`**: reemplaza (o agrega) la dependencia:
```xml
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <scope>runtime</scope>
</dependency>
```
(Borra la de `h2` si estaba.)

**`application.properties`**: deja el puerto que tenía y cambia la BD:
```properties
spring.datasource.url=${DB_URL:jdbc:postgresql://localhost:5432/inventario}
spring.datasource.username=${DB_USER:inventario}
spring.datasource.password=${DB_PASSWORD:inventario123}
spring.jpa.hibernate.ddl-auto=update
```
`${VAR:valor}` = usa la variable de entorno `VAR`; si no existe, usa `valor`. Así sirve para la imagen única (localhost) **y** para compose (host `db`).

## B) Caso IMAGEN ÚNICA
1. Copia a la carpeta raíz de la app (donde está `pom.xml`):
   - `plantillas/imagen-unica/Dockerfile`
   - `plantillas/imagen-unica/.dockerignore`
   - la carpeta `plantillas/imagen-unica/docker/` completa
2. Busca **`CAMBIAR`** y ajusta:

| Archivo | Qué cambiar |
|---|---|
| `Dockerfile` | Versión de Java (2 lugares), `ENV DB_*` y ruta del `HEALTHCHECK` |
| `docker/nginx.conf` | `server 127.0.0.1:5000;` → el puerto de la app |
| `docker/supervisord.conf` | Normalmente nada |
| `docker/entrypoint.sh` y `wait-for-db.sh` | Nada |

Estructura final:
```
app/
├── pom.xml
├── src/...
├── Dockerfile
├── .dockerignore
└── docker/
    ├── nginx.conf
    ├── supervisord.conf
    ├── entrypoint.sh
    └── wait-for-db.sh
```
Ejemplo completo y probado: [ejemplo-resuelto/inventario/](ejemplo-resuelto/inventario/Dockerfile)

### Qué hace cada archivo (para explicarlo)
- **Dockerfile:** etapa 1 = Maven compila el `.jar`. Etapa 2 = Alpine + JRE + Nginx + PostgreSQL + Supervisor + el `.jar`.
- **nginx.conf:** Nginx recibe en el 80 y reenvía a Spring (proxy inverso). Si Spring aún no arranca, devuelve 503 "STARTING".
- **supervisord.conf:** gestor de procesos (PID 1). Arranca postgres → app → nginx (`priority`) y los reinicia si fallan.
- **entrypoint.sh:** al arrancar, si el volumen está vacío crea la BD (`initdb` + usuario + base); si no, la reutiliza. Luego `exec supervisord`.
- **wait-for-db.sh:** la app espera con `pg_isready` hasta que PostgreSQL acepte conexiones.

## C) Caso COMPOSE (varios contenedores)
1. Copia a la raíz de la app: `plantillas/compose/Dockerfile`, `docker-compose.yml` y la carpeta `nginx/`.
2. Ajusta los `CAMBIAR`: Java, el puerto en `nginx/default.conf` y `EXPOSE`, y los nombres de la BD.
3. Ejecuta: `docker compose up -d --build`

Diferencias clave con la imagen única:
- La app se conecta a **`db:5432`**, no a localhost: dentro de compose, cada servicio se llama por su **nombre**.
- `depends_on: condition: service_healthy` hace que la app espere a que la BD esté **lista**, no solo creada.
- Solo `nginx` tiene `ports`.
- Para publicar en Docker Hub solo subes la imagen de la **app**: Nginx y Postgres son imágenes oficiales.
