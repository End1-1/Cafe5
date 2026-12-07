const API_BASE = (import.meta.env.VITE_API_BASE || '/engine/v2').replace(/\/$/, '')
const TOKEN = import.meta.env.VITE_QRMENU_TOKEN || ''

export async function fetchCatalog(locale = 'hy') {
  const res = await fetch(`${API_BASE}/qrmenu/menu/catalog`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${TOKEN}`,
    },
    body: JSON.stringify({ locale }),
  })
  if (!res.ok) {
    const text = await res.text()
    throw new Error(text || `HTTP ${res.status}`)
  }
  return res.json()
}

export function formatPrice(value) {
  const n = Number(value) || 0
  return `${Math.round(n)} դր`
}

/** single | dual (a / b) | range (a – b) | none */
export function formatItemPrice(item) {
  if (!item) return ''
  const mode = String(item.f_price_mode || 'from_menu').toLowerCase()
  if (mode === 'none') return ''
  if (mode === 'dual') {
    const a = Number(item.f_price) || 0
    const b = Number(item.f_price_max ?? item.f_price) || 0
    if (a === b) return formatPrice(a)
    return `${Math.round(a)} / ${Math.round(b)} դր`
  }
  if (mode === 'range') {
    const lo = Number(item.f_price_min ?? item.f_price) || 0
    const hi = Number(item.f_price_max ?? item.f_price_min ?? item.f_price) || 0
    if (lo === hi) return formatPrice(lo)
    return `${Math.round(lo)} – ${Math.round(hi)} դր`
  }
  return formatPrice(item.f_price)
}
