<template>
  <nav
    class="fixed inset-x-0 bottom-0 z-40 border-t border-ink-700 bg-ink-900/95 pb-[env(safe-area-inset-bottom)] backdrop-blur"
  >
    <div class="mx-auto grid max-w-lg grid-cols-3 gap-1 px-2 py-2">
      <a
        href="#/journal"
        class="flex min-h-touch flex-col items-center justify-center rounded-lg text-xs"
        :class="active('/journal') ? 'bg-ink-800 text-accent' : 'text-slate-400'"
      >
        <span class="text-lg leading-none">☰</span>
        {{ t('journal') }}
      </a>
      <a
        href="#/new"
        class="flex min-h-touch flex-col items-center justify-center rounded-lg text-xs"
        :class="active('/new') ? 'bg-ink-800 text-accent' : 'text-slate-400'"
      >
        <span class="text-2xl leading-none text-accent">+</span>
        {{ t('newDoc') }}
      </a>
      <a
        href="#/stock"
        class="flex min-h-touch flex-col items-center justify-center rounded-lg text-xs"
        :class="active('/stock') ? 'bg-ink-800 text-accent' : 'text-slate-400'"
      >
        <span class="text-lg leading-none">▣</span>
        {{ t('stock') }}
      </a>
    </div>
  </nav>
</template>

<script setup>
import { useRoute } from '../router.js'
import { useI18n } from '../i18n.js'

const route = useRoute()
const { t } = useI18n()

function active(prefix) {
  const path = route.value.path
  return path === prefix || path.startsWith(prefix + '/')
}
</script>
