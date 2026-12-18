<template>
  <div class="pb-24">
    <AppHeader :title="t('journal')" :subtitle="userLabel">
      <LangSwitch compact />
      <button type="button" class="btn-ghost !min-h-10 !px-3 text-sm" @click="logout">{{ t('logout') }}</button>
    </AppHeader>

    <div class="mx-auto max-w-lg space-y-3 p-3">
      <div class="card space-y-2">
        <div class="grid grid-cols-2 gap-2">
          <div>
            <label class="label">{{ t('from') }}</label>
            <input v-model="date1" type="date" class="field" />
          </div>
          <div>
            <label class="label">{{ t('to') }}</label>
            <input v-model="date2" type="date" class="field" />
          </div>
        </div>
        <div class="grid grid-cols-2 gap-2">
          <div>
            <label class="label">{{ t('type') }}</label>
            <select v-model.number="typeId" class="field">
              <option :value="0">{{ t('all') }}</option>
              <option :value="1">{{ t('input') }}</option>
              <option :value="2">{{ t('output') }}</option>
              <option :value="3">{{ t('movement') }}</option>
            </select>
          </div>
          <div>
            <label class="label">{{ t('status') }}</label>
            <select v-model="statusId" class="field">
              <option value="">{{ t('all') }}</option>
              <option value="2">{{ t('draft') }}</option>
              <option value="1">{{ t('posted') }}</option>
            </select>
          </div>
        </div>
        <div>
          <label class="label">{{ t('store') }}</label>
          <select v-model.number="storeId" class="field">
            <option :value="0">{{ t('all') }}</option>
            <option v-for="s in catalog.stores" :key="s.id" :value="s.id">{{ s.name }}</option>
          </select>
        </div>
        <button type="button" class="btn-primary w-full" :disabled="busy" @click="load">
          {{ busy ? t('loading') : t('show') }}
        </button>
      </div>

      <p v-if="error" class="text-sm text-red-400">{{ error }}</p>

      <button
        v-for="row in rows"
        :key="row.id"
        type="button"
        class="card w-full text-left active:bg-ink-800"
        @click="openDoc(row.id)"
      >
        <div class="flex items-start justify-between gap-2">
          <div class="min-w-0 flex-1">
            <div class="font-semibold">{{ row.type }} · {{ row.number || row.id.slice(0, 8) }}</div>
            <div class="text-sm text-slate-400">{{ row.date }} · {{ row.status }}</div>
            <div
              v-if="row.itemsPreview"
              class="mt-1 line-clamp-2 text-sm leading-snug text-slate-200"
            >
              {{ row.itemsPreview }}
            </div>
            <div class="mt-1 truncate text-xs text-slate-500">
              {{ row.storeIn || row.storeOut }}
              <span v-if="row.partner"> · {{ row.partner }}</span>
            </div>
          </div>
          <div class="shrink-0 text-right text-sm font-medium">{{ row.sum }}</div>
        </div>
      </button>

      <p v-if="!busy && !rows.length" class="py-8 text-center text-slate-500">{{ t('noDocuments') }}</p>
    </div>
    <BottomNav />
  </div>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRouter } from '../router.js'
import AppHeader from '../components/AppHeader.vue'
import BottomNav from '../components/BottomNav.vue'
import LangSwitch from '../components/LangSwitch.vue'
import { post } from '../api.js'
import { catalog, loadCatalog } from '../catalog.js'
import { clearSession, getUser } from '../session.js'
import { useI18n } from '../i18n.js'

const router = useRouter()
const { t, locale } = useI18n()
const today = new Date().toISOString().slice(0, 10)
const date1 = ref(today)
const date2 = ref(today)
const typeId = ref(0)
const statusId = ref('')
const storeId = ref(0)
const rows = ref([])
const busy = ref(false)
const error = ref('')

const userLabel = computed(() => {
  void locale.value
  const u = catalog.user || getUser()
  if (!u) return ''
  return u.name || u.login || ''
})

function logout() {
  clearSession()
  router.replace('/login')
}

function openDoc(id) {
  router.push(`/doc/${id}`)
}

async function load() {
  busy.value = true
  error.value = ''
  try {
    await loadCatalog(true)
    const body = {
      date1: date1.value,
      date2: date2.value,
    }
    if (typeId.value > 0) body.type_id = typeId.value
    if (statusId.value !== '') body.status_id = Number(statusId.value)
    if (storeId.value > 0) body.store_id = storeId.value
    const data = await post('store/journal/get', body)
    const raw = data.rows || []
    rows.value = raw.map((r) => ({
      id: r.id,
      status: r.status_name,
      type: r.type_name,
      date: r.date,
      number: r.number,
      storeIn: r.store_in,
      storeOut: r.store_out,
      sum: r.sum,
      partner: r.partner,
      comment: r.comment,
      itemsPreview: r.items_preview || '',
    }))
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
}

watch(locale, () => {
  load()
})

onMounted(load)
</script>
