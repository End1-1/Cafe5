import { ref, computed } from 'vue'
import { fetchCatalog } from '../api'

const cache = new Map()

export function useMenu() {
  const locale = ref(localStorage.getItem('qrmenu_locale') || 'hy')
  const loading = ref(false)
  const error = ref('')
  const sections = ref([])
  const groups = ref([])
  const blocks = ref([])
  const dishes = ref([])
  /** Enabled language codes from settings, e.g. ['hy'] */
  const locales = ref(['hy', 'ru', 'en'])

  const dishesByQrId = computed(() => {
    const map = new Map()
    for (const d of dishes.value) {
      map.set(Number(d.f_id), d)
    }
    return map
  })

  const dishesByGroup = computed(() => {
    const map = new Map()
    for (const d of dishes.value) {
      const gid = d.f_group || 0
      if (!map.has(gid)) map.set(gid, [])
      map.get(gid).push(d)
    }
    return map
  })

  /** Nested: section → blocks → items. Prefer API blocks; fallback to groups as virtual blocks. */
  const tree = computed(() => {
    const bySection = new Map()
    for (const s of sections.value) {
      bySection.set(Number(s.f_id), {
        ...s,
        blocks: [],
      })
    }
    const unassigned = {
      f_id: 0,
      f_num: 0,
      f_name: '',
      f_order: 999999,
      blocks: [],
    }

    const sourceBlocks =
      blocks.value && blocks.value.length
        ? blocks.value
        : (groups.value || []).map((g) => ({
            f_id: -1 * Number(g.f_id || 1),
            f_section_id: Number(g.f_qr_section) || 0,
            f_type: g.f_layout === 'list' ? 'list' : 'grid',
            f_name: g.f_name,
            f_order: g.f_order,
            f_columns: 1,
            f_price_mode: 'none',
            f_price: null,
            f_price_min: null,
            f_price_max: null,
            f_image: { webp: '', jpeg: '' },
            items: (dishesByGroup.value.get(g.f_id) || []).map((d) => ({
              f_id: 0,
              f_kind: 'dish',
              f_qrmenu_id: d.f_id,
              f_dish: d.f_dish,
              f_name: d.f_name,
              f_queue: d.f_queue,
              f_price_mode: 'from_menu',
              f_price: d.f_price,
              f_price_min: null,
              f_price_max: null,
              f_stoplist: d.f_stoplist,
            })),
          }))

    for (const b of sourceBlocks) {
      const sid = Number(b.f_section_id) || 0
      const node = { ...b, items: b.items || [] }
      if (sid > 0 && bySection.has(sid)) {
        bySection.get(sid).blocks.push(node)
      } else if (sid > 0) {
        // Block references a section missing from sections[] — still show it.
        bySection.set(sid, {
          f_id: sid,
          f_num: Number(b.f_section_num) || 0,
          f_name: b.f_section_name || '',
          f_order: Number(b.f_section_order) || 9999,
          f_show_in_menu: 1,
          blocks: [node],
        })
      } else {
        unassigned.blocks.push(node)
      }
    }

    // Keep sections even without blocks — title must still show.
    const out = [...bySection.values()].filter(
      (s) => s.blocks.length > 0 || (Number(s.f_id) > 0 && String(s.f_name || '').trim() !== ''),
    )
    out.sort((a, b) => {
      if (a.f_order === b.f_order) return (a.f_num || 0) - (b.f_num || 0)
      return a.f_order - b.f_order
    })
    if (unassigned.blocks.length) {
      out.push(unassigned)
    }
    return out
  })

  async function load(nextLocale = locale.value, { force = true } = {}) {
    locale.value = nextLocale
    localStorage.setItem('qrmenu_locale', nextLocale)
    // Keep last good payload for instant locale switch, but always refetch by default
    // so FrontDesk layout changes (package↔grid) appear without a fight with cache.
    if (!force && cache.has(nextLocale)) {
      const hit = cache.get(nextLocale)
      sections.value = hit.sections
      groups.value = hit.groups
      blocks.value = hit.blocks
      dishes.value = hit.dishes
      if (hit.locales?.length) locales.value = hit.locales
      if (hit.locale) locale.value = hit.locale
      error.value = ''
      return
    }
    loading.value = true
    error.value = ''
    try {
      const data = await fetchCatalog(nextLocale)
      const s = data.sections || []
      const g = data.groups || []
      const b = data.blocks || []
      const d = data.dishes || []
      const locs = Array.isArray(data.locales) && data.locales.length
        ? data.locales.map(String)
        : ['hy', 'ru', 'en']
      const resolved = data.locale ? String(data.locale) : nextLocale
      cache.set(resolved, { sections: s, groups: g, blocks: b, dishes: d, locales: locs, locale: resolved })
      sections.value = s
      groups.value = g
      blocks.value = b
      dishes.value = d
      locales.value = locs
      locale.value = resolved
      localStorage.setItem('qrmenu_locale', resolved)
    } catch (e) {
      error.value = e.message || String(e)
      sections.value = []
      groups.value = []
      blocks.value = []
      dishes.value = []
    } finally {
      loading.value = false
    }
  }

  function setLocale(code) {
    return load(code)
  }

  function dishForItem(item) {
    const qid = Number(item?.f_qrmenu_id) || 0
    if (qid) {
      const hit = dishesByQrId.value.get(qid)
      if (hit) return hit
    }
    // Fallback so grid/list still render after type switches even if dish map misses.
    if (!item || (item.f_kind && item.f_kind !== 'dish')) return null
    if (!item.f_name && !qid) return null
    return {
      f_id: qid || Number(item.f_id) || 0,
      f_dish: Number(item.f_dish) || 0,
      f_group: 0,
      f_name: item.f_name || '',
      f_description: '',
      f_price: Number(item.f_price) || 0,
      f_queue: Number(item.f_queue) || 0,
      f_layout: 'grid',
      f_stoplist: Number(item.f_stoplist) ?? -999,
      f_image_w: null,
      f_image_h: null,
      f_image: { avif: '', webp: '', jpeg: '' },
      f_thumb: { webp: '', jpeg: '' },
    }
  }

  return {
    locale,
    loading,
    error,
    sections,
    groups,
    blocks,
    dishes,
    locales,
    dishesByGroup,
    dishesByQrId,
    dishForItem,
    tree,
    load,
    setLocale,
  }
}
