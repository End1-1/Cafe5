import { getSession, getLocale, clearSession } from './session.js'

export const APP_NAME = 'officen'
export const APP_VERSION = '2.34.98'

/** Same cafe5 backend: relative /engine (Vite proxy in dev, Apache in prod). */
function apiRoot() {
  return ''
}

function headers() {
  const h = {
    'Content-Type': 'application/json',
    'X-Application-Name': APP_NAME,
    'X-Application-Version': APP_VERSION,
  }
  const session = getSession()
  if (session) h.Authorization = `Bearer ${session}`
  return h
}

function envelope(body = {}) {
  return {
    sessionkey: getSession() || '',
    hostinfo: typeof navigator !== 'undefined' ? navigator.userAgent.slice(0, 120) : '',
    app: APP_NAME,
    appversion: APP_VERSION,
    locale: getLocale(),
    ...body,
  }
}

async function parseResponse(res) {
  const text = await res.text()
  let data = null
  try {
    data = text ? JSON.parse(text) : null
  } catch {
    data = null
  }
  if (!res.ok) {
    const msg = (data && (data.message || data.error)) || text || `HTTP ${res.status}`
    if (res.status === 401) {
      clearSession()
    }
    throw new Error(typeof msg === 'string' ? msg : JSON.stringify(msg))
  }
  if (data && typeof data === 'object' && data.status === 0 && data.message) {
    throw new Error(data.message)
  }
  // Plain-text errors sometimes return 200 with non-JSON
  if (data === null && text && text.trim() !== '') {
    throw new Error(text.trim())
  }
  return data
}

/** FrontDesk-style login via /engine/v2/login.php */
export async function login(username, password) {
  const root = apiRoot()
  const res = await fetch(`${root}/engine/v2/login.php`, {
    method: 'POST',
    headers: headers(),
    body: JSON.stringify(
      envelope({
        method: 1,
        username,
        password,
      }),
    ),
  })
  return parseResponse(res)
}

/** POST /engine/v2/{path} */
export async function post(path, body = {}) {
  const root = apiRoot()
  const clean = String(path).replace(/^\//, '')
  const res = await fetch(`${root}/engine/v2/${clean}`, {
    method: 'POST',
    headers: headers(),
    body: JSON.stringify(envelope(body)),
  })
  return parseResponse(res)
}

export async function pollJob(jobId, { intervalMs = 800, timeoutMs = 120000 } = {}) {
  const started = Date.now()
  while (Date.now() - started < timeoutMs) {
    const st = await post('common/jobs/status', { id: jobId })
    if (st.done) {
      // async-job: DONE=2, ERROR=3
      if (st.job_status === 3 || st.error) {
        throw new Error(st.error || 'Job failed')
      }
      return st.result || {}
    }
    await new Promise((r) => setTimeout(r, intervalMs))
  }
  throw new Error('Timeout waiting for job')
}

export function newUuid() {
  if (typeof crypto !== 'undefined' && crypto.randomUUID) return crypto.randomUUID()
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = (Math.random() * 16) | 0
    const v = c === 'x' ? r : (r & 0x3) | 0x8
    return v.toString(16)
  })
}
