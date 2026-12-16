import Link from 'next/link';
import { notFound } from 'next/navigation';
import { query } from '@/lib/db';
import { formatDate, usd, statusClass } from '@/lib/format';

export const dynamic = 'force-dynamic';
export const metadata = { title: 'Your booking – Taste of Africa' };

export default async function BookingPage({ params }) {
  const { id: rawId } = await params;
  const id = Number(rawId);
  if (!Number.isInteger(id) || id < 1) notFound();

  const [booking] = await query('SELECT * FROM v_booking_summary WHERE booking_id = ?', [id]);
  if (!booking) notFound();

  const [tickets, payments] = await Promise.all([
    query(`
      SELECT t.ticket_code, tt.type_name, t.price_paid_usd,
             c.concert_id, c.concert_name, c.concert_start
      FROM ticket t
      JOIN ticket_type tt ON tt.ticket_type_id = t.ticket_type_id
      JOIN concert c      ON c.concert_id      = tt.concert_id
      WHERE t.booking_id = ?
      ORDER BY t.ticket_id`, [id]),
    query(`SELECT method, amount_usd, status, transaction_ref
           FROM payment WHERE booking_id = ? ORDER BY payment_id`, [id]),
  ]);

  return (
    <>
      <span className={statusClass(booking.status)}>{booking.status}</span>
      <h1>Booking #{booking.booking_id}</h1>
      <p className="muted">
        {booking.attendee} · booked {formatDate(booking.booking_date)} ·{' '}
        {booking.tickets} ticket{booking.tickets === 1 ? '' : 's'} · {usd(booking.amount_paid_usd)} paid
      </p>

      <h2>Tickets</h2>
      <div className="table-wrap">
        <table>
          <thead>
            <tr><th>Ticket code</th><th>Concert</th><th>Date</th><th>Type</th><th className="num">Price</th></tr>
          </thead>
          <tbody>
            {tickets.map(t => (
              <tr key={t.ticket_code}>
                <td><strong>{t.ticket_code}</strong></td>
                <td><Link href={`/concerts/${t.concert_id}`}>{t.concert_name}</Link></td>
                <td>{formatDate(t.concert_start)}</td>
                <td>{t.type_name}</td>
                <td className="num">{usd(t.price_paid_usd)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <h2>Payments</h2>
      <div className="table-wrap">
        <table>
          <thead>
            <tr><th>Method</th><th>Reference</th><th>Status</th><th className="num">Amount</th></tr>
          </thead>
          <tbody>
            {payments.map(p => (
              <tr key={p.transaction_ref}>
                <td>{p.method}</td>
                <td>{p.transaction_ref}</td>
                <td><span className={statusClass(p.status)}>{p.status}</span></td>
                <td className="num">{usd(p.amount_usd)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
