# 01 · Pregunta de comandos (tipo Pregunta 1)

## Reglas que resuelven casi todo
1. `docker run` = **crear + arrancar** (y `pull` si falta la imagen).
2. `-p HOST:CONTENEDOR` → el puerto del **host no se repite**; el del contenedor sí.
3. Sin `-p` → el contenedor corre, pero **no es accesible desde el host** (`PORTS` muestra `80/tcp`, sin flecha).
4. `docker ps` = solo los que corren · `docker ps -a` = **todos** (Up, Exited, Created).
5. `stop` **detiene, no borra** → `Exited (0)`.
6. `rm` **falla si está corriendo** → `stop` + `rm`, o `rm -f`.
7. Los nombres son **únicos**, aunque el contenedor esté detenido.

## Situación → qué imprime → por qué
| Situación | Qué imprime / estado | Por qué |
|---|---|---|
| `run` correcto con `-d` | El **ID** del contenedor | Lo crea y lo arranca en segundo plano |
| `run` con un puerto del host **ocupado** | **ID** + `Bind for 0.0.0.0:8080 failed: port is already allocated` (exit 125). Estado **Created** | Se crea, pero **falla al arrancar**: el puerto ya lo tiene otro |
| `run --name X` con X **ya existente** | `Conflict. The container name "/X" is already in use` | El nombre es único; el viejo existe aunque esté detenido |
| `run` sin `-p` delante del puerto (`run -d 8081:80 nginx`) | `Unable to find image '8081:80'` | Toma `8081:80` como **nombre de imagen** (orden: opciones, imagen, comando) |
| `docker stop X` | Imprime `X`. Estado `Exited (0)` | Envía SIGTERM, espera 10 s y luego SIGKILL. **No borra** |
| `docker rm X` estando **Up** | `cannot remove container "X": container is running...` | No se borra un proceso activo. Usa `stop` + `rm` o `rm -f` |
| `docker rm X` estando Exited/Created | Imprime `X` | Se borra sin problema |
| `docker start X` (Created o Exited) | Imprime `X` | Arranca el **mismo** contenedor (si el puerto sigue ocupado, vuelve a fallar) |
| `docker exec X ...` estando detenido | `container ... is not running` | `exec` solo funciona en contenedores corriendo |
| `docker rmi IMAGEN` usada por un contenedor | `conflict: unable to remove ... container ... is using its referenced image` | Primero hay que borrar los contenedores que la usan |
| `docker pause X` | Estado `Up (Paused)` | **Congela** el proceso, no lo detiene (≠ stop) |

**Códigos de salida:** `0` terminó bien · `137` SIGKILL (lo mataron) · `143` SIGTERM · `125` error del propio `docker run`.

## Respuesta modelo de la Pregunta 1 del ciclo anterior
```
docker run -d --name web1 nginx
docker run -d --name web2 -p 8080:80 nginx
docker run -d --name web3 -p 8080:80 nginx
docker ps
docker stop web1
docker ps -a
docker rm web2
```
- **web1:** imprime su ID. Corre (`Up`, `80/tcp`), pero no es accesible desde el host (no publica puertos).
- **web2:** imprime su ID. Corre con `0.0.0.0:8080->80/tcp`.
- **web3 → el que NO funciona:** imprime su ID (se crea) y luego `Bind for 0.0.0.0:8080 failed: port is already allocated`, porque web2 ya usa el 8080 del host. Queda en **Created**.
- **`docker ps`:** web1 y web2.
- **`docker stop web1`:** imprime `web1` y pasa a `Exited (0)`.
- **`docker ps -a`:** los 3: web1 `Exited (0)`, web2 `Up`, web3 `Created`. `ps` solo muestra los que corren; `ps -a`, todos.
- **`docker rm web2`:** **falla**, porque está corriendo. Docker no borra contenedores activos para no matar un proceso por accidente. Solución: `docker stop web2 && docker rm web2`, o `docker rm -f web2`.

> Truco: recorre **cada comando** diciendo qué imprime y por qué, y al final **aplica las definiciones al caso** (que no se te olvide ningún contenedor).
