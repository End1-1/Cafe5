<template>
  <div class="pb-24">
    <AppHeader :title="t('currentStock')">
      <LangSwitch compact />
    </AppHeader>
    <div class="mx-auto max-w-lg space-y-3 p-3">
      <div class="card space-y-2">
        <div>
          <label class="label">{{ t('store') }}</label>
          <select v-model.number="storeId" class="field">
            <option :value="0">{{ t('all') }}</option>
            <option v-for="s in catalog.stores" :key="s.id" :value="s.id">{{ s.name }}</option>
          </select>
        </div>
        <div>
          <label class="label">{{ t('search') }}</label>
          <input v-model="q" class="field" :placeholder="t('searchPlaceholder')" />
        </div>
        <button type="button" class="btn-primary w-full" :disabled="busy" @click="load">
          {{ busy ? t('loading') : t('refresh') }}
        </button>
      </div>

      <p v-if="error" class="text-sm text-red-400">{{ error }}</p>

      <div v-for="row in filtered" :key="row.key" class="card">
        <div class="font-semibold">{{ row.name }}</div>
        <div class="text-xs text-slate-400">{{ row.group }} · {{ row.store }}</div>
        <div class="mt-2 flex items-baseline justify-between">
          <span class="text-lg font-semibold text-accent">{{ formatQty(row.qty) }} {{ row.unit }}</span>
          <span class="text-sm text-slate-400">{{ row.sum }}</span>
        </div>
      </div>

      <p v-if="!busy && !filtered.length" class="py-8 text-center text-slate-500">{{ t('empty') }}</p>
    </div>
    <BottomNav />
  </div>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import AppHeader from '../components/AppHeader.vue'
import BottomNav from '../components/BottomNav.vue'
import LangSwitch from '../components/LangSwitch.vue'
import { post } from '../api.js'
import { catalog, loadCatalog } from '../catalog.js'
import { useI18n } from '../i18n.js'

const { t, locale } = useI18n()
const storeId = ref(0)
const q = ref('')
const rows = ref([])
const busy = ref(false)
const error = ref('')

const filtered = computed(() => {
  const needle = q.value.trim().toLowerCase()
  if (!needle) return rows.value
  return rows.value.filter(
    (r) =>
      (r.name || '').toLowerCase().includes(needle) ||
      (r.barcode || '').toLowerCase().includes(needle) ||
      (r.group || '').toLowerCase().includes(needle),
  )
})

function formatQty(n) {
  const x = Number(n) || 0
  return Number.isInteger(x) ? String(x) : x.toFixed(3).replace(/\.?0+$/, '')
}

async function load() {
  busy.value = true
  error.value = ''
  try {
    await loadCatalog(true)
    const filter = [{ summarize: 1 }]
    if (storeId.value > 0) filter[0].store = storeId.value
    const data = await post('officen/editors/get-all', {
      editor: 'form_stock',
      filter,
    })
    const raw = data.rows || []
    rows.value = raw.map((r, i) => ({
      key: `${r[0]}-${i}`,
      store: r[1],
      group: r[2],
      name: r[3],
      barcode: r[4],
      qty: r[5],
      unit: r[6],
      price: r[7],
      sum: r[8],
    }))
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
}

watch(locale, () => load())
onMounted(load)
</script>
