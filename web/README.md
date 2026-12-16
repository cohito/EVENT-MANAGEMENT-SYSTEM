# Taste of Africa – web front-end

A Next.js website on top of the `afro_concerts` MySQL database. It reads from the
database views and books tickets through the `sp_book_tickets` stored procedure, so
every business rule (stock, age limit, sale window) is still enforced by the database.

| Page | What it shows | Database objects used |
|---|---|---|
| `/` | Stats and upcoming concerts | `concert`, `performance`, `ticket_type` |
| `/concerts` | All concerts | same |
| `/concerts/[id]` | Line-up, ticket stock, sponsors, booking form | `v_concert_lineup`, `fn_tickets_remaining`, `sp_book_tickets` |
| `/bookings/[id]` | A booking's tickets and payments | `v_booking_summary` |
| `/artists` | Artists by region with genres | `artist`, `artist_genre`, `genre` |
| `/dashboard` | Finances, payment methods, attendance, best sellers | `v_concert_financials`, `v_ticket_availability` |

## 1. Run it on your computer

Needs [Node.js](https://nodejs.org) 18.18 or newer (the LTS version) and the database
built from the `sql` folder.

```bash
cd web
copy .env.example .env.local     # then put your MySQL password in .env.local
npm install
npm run dev
```

Open http://localhost:3000.

## 2. Put the database in the cloud (Aiven, free)

Vercel cannot run MySQL, so the database needs its own host.

1. Sign up at https://aiven.io and create a **MySQL** service on the **Free** plan.
2. When it is running, open the service's **Overview** and note the **Host**, **Port**,
   **User** (`avnadmin`) and **Password**. Download the **CA certificate**.
3. Load the project into it from the `sql` folder (Command Prompt):

   ```
   "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h YOUR-HOST -P YOUR-PORT -u avnadmin -p --ssl-mode=REQUIRED < 00_run_all.sql
   ```

## 3. Deploy to Vercel

1. Sign in at https://vercel.com with your GitHub account.
2. **Add New → Project** and import `EVENT-MANAGEMENT-SYSTEM`.
3. Set **Root Directory** to `web`.
4. Under **Environment Variables** add `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`,
   `DB_NAME` (`afro_concerts`), `DB_SSL` (`true`) and, recommended, `DB_CA_CERT`
   (paste the whole CA certificate).
5. Click **Deploy**. Vercel gives you a public link such as `https://afrolive.vercel.app`.

Never commit `.env.local` or any password: `.gitignore` already excludes them.
