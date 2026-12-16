import { query } from '@/lib/db';
import { CONCERT_LIST_SQL } from '@/lib/queries';
import ConcertCard from '@/components/ConcertCard';

export const dynamic = 'force-dynamic';
export const metadata = { title: 'Concerts – Taste of Africa' };

export default async function ConcertsPage() {
  const concerts = await query(`${CONCERT_LIST_SQL} ORDER BY c.concert_start DESC`);

  return (
    <>
      <h1>All concerts</h1>
      <p className="muted">Past, upcoming and cancelled concerts across the continent.</p>
      <div className="grid">
        {concerts.map(c => <ConcertCard key={c.concert_id} concert={c} />)}
      </div>
    </>
  );
}
