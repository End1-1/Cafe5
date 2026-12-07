<template>
  <div class="pb-24">
    <AppHeader :title="t('newDocument')">
      <LangSwitch compact />
    </AppHeader>
    <div class="mx-auto max-w-lg space-y-3 p-4">
      <button type="button" class="card w-full text-left active:bg-ink-800" @click="go(1)">
        <div class="text-lg font-semibold">{{ t('input') }}</div>
        <div class="text-sm text-slate-400">{{ t('inputHint') }}</div>
      </button>
      <button type="button" class="card w-full text-left active:bg-ink-800" @click="go(2)">
        <div class="text-lg font-semibold">{{ t('output') }}</div>
        <div class="text-sm text-slate-400">{{ t('outputHint') }}</div>
      </button>
      <button type="button" class="card w-full text-left active:bg-ink-800" @click="go(3)">
        <div class="text-lg font-semibold">{{ t('movement') }}</div>
        <div class="text-sm text-slate-400">{{ t('movementHint') }}</div>
      </button>
    </div>
    <BottomNav />
  </div>
</template>

<script setup>
import { useRouter } from '../router.js'
import AppHeader from '../components/AppHeader.vue'
import BottomNav from '../components/BottomNav.vue'
import LangSwitch from '../components/LangSwitch.vue'
import { useI18n } from '../i18n.js'

const router = useRouter()
const { t } = useI18n()
function go(type) {
  router.push(`/doc/new/${type}`)
}
</script>
