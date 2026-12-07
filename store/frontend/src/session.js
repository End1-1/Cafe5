const KEYS = {
  session: 'store.session',
  user: 'store.user',
  locale: 'store.locale',
}

export function getSession() {
  return localStorage.getItem(KEYS.session) || ''
}

export function setSession(session, user) {
  if (session) localStorage.setItem(KEYS.session, session)
  else localStorage.removeItem(KEYS.session)
  if (user) localStorage.setItem(KEYS.user, JSON.stringify(user))
  else localStorage.removeItem(KEYS.user)
}

export function getUser() {
  try {
    return JSON.parse(localStorage.getItem(KEYS.user) || 'null')
  } catch {
    return null
  }
}

/** API/UI locale: hy (default), ru, en. FrontDesk UI "am" maps to hy. */
export function getLocale() {
  const raw = (localStorage.getItem(KEYS.locale) || 'hy').toLowerCase()
  if (raw === 'am') return 'hy'
  if (raw === 'ru' || raw === 'en' || raw === 'hy') return raw
  return 'hy'
}

export function setLocale(code) {
  let c = String(code || 'hy').toLowerCase()
  if (c === 'am') c = 'hy'
  if (c !== 'ru' && c !== 'en' && c !== 'hy') c = 'hy'
  localStorage.setItem(KEYS.locale, c)
}

export function clearSession() {
  localStorage.removeItem(KEYS.session)
  localStorage.removeItem(KEYS.user)
}

export function isLoggedIn() {
  return !!getSession()
}
