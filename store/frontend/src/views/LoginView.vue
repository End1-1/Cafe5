<template>
  <div class="mx-auto flex min-h-dvh max-w-lg flex-col justify-center px-4 py-8">
    <div class="mb-6 text-center">
      <div class="text-3xl font-bold tracking-tight">{{ t('appTitle') }}</div>
      <p class="mt-1 text-sm text-slate-400">{{ t('loginSubtitle') }}</p>
    </div>

    <div class="mb-4">
      <LangSwitch />
    </div>

    <form class="space-y-3" @submit.prevent="submit">
      <div>
        <label class="label">{{ t('username') }}</label>
        <input v-model="username" class="field" autocomplete="username" required />
      </div>
      <div>
        <label class="label">{{ t('password') }}</label>
        <input v-model="password" type="password" class="field" autocomplete="current-password" required />
      </div>
      <p v-if="error" class="text-sm text-red-400">{{ error }}</p>
      <button type="submit" class="btn-primary w-full" :disabled="busy">
        {{ busy ? t('loggingIn') : t('login') }}
      </button>
    </form>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from '../router.js'
import { login } from '../api.js'
import { setSession } from '../session.js'
import { useI18n } from '../i18n.js'
import LangSwitch from '../components/LangSwitch.vue'

const router = useRouter()
const route = useRoute()
const { t } = useI18n()

const username = ref(localStorage.getItem('store.lastuser') || '')
const password = ref('')
const error = ref('')
const busy = ref(false)

async function submit() {
  error.value = ''
  busy.value = true
  try {
    const data = await login(username.value.trim(), password.value)
    const session = data?.data?.sessionkey || data?.sessionkey
    if (!session) throw new Error(t('errNoSession'))
    setSession(session, data?.data?.user || data?.user || null)
    localStorage.setItem('store.lastuser', username.value.trim())
    router.replace(route.value.query.redirect || '/journal')
  } catch (e) {
    error.value = e.message || String(e)
  } finally {
    busy.value = false
  }
}
</script>
