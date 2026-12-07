<script setup>
import { computed, onMounted, onBeforeUnmount, ref } from 'vue'
import { useMenu } from './composables/useMenu'
import CategoryNav from './components/CategoryNav.vue'
import DishGrid from './components/DishGrid.vue'
import BlockPricelist from './components/BlockPricelist.vue'
import BlockPackage from './components/BlockPackage.vue'
import DishDetail from './components/DishDetail.vue'

const { locale, loading, error, tree, load, setLocale, dishForItem, locales: enabledLocaleCodes } = useMenu()
const activeId = ref(null)
const selected = ref(null)
const sectionEls = new Map()

const allLocales = [
  { code: 'hy', label: 'HY' },
  { code: 'ru', label: 'RU' },
  { code: 'en', label: 'EN' },
]

const locales = computed(() =>
  allLocales.filter((l) => (enabledLocaleCodes.value || []).includes(l.code)),
)

const navSections = computed(() =>
  tree.value.filter((s) => {
    if (!(Number(s.f_id) > 0)) return false
    const v = s.f_show_in_menu
    if (v === undefined || v === null || v === '') return true
    return Number(v) !== 0
  }),
)

onMounted(() => {
  load()
  window.addEventListener('scroll', onScroll, { passive: true })
})

onBeforeUnmount(() => {
  window.removeEventListener('scroll', onScroll)
})

function setSectionRef(id, el) {
  if (el) sectionEls.set(id, el)
  else sectionEls.delete(id)
}

function scrollToSection(id) {
  activeId.value = id
  const el = sectionEls.get(id)
  if (el) {
    const top = el.getBoundingClientRect().top + window.scrollY - 56
    window.scrollTo({ top, behavior: 'smooth' })
  }
}

function onScroll() {
  let current = activeId.value
  for (const s of tree.value) {
    const el = sectionEls.get(s.f_id)
    if (!el) continue
    const rect = el.getBoundingClientRect()
    if (rect.top <= 80) current = s.f_id
  }
  activeId.value = current
}

const hasContent = computed(() =>
  tree.value.some(
    (s) =>
      (Number(s.f_id) > 0 && String(s.f_name || '').trim() !== '') ||
      (s.blocks || []).some((b) => (b.items || []).length || b.f_type === 'package'),
  ),
)

function blockType(block) {
  return String(block?.f_type || 'grid').toLowerCase().trim()
}

function gridDishes(block) {
  const out = []
  for (const item of block.items || []) {
    if (item.f_kind && item.f_kind !== 'dish') continue
    const d = dishForItem(item)
    if (d) out.push(d)
  }
  return out
}

/** Each block is its own run; package is a full-width board (columns inside). */
function layoutRuns(blocks) {
  return (blocks || []).map((b) =>
    blockType(b) === 'package'
      ? { kind: 'package', block: b }
      : { kind: 'single', block: b },
  )
}

function openItem(item) {
  const d = dishForItem(item)
  if (d) selected.value = d
}
</script>

<template>
  <div class="bg-slate" aria-hidden="true" />
  <div class="page">
    <header class="pt-5 pb-2 flex items-start justify-between gap-3">
      <div class="flex-1" />
      <h1 class="flex-1 text-center text-3xl font-bold tracking-[0.2em] text-white">MENU</h1>
      <div class="flex-1 flex justify-end gap-1">
        <button
          v-for="l in locales"
          :key="l.code"
          type="button"
          class="text-[11px] px-1.5 py-1 border border-white/20"
          :class="locale === l.code ? 'text-[var(--gold)] border-[var(--gold)]' : 'text-white/60'"
          @click="setLocale(l.code)"
        >
          {{ l.label }}
        </button>
      </div>
    </header>

    <CategoryNav
      v-if="navSections.length"
      :sections="navSections"
      :active-id="activeId"
      @select="scrollToSection"
    />

    <div v-if="loading" class="py-16 text-center text-white/50 text-sm">…</div>
    <div v-else-if="error" class="py-10 text-center text-red-300 text-sm whitespace-pre-wrap">{{ error }}</div>
    <div v-else-if="!hasContent" class="py-16 text-center text-white/50 text-sm">Empty menu</div>

    <section
      v-for="sec in tree"
      :key="'sec-' + sec.f_id"
      :ref="(el) => setSectionRef(sec.f_id, el)"
      class="pt-6"
    >
      <h2
        v-if="sec.f_id > 0 && sec.f_name"
        class="name-gold text-2xl tracking-wide mb-4 text-center uppercase"
      >
        {{ sec.f_name }}
      </h2>

      <template v-for="(run, ri) in layoutRuns(sec.blocks)" :key="'run-' + sec.f_id + '-' + ri">
        <div v-if="run.kind === 'package'" class="mb-5">
          <BlockPackage :block="run.block" @open="openItem" />
        </div>
        <div v-else class="mb-5">
          <h3
            v-if="run.block.f_name"
            class="name-gold text-xl tracking-wide mb-3 text-center uppercase"
          >
            {{ run.block.f_name }}
          </h3>
          <DishGrid
            v-if="blockType(run.block) === 'grid' && gridDishes(run.block).length"
            :dishes="gridDishes(run.block)"
            @open="selected = $event"
          />
          <BlockPricelist
            v-else-if="blockType(run.block) === 'pricelist'"
            :block="run.block"
            :framed="true"
            @open="openItem"
          />
          <BlockPricelist
            v-else-if="blockType(run.block) === 'list' || blockType(run.block) === 'grid'"
            :block="run.block"
            :framed="false"
            @open="openItem"
          />
          <BlockPricelist
            v-else
            :block="run.block"
            :framed="false"
            @open="openItem"
          />
        </div>
      </template>
    </section>
  </div>

  <DishDetail :dish="selected" @close="selected = null" />
</template>
