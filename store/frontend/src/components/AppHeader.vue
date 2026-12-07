<template>
  <header class="sticky top-0 z-30 border-b border-ink-700 bg-ink-900/95 px-3 py-3 backdrop-blur">
    <div class="mx-auto flex max-w-lg items-center gap-2">
      <button v-if="back" type="button" class="btn-ghost !min-h-10 !px-3" @click="$emit('back')">←</button>
      <div class="min-w-0 flex-1">
        <h1 class="truncate text-lg font-semibold">{{ title }}</h1>
        <p v-if="subtitle" class="truncate text-xs text-slate-400">{{ subtitle }}</p>
      </div>
      <div class="flex shrink-0 flex-wrap items-center justify-end gap-1">
        <slot />
      </div>
    </div>
  </header>
</template>

<script setup>
defineProps({
  title: { type: String, required: true },
  subtitle: { type: String, default: '' },
  back: { type: Boolean, default: false },
})
defineEmits(['back'])
</script>
