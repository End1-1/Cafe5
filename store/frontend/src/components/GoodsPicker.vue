<template>
  <div class="fixed inset-0 z-50 flex items-end bg-black/60 sm:items-center sm:justify-center" @click.self="$emit('close')">
    <div class="flex max-h-[90dvh] w-full max-w-lg flex-col rounded-t-2xl bg-ink-900 sm:rounded-2xl">
      <div class="flex items-center justify-between border-b border-ink-700 px-4 py-3">
        <h2 class="text-lg font-semibold">{{ t('goods') }}</h2>
        <button type="button" class="btn-ghost !min-h-10 !px-3" @click="$emit('close')">✕</button>
      </div>
      <div class="space-y-2 border-b border-ink-700 p-3">
        <input
          ref="inputEl"
          v-model="q"
          class="field"
          :placeholder="t('searchGoods')"
          @input="onInput"
        />
        <button
          v-if="allowCreate"
          type="button"
          class="btn-ghost w-full text-sm"
          @click="showCreate = true"
        >
          {{ t('createGoods') }}
        </button>
      </div>
      <div class="flex-1 overflow-y-auto p-2">
        <p v-if="busy" class="p-4 text-center text-slate-400">{{ t('searching') }}</p>
        <p v-else-if="error" class="p-4 text-center text-red-400">{{ error }}</p>
        <button
          v-for="g in rows"
          :key="g.id"
          type="button"
          class="mb-1 w-full rounded-lg px-3 py-3 text-left active:bg-ink-800"
          @click="pick(g)"
        >
          <div class="font-medium">{{ g.name }}</div>
          <div class="text-xs text-slate-400">
            {{ g.group_name }} · {{ g.unit_name }}
            <span v-if="g.barcode"> · {{ g.barcode }}</span>
            <span v-if="store"> · {{ t('remain') }} {{ g.qty }}</span>
          </div>
        </button>
        <p v-if="!busy && q && !rows.length" class="p-4 text-center text-slate-500">{{ t('nothingFound') }}</p>
      </div>
    </div>
    <CreateGoodsForm
      v-if="showCreate"
      :supplier="supplier"
      @close="showCreate = false"
      @created="onCreated"
    />
  </div>
</template>

<script setup>
import { nextTick, onMounted, ref } from 'vue'
import { post } from '../api.js'
import { useI18n } from '../i18n.js'
import CreateGoodsForm from './CreateGoodsForm.vue'

const props = defineProps({
  store: { type: Number, default: 0 },
  allowCreate: { type: Boolean, default: false },
  supplier: { type: Number, default: 0 },
})
const emit = defineEmits(['close', 'pick'])
const { t } = useI18n()

const q = ref('')
const rows = ref([])
const busy = ref(false)
const error = ref('')
const showCreate = ref(false)
const inputEl = ref(null)
let timer = null

onMounted(() => nextTick(() => inputEl.value?.focus()))

function onInput() {
  clearTimeout(timer)
  timer = setTimeout(search, 280)
}

async function search() {
  const query = q.value.trim()
  if (!query) {
    rows.value = []
    return
  }
  busy.value = true
  error.value = ''
  try {
    const data = await post('store/goods-search/get', { q: query, store: props.store || 0 })
    rows.value = data.rows || []
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
}

function pick(g) {
  emit('pick', g)
  emit('close')
}

function onCreated(g) {
  pick(g)
}
</script>
