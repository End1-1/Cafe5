<template>
  <div class="min-h-dvh bg-ink-950 text-slate-100">
    <LoginView v-if="route.name === 'login'" />
    <JournalView v-else-if="route.name === 'journal'" />
    <StockView v-else-if="route.name === 'stock'" />
    <NewDocView v-else-if="route.name === 'new'" />
    <DocumentView
      v-else-if="route.name === 'doc-new' || route.name === 'doc'"
      :id="route.params.id"
      :type="route.params.type"
      :key="route.path"
    />
    <div v-else class="p-6 text-center text-slate-400">{{ t('pageNotFound') }}</div>
  </div>
</template>

<script setup>
import { useRoute } from './router.js'
import { useI18n } from './i18n.js'
import LoginView from './views/LoginView.vue'
import JournalView from './views/JournalView.vue'
import StockView from './views/StockView.vue'
import NewDocView from './views/NewDocView.vue'
import DocumentView from './views/DocumentView.vue'

const route = useRoute()
const { t } = useI18n()
</script>
