import mysql from 'mysql2/promise';

function sslOptions() {
  if (process.env.DB_SSL === 'false') return undefined;
  if (process.env.DB_CA_CERT) {
    // Vercel may store new lines as "\n"; turn them back into real ones
    return { ca: process.env.DB_CA_CERT.replace(/\\n/g, '\n') };
  }
  // Encrypted, but the server certificate is not verified
  return { rejectUnauthorized: false };
}

function createPool() {
  return mysql.createPool({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME || 'afro_concerts',
    ssl: sslOptions(),
    waitForConnections: true,
    connectionLimit: 5,
    dateStrings: true,      // DATETIME -> 'YYYY-MM-DD HH:MM:SS' strings
    decimalNumbers: true,   // DECIMAL  -> JavaScript numbers
  });
}

// Reuse one pool across hot reloads and serverless invocations
const globalForDb = globalThis;
export const pool = globalForDb.afroConcertsPool ?? (globalForDb.afroConcertsPool = createPool());

export async function query(sql, params = []) {
  const [rows] = await pool.query(sql, params);
  return rows;
}
