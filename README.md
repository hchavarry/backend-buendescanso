# backend-buendescanso

API REST del proyecto **El Buen Descanso** (Express + PostgreSQL).

Forma parte del TP integrador junto con el frontend:
<https://github.com/hchavarry/frontend-buendescanso>
<https://github.com/hchavarry/backend-buendescanso>


## Levantar todo con Docker 

Esta es la forma principal de ejecutar el proyecto. El `docker compose` crea su propia base, carga el esquema y los datos de prueba, y levanta backend y frontend. 

Requisitos: Docker y Docker Compose.

El compose vive en este repo y espera que el repo del frontend esté clonado al lado:

```text
Proyecto/
  backend-buendescanso/
  frontend-buendescanso/
```

Si la carpeta del frontend tiene otro nombre, hay que ajustar la ruta en `docker-compose.yml` (`build.context` del servicio `frontend`).

Desde esta carpeta:

```bash
docker compose up --build
```

La primera vez tarda un poco porque descarga imágenes y construye el backend y el frontend. Cuando termina, quedan levantados:

| Servicio | Qué es | URL |
| --- | --- | --- |
| `db` | PostgreSQL 18 | `localhost:5432` |
| `backend` | API Express en Node 22 | <http://localhost:3000> |
| `frontend` | Sitio estático servido con Nginx | <http://localhost:5500> |

Abrir <http://localhost:5500> en el navegador y probar la búsqueda desde el inicio.

Comandos útiles:

```bash
# Ver el estado de los servicios
docker compose ps

# Ver los logs (por ejemplo, los del backend)
docker compose logs -f backend

# Apagar todo (los datos de la base se conservan)
docker compose down

# Apagar y borrar también los datos de la base
docker compose down -v
```

Notas:

- Los scripts `db/01_schema.sql` y `db/02_datos_de_prueba.sql` se ejecutan automáticamente la primera vez que se crea el volumen. Si se quiere volver a cargar todo desde cero, usar `docker compose down -v` y volver a levantar.
- El esquema crea las extensiones `btree_gist` y `unaccent` (esta última sirve para buscar sin tildes). Si venías de un volumen creado antes de este cambio, la extensión puede faltar: ejecutá `CREATE EXTENSION IF NOT EXISTS unaccent;` en la base local o recreá el volumen con `docker compose down -v`.
- El compose fuerza el uso de la base interna (`DATABASE_URL` vacía). Aunque el `.env` de la máquina apunte a Neon, el stack de Docker usa el servicio `db`.
- La base de Docker es la fuente de verdad para probar el proyecto. Neon es un **extra opcional** para desarrollo: el compose no lo usa y puede no estar sincronizado con los cambios del repo. Si se usa Neon, hay que cargarle el esquema y los datos a mano después de cada cambio.
- Si el puerto `5432` ya está ocupado, se puede publicar la base en otro puerto:

  ```bash
  DB_HOST_PORT=5433 docker compose up --build
  ```

  El backend sigue conectándose internamente a `db:5432`; solo cambia el puerto para conectarse desde la máquina.
- Si ya estaba levantado el compose viejo (solo base), conviene bajar ese stack antes de levantar el nuevo:

  ```bash
  docker compose down
  docker compose up --build
  ```

- Si se modifica código del backend o del frontend, hay que reconstruir las imágenes:

  ```bash
  docker compose up --build
  ```

## Desarrollo sin Docker (alternativa)

Esto es opcional. La forma oficial de ejecutar el proyecto sigue siendo `docker compose up --build`.

También se puede seguir trabajando como antes, con Node y un servidor estático en la máquina.

### 1. Base de datos

Con Docker, solo la base:

```bash
docker compose up -d db
```

Opcionalmente, se puede usar una base de [Neon](https://neon.tech) y configurar `DATABASE_URL` en el `.env`. Recordá que la forma oficial de ejecutar el proyecto es el compose completo.

### 2. Backend

```bash
npm install
npm run dev
```

Debería aparecer en la consola:

```text
Se conecto bien
escuchando port: 3000
```

Probar que responde:

```bash
curl http://localhost:3000/api/hoteles
```

### 3. Frontend

En otra terminal:

```bash
cd ../frontend-buendescanso
python3 -m http.server 5500
```

Abrir <http://localhost:5500>.

El backend solo acepta pedidos desde `http://localhost:5500` y `http://localhost:4200` (configurado en `src/app.js`). Por eso conviene usar el puerto 5500. Si se sirve el frontend desde otro puerto, hay que agregarlo a la lista de CORS.

## Variables de entorno

Para desarrollo local, crear el archivo `.env` a partir del ejemplo:

```bash
cp .env.example .env
```

Contenido principal:

```env
# Neon / nube
DATABASE_URL=postgres://USUARIO:PASSWORD@HOST/BASE?sslmode=require

# Postgres local (si DATABASE_URL está vacía)
DB_HOST=localhost
DB_PORT=5432
DB_NAME=buendescanso
DB_USER=buendescanso
DB_PASSWORD=buendescanso

PORT=3000
JWT_SECRET=un-texto-largo-para-firmar-los-tokens

# SMTP para envío de correos
SMTP_USER=tu-correo@gmail.com
SMTP_PASS=tu-clave-de-aplicacion
```

Importante:

- Si `DATABASE_URL` tiene un valor, el backend usa esa base (Neon) e ignora `DB_HOST`, `DB_PORT`, etc.
- `SMTP_USER` y `SMTP_PASS` deben ser las credenciales SMTP. Para Gmail, `SMTP_PASS` debe ser una clave de aplicación.
- Si `DATABASE_URL` está vacía, usa el Postgres local definido por las variables `DB_*`.
- El archivo `.env` no se sube al repositorio (está en `.gitignore`).
- El servidor escucha en el puerto **3000**, definido en `src/server.js`.
- `JWT_SECRET` se usa en el login. En el compose de Docker tiene un valor por defecto para desarrollo.

## Base de datos

### Opción A: base del compose (la que usa el stack completo)

No hay que hacer nada manual: el servicio `db` crea la base `buendescanso` y carga el esquema y los datos de prueba la primera vez.

Para conectarse con `psql`:

```bash
docker compose exec db psql -U buendescanso -d buendescanso
```

### Opción B: Neon (opcional)

Neon es un extra para desarrollo, no es necesario para ejecutar el proyecto. El stack de Docker no lo usa.

1. Crear un proyecto/base en [Neon](https://neon.tech) y copiar la connection string.
2. Pegarla en `.env` como `DATABASE_URL` (solo para desarrollo local, no para el stack de Docker).
3. Cargar el esquema y los datos de prueba.

Con `psql`:

```bash
psql "$DATABASE_URL" -f db/01_schema.sql
psql "$DATABASE_URL" -f db/02_datos_de_prueba.sql
```

`$DATABASE_URL` es la connection string que está en el `.env`. Se puede exportar en la terminal (`export DATABASE_URL="postgres://..."`) o reemplazar `"$DATABASE_URL"` por la URL directamente.

Si no hay `psql` instalado, se pueden pegar los dos archivos en el **SQL Editor** de Neon, primero el esquema y después los datos.

> Si se quiere mantener Neon actualizado, hay que volver a ejecutar esos dos archivos cuando cambien el esquema o los datos de prueba del repo. No es obligatorio: el `docker compose` siempre funciona con su propia base.

## Endpoints

| Método | Ruta | Descripción |
| --- | --- | --- |
| GET | `/api/hoteles` | Lista todos los hoteles. |
| GET | `/api/hoteles/:id` | Devuelve un hotel por id. |
| GET | `/api/habitaciones/disponibles` | Busca habitaciones disponibles según filtros. |
| POST | `/api/reservas` | Crea una reserva. |
| POST | `/api/usuarios/registro` | Registra un usuario. |
| POST | `/api/usuarios/login` | Inicia sesión y devuelve un token. |

### Búsqueda de habitaciones disponibles

```http
GET /api/habitaciones/disponibles?destino=Junin&fecha_ingreso=2026-12-15&fecha_salida=2026-12-17&camas=2
```

Parámetros:

| Parámetro | Obligatorio | Descripción |
| --- | --- | --- |
| `destino` | No | Texto que se compara con nombre del hotel, ciudad o provincia (coincidencia parcial, sin distinguir mayúsculas ni tildes). |
| `fecha_ingreso` | No | Fecha en formato `YYYY-MM-DD`. Debe enviarse junto con `fecha_salida`. |
| `fecha_salida` | No | Fecha en formato `YYYY-MM-DD`. Debe ser posterior a `fecha_ingreso`. |
| `camas` | No | Cantidad mínima de camas de la habitación. |
| `capacidad` | No | Capacidad mínima de personas. El frontend actual todavía no lo envía. |

Funcionamiento:

- Si no se envían fechas, devuelve todas las habitaciones que cumplan los demás filtros.
- Si se envían fechas, excluye las habitaciones con una reserva activa que se superponga con ese rango.
- Las reservas con estado `cancelada` no bloquean la habitación.
- Dos rangos que se tocan no se consideran superpuestos: si una reserva termina el 14, otra puede empezar el 14.

Ejemplos con los datos de prueba del compose:

```bash
# Junín del 10 al 14: la habitación 101 está reservada, así que solo aparece la 102.
curl "http://localhost:3000/api/habitaciones/disponibles?destino=Junin&fecha_ingreso=2026-12-10&fecha_salida=2026-12-14"

# Junín del 15 al 17: aparecen las dos habitaciones.
curl "http://localhost:3000/api/habitaciones/disponibles?destino=Junin&fecha_ingreso=2026-12-15&fecha_salida=2026-12-17"

# Mendoza: no tiene reservas cargadas en esas fechas.
curl "http://localhost:3000/api/habitaciones/disponibles?destino=Mendoza&fecha_ingreso=2026-12-10&fecha_salida=2026-12-14&camas=2"
```

Cada resultado incluye los datos de la habitación y del hotel:

```json
{
  "id_habitacion": 2,
  "id_hotel": 1,
  "numero": "102",
  "capacidad": 4,
  "cantidad_camas": 2,
  "tipo_cama": "Doble",
  "desayuno_incluido": true,
  "precio_noche": "175.50",
  "hotel": "BuenDescanso Junin",
  "ciudad": "Junin",
  "provincia": "Buenos Aires",
  "categoria": 4
}
```

### Crear una reserva

```http
POST /api/reservas
Content-Type: application/json
```

```json
{
  "id_usuario": 1,
  "id_habitacion": 2,
  "fecha_ingreso": "2026-12-20",
  "fecha_salida": "2026-12-22",
  "cantidad_huespedes": 2
}
```

El backend valida que la habitación exista, que la capacidad alcance y que no haya otra reserva activa en esas fechas. El precio total se calcula como `precio_noche * cantidad_de_noches`.

## Ver las búsquedas directamente en la base

Si se está usando el stack completo de Docker:

```bash
docker compose exec db psql -U buendescanso -d buendescanso -c \
  "SELECT id_hotel, nombre, ciudad, provincia FROM hoteles ORDER BY id_hotel;"
```

Si el backend está usando Neon:

```bash
psql "$DATABASE_URL" -c "SELECT id_hotel, nombre, ciudad, provincia FROM hoteles ORDER BY id_hotel;"
```

Reservas activas (las que bloquean habitaciones):

```sql
SELECT r.id_reserva, ho.nombre AS hotel, ha.numero,
       r.fecha_ingreso, r.fecha_salida, r.estado
FROM reservas r
JOIN habitaciones ha ON ha.id_habitacion = r.id_habitacion
JOIN hoteles ho ON ho.id_hotel = ha.id_hotel
WHERE r.estado <> 'cancelada'
ORDER BY r.fecha_ingreso;
```

El archivo `db/consultas_utiles.sql` tiene más ejemplos, incluida la consulta de disponibilidad completa. Se puede ejecutar con:

```bash
docker compose exec -T db psql -U buendescanso -d buendescanso < db/consultas_utiles.sql
```

> Ese archivo tiene fechas fijas (`2026-12-10` a `2026-12-14`). Si se quiere probar otro rango, hay que editarlas.

## Ver la página funcionando

Con el stack completo:

```bash
docker compose up --build
```

Abrir <http://localhost:5500>. No hacen falta más terminales.

Más detalles del frontend en su README:
<https://github.com/hchavarry/frontend-buendescanso>
