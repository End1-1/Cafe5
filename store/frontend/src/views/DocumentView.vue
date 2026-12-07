<template>
  <div class="pb-36">
    <AppHeader :title="title" :subtitle="statusLabel" back @back="goBack">
      <button
        v-if="canDelete"
        type="button"
        class="btn-danger !min-h-10 !px-3 text-sm"
        :disabled="busy"
        @click="removeDoc"
      >
        {{ t('delete') }}
      </button>
    </AppHeader>

    <div class="mx-auto max-w-lg space-y-3 p-3">
      <div class="card space-y-2">
        <div class="grid grid-cols-2 gap-2">
          <div>
            <label class="label">{{ t('date') }}</label>
            <input v-model="docDate" type="date" class="field" :disabled="readonly" />
          </div>
          <div>
            <label class="label">{{ t('number') }}</label>
            <input v-model="docNum" class="field" :disabled="readonly" />
          </div>
        </div>

        <div v-if="docType === 1 || docType === 3">
          <label class="label">{{ t('storeIn') }}</label>
          <select v-model.number="storeIn" class="field" :disabled="readonly">
            <option :value="0">—</option>
            <option v-for="s in catalog.stores" :key="s.id" :value="s.id">{{ s.name }}</option>
          </select>
        </div>

        <div v-if="docType === 2 || docType === 3">
          <label class="label">{{ t('storeOut') }}</label>
          <select v-model.number="storeOut" class="field" :disabled="readonly">
            <option :value="0">—</option>
            <option v-for="s in catalog.stores" :key="s.id" :value="s.id">{{ s.name }}</option>
          </select>
        </div>

        <div v-if="docType === 1">
          <label class="label">{{ t('partner') }}</label>
          <select v-model.number="partner" class="field" :disabled="readonly">
            <option :value="0">—</option>
            <option v-for="p in catalog.partners" :key="p.id" :value="p.id">{{ p.name }}</option>
          </select>
        </div>

        <div>
          <label class="label">{{ t('comment') }}</label>
          <input v-model="comment" class="field" :disabled="readonly" />
        </div>
      </div>

      <div class="flex items-center justify-between">
        <h2 class="text-sm font-semibold uppercase tracking-wide text-slate-400">{{ t('lines') }}</h2>
        <button v-if="!readonly" type="button" class="btn-primary !min-h-10 text-sm" @click="pickerOpen = true">
          {{ t('addGoods') }}
        </button>
      </div>

      <div v-for="(line, idx) in lines" :key="line.id" class="card space-y-2">
        <div class="flex items-start justify-between gap-2">
          <div class="min-w-0">
            <div class="font-medium">{{ line.name }}</div>
            <div class="text-xs text-slate-400">{{ line.unit_name }}</div>
          </div>
          <button
            v-if="!readonly"
            type="button"
            class="text-sm text-red-400"
            @click="lines.splice(idx, 1)"
          >
            ✕
          </button>
        </div>
        <div class="grid gap-2" :class="docType === 1 ? 'grid-cols-2' : 'grid-cols-1'">
          <div>
            <label class="label">{{ t('qty') }}</label>
            <input v-model.number="line.qty" type="number" step="any" min="0" class="field" :disabled="readonly" />
          </div>
          <div v-if="docType === 1">
            <label class="label">{{ t('price') }}</label>
            <input v-model.number="line.price" type="number" step="any" min="0" class="field" :disabled="readonly" />
          </div>
        </div>
        <div v-if="docType === 1" class="text-right text-sm text-slate-400">
          {{ t('sum') }}: {{ ((Number(line.qty) || 0) * (Number(line.price) || 0)).toFixed(2) }}
        </div>
      </div>

      <p v-if="!lines.length" class="py-6 text-center text-slate-500">{{ t('addLines') }}</p>
      <p v-if="error" class="text-sm text-red-400">{{ error }}</p>
    </div>

    <div
      v-if="!readonly"
      class="fixed inset-x-0 bottom-0 z-40 border-t border-ink-700 bg-ink-900/95 p-3 pb-[calc(0.75rem+env(safe-area-inset-bottom))] backdrop-blur"
    >
      <div class="mx-auto flex max-w-lg gap-2">
        <button type="button" class="btn-ghost flex-1" :disabled="busy" @click="save(0)">{{ t('draft') }}</button>
        <button type="button" class="btn-primary flex-1" :disabled="busy" @click="save(1)">{{ t('post') }}</button>
      </div>
    </div>

    <GoodsPicker
      v-if="pickerOpen"
      :store="pickerStore"
      :allow-create="docType === 1"
      :supplier="partner"
      @close="pickerOpen = false"
      @pick="onPick"
    />
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from '../router.js'
import AppHeader from '../components/AppHeader.vue'
import GoodsPicker from '../components/GoodsPicker.vue'
import { newUuid, pollJob, post } from '../api.js'
import { catalog, loadCatalog } from '../catalog.js'
import { getUser } from '../session.js'
import { useI18n } from '../i18n.js'

const props = defineProps({
  id: { type: String, default: '' },
  type: { type: [String, Number], default: '' },
})

const router = useRouter()
const route = useRoute()
const { t } = useI18n()

const docUuid = ref('')
const docType = ref(1)
const docStatus = ref(0)
const docVersion = ref(0)
const docDate = ref(new Date().toISOString().slice(0, 10))
const docNum = ref('')
const storeIn = ref(0)
const storeOut = ref(0)
const partner = ref(0)
const comment = ref('')
const lines = ref([])
const busy = ref(false)
const error = ref('')
const pickerOpen = ref(false)

const isNew = computed(() => route.value.name === 'doc-new' || !props.id || props.id === 'new')
const readonly = computed(() => Number(docStatus.value) === 1)
const canDelete = computed(() => !!docUuid.value && !isNew.value)

const title = computed(() => {
  const map = { 1: t('input'), 2: t('output'), 3: t('movement') }
  return map[docType.value] || t('appTitle')
})
const statusLabel = computed(() => (readonly.value ? t('posted') : t('draft')))
const pickerStore = computed(() => {
  if (docType.value === 1) return storeIn.value
  return storeOut.value || storeIn.value
})

function goBack() {
  // Do not use history.back() — on mobile it often leaves the hash unchanged.
  if (isNew.value) {
    router.replace('/new')
  } else {
    router.replace('/journal')
  }
}

function onPick(g) {
  lines.value.push({
    id: newUuid(),
    item_id: g.id,
    name: g.name,
    unit_name: g.unit_name || '',
    qty: 1,
    price: Number(g.last_price) || 0,
    comment: '',
  })
}

function buildDoc(status) {
  const user = catalog.user || getUser() || {}
  const items = lines.value
    .filter((l) => l.item_id > 0 && Number(l.qty) > 0)
    .map((l, row) => ({
      id: l.id || newUuid(),
      item_id: Number(l.item_id),
      qty: Number(l.qty) || 0,
      price: Number(l.price) || 0,
      expire_date: null,
      comment: l.comment || '',
      row,
    }))
  const sum = items.reduce((a, it) => a + it.qty * it.price, 0)
  return {
    doc_uuid: docUuid.value || newUuid(),
    doc_user_id: docNum.value || '',
    doc_date: docDate.value,
    doc_status: status,
    doc_type: docType.value,
    doc_store_in: storeIn.value || null,
    doc_store_out: storeOut.value || null,
    doc_sum: docType.value === 1 ? sum : 0,
    doc_partner: partner.value || 0,
    doc_create_user: Number(user.id || user.f_id || 0),
    doc_version: docVersion.value || 0,
    doc_data: {
      comment: comment.value || '',
      create_user: user.name || user.login || '',
      create_date: new Date().toISOString().slice(0, 19).replace('T', ' '),
    },
    items,
  }
}

async function save(status) {
  error.value = ''
  busy.value = true
  try {
    const doc = buildDoc(status)
    if (!doc.items.length) throw new Error(t('errAddLines'))
    if (docType.value === 1 && !doc.doc_store_in) throw new Error(t('errStoreIn'))
    if (docType.value === 2 && !doc.doc_store_out) throw new Error(t('errStoreOut'))
    if (docType.value === 3 && (!doc.doc_store_in || !doc.doc_store_out)) {
      throw new Error(t('errBothStores'))
    }

    docUuid.value = doc.doc_uuid

    if (docType.value === 1) {
      const start = await post('common/store-move/input-async', { doc })
      if (start.job_id) {
        const result = await pollJob(start.job_id)
        if (result.version != null) docVersion.value = result.version
      } else if (start.version != null) {
        docVersion.value = start.version
      }
    } else if (docType.value === 2) {
      const res = await post('common/store-move/output', { doc })
      if (res.version != null) docVersion.value = res.version
    } else {
      const res = await post('common/store-move/transfer', { doc })
      if (res.version != null) docVersion.value = res.version
      if (res.id) docUuid.value = res.id
    }

    docStatus.value = status
    if (isNew.value) {
      await router.replace(`/doc/${docUuid.value}`)
    } else {
      await openExisting(docUuid.value)
    }
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
}

async function removeDoc() {
  if (!confirm(t('deleteConfirm'))) return
  busy.value = true
  error.value = ''
  try {
    await post('common/store-move/remove', { id: docUuid.value })
    router.replace('/journal')
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
}

async function openExisting(id) {
  const data = await post('common/store-move/open', { id })
  const d = data.doc
  docUuid.value = d.f_id
  docType.value = Number(d.f_doc_type)
  docStatus.value = Number(d.f_status)
  docVersion.value = Number(d.f_version || 0)
  docDate.value = String(d.f_doc_date || '').slice(0, 10)
  docNum.value = d.f_user_id || ''
  storeIn.value = Number(d.f_store_in || 0)
  storeOut.value = Number(d.f_store_out || 0)
  partner.value = Number(d.f_partner || 0)
  let dataObj = d.f_data
  if (typeof dataObj === 'string') {
    try {
      dataObj = JSON.parse(dataObj)
    } catch {
      dataObj = {}
    }
  }
  comment.value = (dataObj && dataObj.comment) || ''
  lines.value = (d.items || []).map((it) => ({
    id: it.f_id || newUuid(),
    item_id: Number(it.f_item_id),
    name: it.f_item_name || `#${it.f_item_id}`,
    unit_name: it.f_unit_name || '',
    qty: Number(it.f_qty) || 0,
    price: Number(it.f_price) || 0,
    comment: it.f_comment || '',
  }))
}

onMounted(async () => {
  busy.value = true
  try {
    await loadCatalog()
    if (isNew.value) {
      docType.value = Number(props.type || route.value.params.type || 1)
      docUuid.value = newUuid()
      if (catalog.stores[0]) {
        if (docType.value === 1) storeIn.value = catalog.stores[0].id
        if (docType.value === 2) storeOut.value = catalog.stores[0].id
        if (docType.value === 3) {
          storeOut.value = catalog.stores[0].id
          storeIn.value = catalog.stores[1]?.id || catalog.stores[0].id
        }
      }
    } else {
      await openExisting(props.id || route.value.params.id)
    }
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
})
</script>
