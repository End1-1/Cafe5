import { computed, reactive } from 'vue'
import { isLoggedIn } from './session.js'

const state = reactive({
  path: '/',
  query: {},
})

function parseHash() {
  const raw = (window.location.hash || '#/').slice(1) || '/'
  const [pathPart, queryPart = ''] = raw.split('?')
  const path = pathPart.startsWith('/') ? pathPart : `/${pathPart}`
  const query = {}
  if (queryPart) {
    for (const pair of queryPart.split('&')) {
      const [k, v = ''] = pair.split('=')
      query[decodeURIComponent(k)] = decodeURIComponent(v)
    }
  }
  return { path, query }
}

function applyGuard(path, query) {
  const publicPaths = ['/login']
  if (!publicPaths.includes(path) && !isLoggedIn()) {
    return { path: '/login', query: { redirect: path } }
  }
  if (path === '/login' && isLoggedIn()) {
    return { path: '/journal', query: {} }
  }
  return { path, query }
}

export function syncRoute() {
  const parsed = parseHash()
  const next = applyGuard(parsed.path, parsed.query)
  if (next.path !== parsed.path || JSON.stringify(next.query) !== JSON.stringify(parsed.query)) {
    navigate(next.path, next.query, true)
    return
  }
  state.path = next.path
  state.query = next.query
}

export function navigate(path, query = {}, replace = false) {
  const q = Object.keys(query).length
    ? '?' +
      Object.entries(query)
        .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(v)}`)
        .join('&')
    : ''
  const hash = `#${path}${q}`
  if (replace) window.location.replace(hash)
  else window.location.hash = hash
  // hashchange may not fire on replace in some browsers
  const parsed = parseHash()
  const next = applyGuard(parsed.path, parsed.query)
  state.path = next.path
  state.query = next.query
}

export function useRoute() {
  return computed(() => {
    const path = state.path
    const parts = path.split('/').filter(Boolean)
    const name =
      path === '/login'
        ? 'login'
        : path === '/journal' || path === '/'
          ? 'journal'
          : path === '/stock'
            ? 'stock'
            : path === '/new'
              ? 'new'
              : parts[0] === 'doc' && parts[1] === 'new'
                ? 'doc-new'
                : parts[0] === 'doc'
                  ? 'doc'
                  : 'unknown'
    return {
      path,
      name,
      query: state.query,
      params: {
        type: name === 'doc-new' ? parts[2] : '',
        id: name === 'doc' ? parts[1] : '',
      },
    }
  })
}

export function useRouter() {
  return {
    push: (to) => {
      if (typeof to === 'string') navigate(to)
      else navigate(to.path || to.name, to.query || {}, false)
    },
    replace: (to) => {
      if (typeof to === 'string') navigate(to, {}, true)
      else navigate(to.path || `/${to.name}`, to.query || {}, true)
    },
    /** Prefer explicit paths; history.back() is unreliable with hash routes on mobile. */
    back: (fallback = '/journal') => {
      navigate(fallback, {}, true)
    },
  }
}

if (typeof window !== 'undefined') {
  window.addEventListener('hashchange', syncRoute)
  if (!window.location.hash) window.location.hash = '#/journal'
  syncRoute()
}

export default { syncRoute, navigate, useRoute, useRouter }
