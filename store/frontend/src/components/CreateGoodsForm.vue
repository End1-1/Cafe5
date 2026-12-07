<template>
  <div class="fixed inset-0 z-50 flex items-end bg-black/60 sm:items-center sm:justify-center" @click.self="$emit('close')">
    <div class="max-h-[90dvh] w-full max-w-lg overflow-y-auto rounded-t-2xl bg-ink-900 p-4 sm:rounded-2xl">
      <div class="mb-3 flex items-center justify-between">
        <h2 class="text-lg font-semibold">{{ t('newGoods') }}</h2>
        <button type="button" class="btn-ghost !min-h-10 !px-3" @click="$emit('close')">✕</button>
      </div>
      <form class="space-y-3" @submit.prevent="save">
        <div>
          <label class="label">{{ t('name') }}</label>
          <input v-model="name" class="field" required />
        </div>
        <div>
          <label class="label">{{ t('group') }}</label>
          <select v-model.number="groupId" class="field" required>
            <option :value="0" disabled>{{ t('select') }}</option>
            <option v-for="g in catalog.groups" :key="g.id" :value="g.id">{{ g.name }}</option>
          </select>
        </div>
        <div>
          <label class="label">{{ t('unit') }}</label>
          <select v-model.number="unitId" class="field" required>
            <option :value="0" disabled>{{ t('select') }}</option>
            <option v-for="u in catalog.units" :key="u.id" :value="u.id">{{ u.name }}</option>
          </select>
        </div>
        <div class="rounded-lg border border-ink-700 bg-ink-800 px-3 py-2 text-sm text-slate-300">
          {{ t('goodsTypeFixed') }} <span class="font-semibold text-white">{{ t('goodsTypeGoods') }}</span>
        </div>
        <p v-if="error" class="text-sm text-red-400">{{ error }}</p>
        <button type="submit" class="btn-primary w-full" :disabled="busy">
          {{ busy ? t('creating') : t('create') }}
        </button>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { post } from '../api.js'
import { catalog } from '../catalog.js'
import { useI18n } from '../i18n.js'

const props = defineProps({
  supplier: { type: Number, default: 0 },
})
const emit = defineEmits(['close', 'created'])
const { t } = useI18n()

const name = ref('')
const groupId = ref(catalog.groups[0]?.id || 0)
const unitId = ref(catalog.units[0]?.id || 0)
const busy = ref(false)
const error = ref('')

async function save() {
  error.value = ''
  busy.value = true
  try {
    const body = {
      f_name: name.value.trim(),
      f_group: groupId.value,
      f_unit: unitId.value,
    }
    if (props.supplier > 0) body.f_supplier = props.supplier
    const data = await post('store/goods-create/create', body)
    emit('created', data.goods)
    emit('close')
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
}
</script>
