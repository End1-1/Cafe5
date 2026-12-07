<script setup>
import { computed } from 'vue'
import { formatItemPrice } from '../api'

const props = defineProps({
  block: { type: Object, required: true },
})
defineEmits(['open'])

function priceKey(item) {
  const mode = String(item?.f_price_mode || 'from_menu').toLowerCase()
  if (mode === 'none') return 'none'
  if (mode === 'dual') {
    const a = Number(item.f_price) || 0
    const b = Number(item.f_price_max ?? item.f_price) || 0
    return `dual:${a}:${b}`
  }
  if (mode === 'range') {
    const lo = Number(item.f_price_min ?? item.f_price) || 0
    const hi = Number(item.f_price_max ?? item.f_price_min) || 0
    return `range:${lo}:${hi}`
  }
  return `fixed:${Number(item.f_price) || 0}`
}

function canOpen(item) {
  return item && item.f_kind === 'dish' && Number(item.f_qrmenu_id) > 0
}

/**
 * Flatten to flow units for CSS columns: title chips + price clusters.
 * Do not wrap a whole group in one unbreakable box — that forces a single column.
 */
const flow = computed(() => {
  const items = props.block.items || []
  const units = []
  let title = ''
  let started = false
  let buf = []
  let pendingTitle = null

  const emitTitle = () => {
    if (pendingTitle !== null && pendingTitle !== '') {
      units.push({ type: 'title', text: pendingTitle })
    }
    pendingTitle = null
  }

  const flushAutoDishes = () => {
    const dishes = []
    const texts = []
    for (const it of buf) {
      if (it.f_kind === 'text') texts.push(it)
      else dishes.push(it)
    }
    buf = []
    const order = []
    const map = new Map()
    for (const d of dishes) {
      const key = priceKey(d)
      if (!map.has(key)) {
        map.set(key, [])
        order.push(key)
      }
      map.get(key).push(d)
    }
    if (order.length || texts.length) {
      emitTitle()
    }
    for (const key of order) {
      const list = map.get(key)
      units.push({
        type: 'cluster',
        lines: list.map((x) => ({ name: x.f_name, item: x })),
        priceText: key === 'none' ? '' : formatItemPrice(list[0]),
      })
    }
    if (texts.length) {
      units.push({
        type: 'cluster',
        lines: texts.map((x) => ({ name: x.f_name, item: x })),
        priceText: '',
      })
    }
  }

  const flushGroup = () => {
    flushAutoDishes()
    // Header with no dishes under it was dropped before; always emit leftover title.
    emitTitle()
    title = ''
    started = true
  }

  for (const item of items) {
    const kind = String(item.f_kind || 'dish').toLowerCase()
    if (kind === 'header') {
      flushGroup()
      title = item.f_name || ''
      pendingTitle = title
      started = true
      continue
    }
    if (kind === 'price') {
      emitTitle()
      const lines = buf.map((x) => ({ name: x.f_name, item: x }))
      buf = []
      units.push({
        type: 'cluster',
        lines,
        priceText: formatItemPrice(item),
      })
      continue
    }
    buf.push(item)
  }
  flushGroup()

  if (!units.length && props.block.f_name) {
    units.push({ type: 'title', text: props.block.f_name })
  } else if (units.length && units[0].type !== 'title' && props.block.f_name && !started) {
    units.unshift({ type: 'title', text: props.block.f_name })
  }

  // Separators between clusters (not after last)
  const withRules = []
  for (let i = 0; i < units.length; i++) {
    withRules.push(units[i])
    const next = units[i + 1]
    if (units[i].type === 'cluster' && next) {
      withRules.push({ type: 'rule' })
    }
  }
  return withRules
})

const cols = computed(() => {
  const n = Number(props.block.f_columns) || 1
  return Math.max(1, Math.min(3, n))
})

const showBullets = computed(() => {
  const v = props.block.f_show_bullets
  if (v === undefined || v === null) return true
  return Number(v) !== 0
})

const boardStyle = computed(() => ({
  columnCount: cols.value,
  WebkitColumnCount: cols.value,
  MozColumnCount: cols.value,
}))
</script>

<template>
  <div
    class="pkg-board"
    :class="{ 'pkg-board--no-bullets': !showBullets }"
    :style="boardStyle"
  >
    <template v-for="(u, ui) in flow" :key="'u-' + ui">
      <h4 v-if="u.type === 'title'" class="pkg-title">{{ u.text }}</h4>
      <div v-else-if="u.type === 'rule'" class="pkg-rule" aria-hidden="true" />
      <div v-else-if="u.type === 'cluster'" class="pkg-cluster">
        <ul v-if="u.lines.length" class="pkg-cluster__list">
          <li
            v-for="(line, li) in u.lines"
            :key="'l-' + ui + '-' + li"
            class="pkg-cluster__li"
            :class="{
              clickable: canOpen(line.item),
              stoplist: Number(line.item?.f_stoplist) >= 0,
            }"
            @click="canOpen(line.item) && $emit('open', line.item)"
          >
            {{ line.name }}
          </li>
        </ul>
        <div v-if="u.priceText" class="pkg-cluster__price price">{{ u.priceText }}</div>
      </div>
    </template>
  </div>
</template>

<style scoped>
.pkg-board {
  border: 1px solid rgba(255, 255, 255, 0.85);
  border-radius: 12px;
  padding: 14px 16px 10px;
  color: #fff;
  column-gap: 22px;
  column-fill: balance;
}
.pkg-title {
  break-inside: avoid;
  -webkit-column-break-inside: avoid;
  page-break-inside: avoid;
  margin: 0 0 8px;
  font-size: 14px;
  font-weight: 700;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  text-align: center;
  color: #fff;
}
.pkg-cluster {
  break-inside: avoid;
  -webkit-column-break-inside: avoid;
  page-break-inside: avoid;
  margin-bottom: 4px;
  display: inline-block;
  width: 100%;
  vertical-align: top;
}
.pkg-cluster__list {
  list-style: disc;
  margin: 0;
  padding: 0 0 0 18px;
}
.pkg-board--no-bullets .pkg-cluster__list {
  list-style: none;
  padding-left: 0;
}
.pkg-cluster__li {
  font-size: 13px;
  line-height: 1.35;
  margin: 2px 0;
}
.pkg-cluster__li.clickable {
  cursor: pointer;
}
.pkg-cluster__price {
  margin: 8px 0 4px;
  text-align: center;
  font-size: 16px;
  font-weight: 700;
}
.pkg-rule {
  break-inside: avoid;
  height: 0;
  border-bottom: 1px solid rgba(255, 255, 255, 0.55);
  margin: 10px auto 12px;
  width: 72%;
}
</style>
