import { query } from '@/lib/db';
import { usd, statusClass } from '@/lib/format';

export const dynamic = 'force-dynamic';
export const metadata = { title: 'Dashboard – Taste of Africa' };

export default async function DashboardPage() {
  const [financials, methods, attendance, stock] = await Promise.all([
    query('SELECT * FROM v_concert_financials ORDER BY ticket_revenue_usd DESC'),
    query(`
      SELECT method, COUNT(*) AS payments, SUM(amount_usd) AS total_usd
      FROM payment WHERE status = 'Completed'
      GROUP BY method ORDER BY total_usd DESC`),
    query(`
      SELECT c.concert_name,
             COUNT(t.ticket_id)     AS issued,
             COUNT(t.checked_in_at) AS checked_in
      FROM concert c
      JOIN ticket_type tt ON tt.concert_id = c.concert_id
      JOIN ticket t       ON t.ticket_type_id = tt.ticket_type_id
      JOIN booking b      ON b.booking_id = t.booking_id AND b.status = 'Confirmed'
      WHERE c.status = 'Completed'
      GROUP BY c.concert_id, c.concert_name`),
    query('SELECT * FROM v_ticket_availability ORDER BY pct_sold DESC LIMIT 5'),
  ]);

  const maxMethod = Math.max(1, ...methods.map(m => m.total_usd));
  const totalRevenue = methods.reduce((sum, m) => sum + m.total_usd, 0);

  return (
    <>
      <h1>Promoter dashboard</h1>
      <p className="muted">Live figures calculated from the database views.</p>

      <h2>Concert finances</h2>
      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Concert</th><th>Status</th>
              <th className="num">Tickets sold</th><th className="num">Ticket revenue</th>
              <th className="num">Sponsorship</th><th className="num">Artist fees</th>
            </tr>
          </thead>
          <tbody>
            {financials.map(f => (
              <tr key={f.concert_id}>
                <td>{f.concert_name}</td>
                <td><span className={statusClass(f.status)}>{f.status}</span></td>
                <td className="num">{f.tickets_sold}</td>
                <td className="num">{usd(f.ticket_revenue_usd)}</td>
                <td className="num">{usd(f.sponsorship_usd)}</td>
                <td className="num">{usd(f.artist_fees_usd)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <div className="two-col">
        <div>
          <h2>How fans pay</h2>
          {methods.map(m => (
            <div key={m.method} className="bar-row">
              <span>{m.method}</span>
              <div className="bar"><div style={{ width: `${(m.total_usd / maxMethod) * 100}%` }} /></div>
              <span className="num">{usd(m.total_usd)}</span>
            </div>
          ))}
          <p className="muted">
            {usd(totalRevenue)} received across {methods.reduce((s, m) => s + m.payments, 0)} completed payments.
          </p>
        </div>

        <div>
          <h2>Attendance</h2>
          <div className="table-wrap">
            <table>
              <thead><tr><th>Completed concert</th><th className="num">Checked in</th></tr></thead>
              <tbody>
                {attendance.map(a => (
                  <tr key={a.concert_name}>
                    <td>{a.concert_name}</td>
                    <td className="num">
                      {a.checked_in} / {a.issued} ({Math.round((a.checked_in / a.issued) * 100)}%)
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <h2>Best-selling ticket types</h2>
      <div className="table-wrap">
        <table>
          <thead>
            <tr><th>Concert</th><th>Type</th><th className="num">Sold</th><th className="num">Left</th><th className="num">% sold</th></tr>
          </thead>
          <tbody>
            {stock.map(s => (
              <tr key={s.ticket_type_id}>
                <td>{s.concert_name}</td>
                <td>{s.type_name}</td>
                <td className="num">{s.tickets_sold}</td>
                <td className="num">{s.tickets_remaining}</td>
                <td className="num">{s.pct_sold}%</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
