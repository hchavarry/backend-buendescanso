# backend-buendescanso

API REST del proyecto (Express + PostgreSQL).

## Base de datos (Neon)

1. Creá un proyecto/base en [Neon](https://neon.tech) y copiá la **connection string**. O pedi la DATABASE_URL y te la paso para tu .env. ASi saltas al paso del paso 2 al 4, si no me equivoco. 

2. Creá un archivo `.env` en esta carpeta (podés partir de `.env.example`):

   ```env
   DATABASE_URL=postgres://USER:PASSWORD@HOST/DB?sslmode=require
   PORT=3000
   ```

3. Cargá el esquema y los datos de prueba en Neon (desde tu máquina, con `psql` o desde el SQL Editor de Neon):
   - `db/01_schema.sql`
   - `db/02_datos_de_prueba.sql`

   Con `psql` (usando la URL de Neon):

   ```bash
   psql "$DATABASE_URL" -f db/01_schema.sql
   psql "$DATABASE_URL" -f db/02_datos_de_prueba.sql
   ```

4. Instalá dependencias y levantá el backend:

   ```bash
   npm install
   npm run dev
   ```

El servidor usa `DATABASE_URL` si está definida; si no, usa las variables `DB_HOST/DB_PORT/DB_NAME/DB_USER/DB_PASSWORD` (modo local).

## Base de datos local (alternativa con Docker)

```bash
docker compose up -d
```

Esto levanta un Postgres local y ejecuta automáticamente los scripts de `db/` en el primer arranque.
