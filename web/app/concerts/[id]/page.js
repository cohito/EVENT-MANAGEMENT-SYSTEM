import { notFound } from 'next/navigation';
import { query } from '@/lib/db';
import { formatDate, formatTime, usd, statusClass } from '@/lib/format';
import BookingForm from '@/components/BookingForm';

export const dynamic = 'force-dynamic';

function ticketState(t, concertStatus) {
  if (concertStatus === 'Cancelled') return 'Cancelled';
  if (t.remaining <= 0) return 'Sold out';
  if (t.on_sale) return 'On sale';
  if (t.not_started) return `On sale from ${formatDate(t.sale_start)}`;
  return 'Sales closed';
}

export default async function ConcertPage({ params }) {
  const { id: rawId } = await params;
  const id = Number(rawId);
  if (!Number.isInteger(id) || id < 1) notFound();

  const [concert] = await query(`
    SELECT c.*, v.venue_name, v.address, v.capacity, ci.city_name, co.country_name,
           o.company_name AS organizer
    FROM concert c
    JOIN venue v     ON v.venue_id     = c.venue_id
    JOIN city ci     ON ci.city_id     = v.city_id
    JOIN country co  ON co.country_id  = ci.country_id
    JOIN organizer o ON o.organizer_id = c.organizer_id
    WHERE c.concert_id = ?`, [id]);
  if (!concert) notFound();

  const [lineup, tickets, sponsors, countries] = await Promise.all([
    query(`SELECT * FROM v_concert_lineup WHERE concert_id = ? ORDER BY start_time`, [id]),
    query(`
      SELECT tt.ticket_type_id, tt.type_name, tt.price_usd, tt.quantity_total,
             tt.sale_start, tt.sale_end,
             fn_tickets_remaining(tt.ticket_type_id)                         AS remaining,
             (c.status = 'On Sale' AND NOW() BETWEEN tt.sale_start AND tt.sale_end) AS on_sale,
             (NOW() < tt.sale_start)                                         AS not_started
      FROM ticket_type tt
      JOIN concert c ON c.concert_id = tt.concert_id
      WHERE tt.concert_id = ?
      ORDER BY tt.price_usd`, [id]),
    query(`
      SELECT s.sponsor_name, cs.tier
      FROM concert_sponsor cs JOIN sponsor s ON s.sponsor_id = cs.sponsor_id
      WHERE cs.concert_id = ?
      ORDER BY FIELD(cs.tier, 'Platinum', 'Gold', 'Silver'), s.sponsor_name`, [id]),
    query(`SELECT country_id, country_name FROM country ORDER BY country_name`),
  ]);

  const buyable = tickets.filter(t => t.on_sale && t.remaining > 0);

  return (
    <>
      <div className="concert-head">
        <div>
          <span className={statusClass(concert.status)}>{concert.status}</span>
          <h1>{concert.concert_name}</h1>
          <p className="muted">{concert.description}</p>
        </div>
      </div>

      <div className="facts">
        <div className="fact"><span>Date</span>{formatDate(concert.concert_start)}</div>
        <div className="fact"><span>Gates</span>{formatTime(concert.concert_start)} – {formatTime(concert.concert_end)}</div>
        <div className="fact"><span>Venue</span>{concert.venue_name}, {concert.city_name}</div>
        <div className="fact"><span>Country</span>{concert.country_name}</div>
        <div className="fact"><span>Age limit</span>{concert.min_age}+</div>
        <div className="fact"><span>Organiser</span>{concert.organizer}</div>
      </div>

      <div className="two-col">
        <div>
          <h2>Line-up</h2>
          <div className="table-wrap">
            <table>
              <thead>
                <tr><th>Time</th><th>Artist</th><th>From</th><th>Stage</th></tr>
              </thead>
              <tbody>
                {lineup.map(p => (
                  <tr key={`${p.artist_name}-${p.start_time}`} className={p.is_headliner ? 'headliner' : ''}>
                    <td>{formatTime(p.start_time)} – {formatTime(p.end_time)}</td>
                    <td>{p.artist_name}{p.is_headliner ? ' ★' : ''}</td>
                    <td>{p.artist_country}</td>
                    <td>{p.stage_name}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <h2>Tickets</h2>
          <div className="table-wrap">
            <table>
              <thead>
                <tr><th>Type</th><th className="num">Price</th><th className="num">Left</th><th>Status</th></tr>
              </thead>
              <tbody>
                {tickets.map(t => (
                  <tr key={t.ticket_type_id}>
                    <td>{t.type_name}</td>
                    <td className="num">{usd(t.price_usd)}</td>
                    <td className="num">{Math.max(t.remaining, 0).toLocaleString()}</td>
                    <td>{ticketState(t, concert.status)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {sponsors.length > 0 && (
            <>
              <h2>Sponsors</h2>
              <p>
                {sponsors.map((s, i) => (
                  <span key={s.sponsor_name}>
                    {i > 0 && ' · '}<strong>{s.sponsor_name}</strong> <span className="tag">({s.tier})</span>
                  </span>
                ))}
              </p>
            </>
          )}
        </div>

        <div>
          <h2>Book tickets</h2>
          {buyable.length > 0
            ? <BookingForm ticketTypes={buyable} countries={countries} minAge={concert.min_age} />
            : <p className="notice">Tickets for this concert are not available to buy right now.</p>}
        </div>
      </div>
    </>
  );
}
