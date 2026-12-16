const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

// '2026-12-27 14:00:00' -> '27 Dec 2026'
export function formatDate(value) {
  if (!value) return '';
  const [y, m, d] = value.slice(0, 10).split('-');
  return `${Number(d)} ${MONTHS[Number(m) - 1]} ${y}`;
}

// '2026-12-27 14:00:00' -> '14:00'
export function formatTime(value) {
  return value ? value.slice(11, 16) : '';
}

export function usd(amount) {
  const n = Number(amount || 0);
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    maximumFractionDigits: Number.isInteger(n) ? 0 : 2,
  }).format(n);
}

export function statusClass(status) {
  return `badge badge-${String(status).toLowerCase().replace(/\s+/g, '-')}`;
}
