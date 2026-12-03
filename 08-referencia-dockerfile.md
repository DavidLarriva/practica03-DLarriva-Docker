# 08 · Referencia rápida: Dockerfile y conceptos

## Flujo
```
Dockerfile ──docker build──► Imagen ──docker run──► Contenedor
                               │
                          docker push ──► Docker Hub ──docker pull──► otra PC
```
- `docker build` construye la imagen **en tu PC** (no sube nada). `docker push` es el que sube.
- `docker run` **crea un contenedor a partir de la imagen** y lo arranca.

## Instrucciones
| Instrucción | Qué hace | Cuándo |
|---|---|---|
| `FROM imagen AS nombre` | Imagen base. Cada `FROM` empieza una etapa | build |
| `WORKDIR /ruta` | Carpeta de trabajo (como `cd`; la crea si no existe) | build |
| `COPY origen destino` | Copia de tu PC a la imagen | build |
| `COPY --from=etapa origen destino` | Copia desde otra etapa (multi-etapa) | build |
| `ADD` | Como COPY, pero descomprime `.tar` y acepta URLs. **Usa COPY** | build |
| `RUN comando` | Ejecuta un comando **al construir** (instalar, compilar) → crea una capa | build |
| `ENV VAR=valor` | Variable de entorno (en el build **y** en el contenedor) | build + run |
| `ARG VAR` | Variable **solo** durante el build | build |
| `EXPOSE 80` | **Solo documenta** el puerto. **No publica**: eso lo hace `-p` | — |
| `VOLUME ["/ruta"]` | Marca la carpeta de datos persistentes | run |
| `CMD ["..."]` | Comando por defecto **al arrancar** (se reemplaza si pasas otro en `docker run`) | run |
| `ENTRYPOINT ["..."]` | Ejecutable principal **al arrancar** | run |
| `HEALTHCHECK CMD ...` | Docker comprueba si el contenedor está `healthy` | run |

- **`RUN` vs `CMD`:** `RUN` se ejecuta **al construir**; `CMD`/`ENTRYPOINT`, **al arrancar** el contenedor.

## Capas y caché
- Cada instrucción = una **capa**. `CACHED` = Docker ya tenía esa capa guardada y la reutiliza.
- Si un paso cambia, se rehace **ese y todos los siguientes**.
- Por eso: **primero lo que cambia poco** (`pom.xml` + dependencias) y **al final lo que cambia mucho** (`src/`).
- Las imágenes son **inmutables**: un build crea una imagen nueva. El contenedor viejo sigue con la imagen vieja.

## Multi-etapa
- Etapa 1 (`FROM maven... AS build`): compila con el JDK + Maven.
- Etapa 2 (`FROM alpine`): solo el JRE + el `.jar` (`COPY --from=build`).
- La imagen final = **solo la última etapa** → más pequeña, más segura y sin código fuente.

## Persistencia
| Acción | ¿Se pierden los datos? |
|---|---|
| `stop` + `start` | No |
| `rm` + `run` nuevo **sin** volumen | **Sí** |
| `rm` + `run` nuevo **con el mismo** `-v nombre:/ruta` | No |

- **Volumen con nombre** (`-v datos:/ruta`): lo gestiona Docker. Lo recomendado para BD.
- **Bind mount** (`-v /carpeta/de/mi/pc:/ruta`): una carpeta de tu PC. Útil en desarrollo.

## Nginx y Supervisor
- **Nginx** = servidor web. Aquí funciona como **proxy inverso**: recibe en el 80 y reenvía a Spring. **No es una API**: la API REST es Spring Boot.
- **Supervisor** = gestor de procesos para tener **varios programas en un solo contenedor**. Todos en **primer plano** (`daemon off`).
