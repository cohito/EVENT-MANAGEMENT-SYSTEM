import Link from 'next/link';
import { query } from '@/lib/db';
import { CONCERT_LIST_SQL } from '@/lib/queries';
import ConcertCard from '@/components/ConcertCard';

export const dynamic = 'force-dynamic';

export default async function HomePage() {
  const [stats] = await query(`
    SELECT (SELECT COUNT(*) FROM artist)                       AS artists,
           (SELECT COUNT(DISTINCT country_id) FROM artist)     AS countries,
           (SELECT COUNT(*) FROM concert)                      AS concerts,
           (SELECT COUNT(*) FROM ticket t
              JOIN booking b ON b.booking_id = t.booking_id
             WHERE b.status = 'Confirmed')                     AS tickets_sold`);

  const upcoming = await query(
    `${CONCERT_LIST_SQL} WHERE c.concert_start > NOW() AND c.status <> 'Cancelled'
     ORDER BY c.concert_start`);

  return (
    <>
      <section className="hero">
        <h1>Taste of Africa</h1>
        <p>
          One concert series, seven cities. From Afrobeats in Lagos to Amapiano in Johannesburg
          and Bongo Flava in Dar es Salaam: find your city, see the line-up and book your tickets.
        </p>
        <Link href="/concerts" className="button">Browse concerts</Link>
      </section>

      <div className="stats">
        <div className="stat"><strong>{stats.artists}</strong><span>African artists</span></div>
        <div className="stat"><strong>{stats.countries}</strong><span>countries represented</span></div>
        <div className="stat"><strong>{stats.concerts}</strong><span>concerts</span></div>
        <div className="stat"><strong>{stats.tickets_sold}</strong><span>tickets sold</span></div>
      </div>

      <h2>Upcoming concerts</h2>
      {upcoming.length === 0
        ? <p className="muted">No upcoming concerts right now.</p>
        : <div className="grid">{upcoming.map(c => <ConcertCard key={c.concert_id} concert={c} />)}</div>}
    </>
  );
}
