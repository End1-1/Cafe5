<template>
  <div class="flex gap-1" :class="compact ? '' : 'justify-center'">
    <button
      v-for="loc in locales"
      :key="loc.id"
      type="button"
      class="min-h-10 rounded-lg px-2 text-sm font-medium"
      :class="locale === loc.id ? 'bg-accent text-white' : 'bg-ink-800 text-slate-300'"
      @click="change(loc.id)"
    >
      {{ short[loc.id] }}
    </button>
  </div>
</template>

<script setup>
import { useI18n } from '../i18n.js'
import { catalog } from '../catalog.js'

defineProps({
  compact: { type: Boolean, default: false },
})

const { locale, setLocale, locales } = useI18n()
const short = { hy: 'ՀԱՅ', ru: 'РУС', en: 'ENG' }

function change(id) {
  setLocale(id)
  catalog.loaded = false
}
</script>
