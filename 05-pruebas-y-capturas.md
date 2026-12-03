# 05 · Pruebas funcionales ("como un tercero") y capturas

## 0. Borrar lo local para demostrar que viene de Docker Hub
```bash
docker rm -f inventario
docker rmi USUARIO/inventario:1.0 USUARIO/inventario:latest
```

## 1. Ejecutar desde Docker Hub
```bash
docker run -d --name inventario -p 8080:80 \
  -v inventario_data:/var/lib/postgresql/data USUARIO/inventario:1.0
```
Debe salir `Unable to find image locally... Pulling from USUARIO/inventario` → 📸 **sácale captura** (prueba que lo bajaste de Hub).

Espera unos 20 s. `docker ps` debe mostrar `(healthy)`.

## 2. Captura 6: Nginx recibe y redirige
```bash
curl -i http://localhost:8080/health
docker exec inventario supervisorctl status
```
- En la respuesta aparece **`Server: nginx`** y `{"status":"UP"}` (eso viene de Spring) → Nginx reenvió la petición.
- `supervisorctl` muestra `postgres`, `app` y `nginx` en **RUNNING** → los 3 servicios corren en el mismo contenedor.

## 3. Captura 7: la app opera sobre la BD (CRUD)
```bash
curl -X POST http://localhost:8080/api/productos -H 'Content-Type: application/json' \
     -d '{"nombre":"Laptop","cantidad":5,"precio":899.99}'
curl http://localhost:8080/api/productos
curl -X PUT http://localhost:8080/api/productos/1 -H 'Content-Type: application/json' \
     -d '{"nombre":"Laptop","cantidad":3,"precio":850}'
curl -i -X DELETE http://localhost:8080/api/productos/1
```

## 4. Captura 8: los datos están en PostgreSQL
```bash
docker exec inventario psql -U inventario -d inventario -c 'SELECT * FROM productos;'
```

## 5. Captura 9: persistencia
```bash
curl -X POST http://localhost:8080/api/productos -H 'Content-Type: application/json' -d '{"nombre":"Mouse","cantidad":10,"precio":15}'
docker stop inventario
docker start inventario
curl http://localhost:8080/api/productos      # el Mouse sigue ahí
```
Más fuerte (opcional, suma puntos): borrar el contenedor y crear otro con el **mismo volumen**:
```bash
docker rm -f inventario
docker run -d --name inventario -p 8080:80 -v inventario_data:/var/lib/postgresql/data USUARIO/inventario:1.0
curl http://localhost:8080/api/productos      # sigue ahí gracias al volumen
docker logs inventario | head -1              # "Datos existentes encontrados..."
```

## Caso compose
- Igual, pero arrancas con `docker compose up -d`.
- Para la persistencia: `docker compose down` y luego `docker compose up -d` (**sin `-v`**: con `-v` se borra el volumen).
- La BD se consulta así: `docker compose exec db psql -U inventario -d inventario -c 'SELECT * FROM productos;'`

## Si algo falla
`docker logs inventario` → mira [07-errores-comunes.md](07-errores-comunes.md)
