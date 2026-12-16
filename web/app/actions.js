'use server';

import { redirect } from 'next/navigation';
import { pool } from '@/lib/db';

const METHODS = ['M-Pesa', 'MTN MoMo', 'Airtel Money', 'Card'];

// Turn a MySQL error into a message a fan can understand
function friendlyError(err) {
  // SQLSTATE 45000 = a business rule raised by our triggers / procedures
  if (err.sqlState === '45000') return err.sqlMessage;
  if (err.code === 'ER_DUP_ENTRY') return 'That phone number is already registered with a different email address.';
  if (err.code === 'ER_CHECK_CONSTRAINT_VIOLATED') return 'Please check your email address and phone number (it must start with +).';
  console.error(err);
  return 'Something went wrong while booking. Please try again.';
}

export async function bookTickets(prevState, formData) {
  const f = Object.fromEntries(formData);
  const firstName = String(f.first_name || '').trim();
  const lastName = String(f.last_name || '').trim();
  const email = String(f.email || '').trim().toLowerCase();
  const phone = String(f.phone || '').trim();
  const dob = String(f.date_of_birth || '');
  const countryId = Number(f.country_id);
  const ticketTypeId = Number(f.ticket_type_id);
  const quantity = Number(f.quantity);

  if (!firstName || !lastName || !email || !phone || !dob) {
    return { error: 'Please fill in every field.' };
  }
  if (!Number.isInteger(countryId) || !Number.isInteger(ticketTypeId) || !Number.isInteger(quantity)) {
    return { error: 'Please choose a country, ticket type and quantity.' };
  }
  if (!METHODS.includes(f.method)) {
    return { error: 'Please choose a payment method.' };
  }

  let bookingId;
  const conn = await pool.getConnection();
  try {
    // Re-use the fan if this email is already registered
    const [found] = await conn.query('SELECT attendee_id FROM attendee WHERE email = ?', [email]);
    let attendeeId = found[0]?.attendee_id;

    if (!attendeeId) {
      const [result] = await conn.query(
        `INSERT INTO attendee (first_name, last_name, email, phone, date_of_birth, country_id)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [firstName, lastName, email, phone, dob, countryId]);
      attendeeId = result.insertId;
    }

    // The stored procedure creates booking + tickets + payment in one transaction,
    // and the triggers enforce stock, age and sale-window rules.
    const ref = `WEB-${Date.now().toString(36).toUpperCase()}-${Math.random().toString(36).slice(2, 6).toUpperCase()}`;
    await conn.query('CALL sp_book_tickets(?, ?, ?, ?, ?, @booking_id)',
      [attendeeId, ticketTypeId, quantity, f.method, ref]);
    const [[row]] = await conn.query('SELECT @booking_id AS booking_id');
    bookingId = row.booking_id;
  } catch (err) {
    return { error: friendlyError(err) };
  } finally {
    conn.release();
  }

  redirect(`/bookings/${bookingId}`);
}
