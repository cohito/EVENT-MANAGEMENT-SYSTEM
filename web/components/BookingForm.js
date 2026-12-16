'use client';

import { useActionState } from 'react';
import { useFormStatus } from 'react-dom';
import { bookTickets } from '@/app/actions';
import { usd } from '@/lib/format';

function SubmitButton() {
  const { pending } = useFormStatus();
  return (
    <button type="submit" className="button" disabled={pending}>
      {pending ? 'Booking…' : 'Book and pay'}
    </button>
  );
}

export default function BookingForm({ ticketTypes, countries, minAge }) {
  const [state, formAction] = useActionState(bookTickets, null);

  return (
    <form action={formAction} className="form">
      <h3>Your details</h3>
      <p className="notice">
        Demo site: use made-up details. Payment is simulated. Age limit {minAge}+.
      </p>

      {state?.error && <div className="alert">{state.error}</div>}

      <div className="row">
        <label>First name<input name="first_name" required maxLength={50} /></label>
        <label>Last name<input name="last_name" required maxLength={50} /></label>
      </div>
      <label>Email<input name="email" type="email" required maxLength={120} /></label>
      <div className="row">
        <label>Phone<input name="phone" required placeholder="+254712345678" pattern="\+[0-9]{7,15}" maxLength={20} /></label>
        <label>Date of birth<input name="date_of_birth" type="date" required /></label>
      </div>
      <label>Country
        <select name="country_id" required defaultValue="">
          <option value="" disabled>Choose…</option>
          {countries.map(c => <option key={c.country_id} value={c.country_id}>{c.country_name}</option>)}
        </select>
      </label>

      <h3>Tickets</h3>
      <div className="row">
        <label>Ticket type
          <select name="ticket_type_id" required>
            {ticketTypes.map(t => (
              <option key={t.ticket_type_id} value={t.ticket_type_id}>
                {t.type_name} – {usd(t.price_usd)}
              </option>
            ))}
          </select>
        </label>
        <label>Quantity
          <input name="quantity" type="number" min={1} max={10} defaultValue={1} required />
        </label>
      </div>
      <label>Pay with
        <select name="method" required defaultValue="M-Pesa">
          <option>M-Pesa</option>
          <option>MTN MoMo</option>
          <option>Airtel Money</option>
          <option>Card</option>
        </select>
      </label>

      <SubmitButton />
    </form>
  );
}
