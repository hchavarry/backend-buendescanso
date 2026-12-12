import pg from "pg";
import dotenv from "dotenv";

dotenv.config();

const { Pool } = pg;

const connectionString = process.env.DATABASE_URL;

const pool = connectionString
    ? new Pool({  //eon/nube (si existe DATABASE_URL):
        connectionString,
        // Neon requiere SSL. Si la URL ya define sslmode, pg lo respeta;
        // mantenemos ssl habilitado por compatibilidad con entornos cloud.
        ssl: process.env.DB_SSL === "false" ? false : { rejectUnauthorized: false }
    })
    : new Pool({ //local (si NO hay DATABASE_URL):
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
        database: process.env.DB_NAME,
        ssl: process.env.DB_SSL === "true" ? { rejectUnauthorized: false } : false
    });

export default pool;
