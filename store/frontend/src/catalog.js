import { reactive } from 'vue'
import { post } from './api.js'

export const catalog = reactive({
  loaded: false,
  stores: [],
  groups: [],
  units: [],
  partners: [],
  doc_types: [],
  doc_statuses: [],
  user: null,
})

export async function loadCatalog(force = false) {
  if (catalog.loaded && !force) return catalog
  const data = await post('store/init/get', {})
  catalog.stores = data.stores || []
  catalog.groups = data.groups || []
  catalog.units = data.units || []
  catalog.partners = data.partners || []
  catalog.doc_types = data.doc_types || []
  catalog.doc_statuses = data.doc_statuses || []
  catalog.user = data.user || null
  catalog.loaded = true
  return catalog
}

export function storeName(id) {
  const s = catalog.stores.find((x) => x.id === Number(id))
  return s ? s.name : ''
}

export function partnerName(id) {
  const p = catalog.partners.find((x) => x.id === Number(id))
  return p ? p.name : ''
}

export function typeName(id) {
  const t = catalog.doc_types.find((x) => x.id === Number(id))
  return t ? t.name : String(id)
}

export function statusName(id) {
  const t = catalog.doc_statuses.find((x) => x.id === Number(id))
  return t ? t.name : String(id)
}
